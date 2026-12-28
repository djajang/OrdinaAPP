import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';

/// Elevated card matching Keseharian `card-elevated`.
class OrdinaCard extends StatelessWidget {
  const OrdinaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(OrdinaSpacing.lg),
    this.radius = OrdinaRadii.lg,
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = color ?? cs.surfaceContainerLowest;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? OrdinaTheme.cardShadow
            : null,
        border: Theme.of(context).brightness == Brightness.dark
            ? Border.all(color: cs.outlineVariant.withValues(alpha: 0.4))
            : null,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Circular icon button matching `button-icon` (40x40).
class OrdinaCircleIconButton extends StatelessWidget {
  const OrdinaCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Tooltip(
          message: tooltip ?? '',
          child: Material(
            color: cs.surfaceContainerLowest,
            shape: CircleBorder(
              side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
            ),
            elevation: 0,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: Theme.of(context).brightness == Brightness.light
                      ? OrdinaTheme.cardShadow
                      : null,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 20, color: cs.onSurface),
              ),
            ),
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            top: -4,
            right: -4,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: const BoxDecoration(
                  color: OrdinaColors.error,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: OrdinaTypography.labelSm(color: OrdinaColors.onError),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Primary pill CTA button matching `button-primary`.
class OrdinaPrimaryButton extends StatelessWidget {
  const OrdinaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: OrdinaColors.primary,
          foregroundColor: OrdinaColors.onPrimary,
          disabledBackgroundColor: OrdinaColors.primary.withValues(alpha: 0.5),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: OrdinaTypography.labelLg(color: OrdinaColors.onPrimary),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(trailingIcon, size: 20),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Secondary pill badge / button (`Lihat semua`, `Jadwal`, `Ubah`).
class OrdinaSecondaryChipButton extends StatelessWidget {
  const OrdinaSecondaryChipButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: OrdinaColors.primaryTint,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: OrdinaColors.primary),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: OrdinaTypography.labelMd(color: OrdinaColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill status badge (`Penting`, `Sedang`, `Rendah`, `Selesai`, `Bulanan`, `Mingguan`).
class OrdinaBadge extends StatelessWidget {
  const OrdinaBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  factory OrdinaBadge.error(String label) => OrdinaBadge(
        label: label,
        backgroundColor: OrdinaColors.errorContainer,
        foregroundColor: OrdinaColors.onErrorContainer,
      );

  factory OrdinaBadge.success(String label) => OrdinaBadge(
        label: label,
        backgroundColor: OrdinaColors.secondaryContainer,
        foregroundColor: OrdinaColors.onSecondaryContainer,
      );

  factory OrdinaBadge.warning(String label) => OrdinaBadge(
        label: label,
        backgroundColor: OrdinaColors.tertiaryTint,
        foregroundColor: OrdinaColors.tertiary,
      );

  factory OrdinaBadge.status(String label) => OrdinaBadge(
        label: label,
        backgroundColor: OrdinaColors.primaryTint,
        foregroundColor: OrdinaColors.primary,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(OrdinaRadii.full),
      ),
      child: Text(
        label,
        style: OrdinaTypography.labelMd(color: foregroundColor),
      ),
    );
  }
}

/// Standard Task-Flow top header with Back button + centered headline.
class OrdinaTaskHeader extends StatelessWidget {
  const OrdinaTaskHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdinaSpacing.pageMargin,
        OrdinaSpacing.lg,
        OrdinaSpacing.pageMargin,
        OrdinaSpacing.md,
      ),
      child: Row(
        children: [
          OrdinaCircleIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Kembali',
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: OrdinaTypography.headlineMd(color: cs.onSurface),
            ),
          ),
          trailing ?? const SizedBox(width: 40, height: 40),
        ],
      ),
    );
  }
}

/// Top header for main shell tabs (Beranda, Keuangan, Tugas, Pengaturan).
class OrdinaShellHeader extends StatelessWidget {
  const OrdinaShellHeader({
    super.key,
    required this.subtitle,
    required this.title,
    required this.unreadCount,
    required this.initials,
    required this.onNotificationsTap,
    required this.onProfileTap,
  });

  final String subtitle;
  final String title;
  final int unreadCount;
  final String initials;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdinaSpacing.pageMargin,
        OrdinaSpacing.lg,
        OrdinaSpacing.pageMargin,
        OrdinaSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: OrdinaTypography.labelMd(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: OrdinaTypography.headlineLg(color: cs.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Row(
            children: [
              OrdinaCircleIconButton(
                icon: Icons.notifications_outlined,
                tooltip: 'Notifikasi',
                badgeCount: unreadCount,
                onTap: onNotificationsTap,
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onProfileTap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: OrdinaColors.primaryTint,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: OrdinaTypography.titleMd(color: OrdinaColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Custom pill toggle switch matching Stitch design.
class OrdinaSwitch extends StatelessWidget {
  const OrdinaSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: value ? OrdinaColors.primary : OrdinaColors.outlineVariant,
        ),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared Todo row card used on Beranda, Daftar To-Do, and Semua Tugas.
class TodoRowCard extends StatelessWidget {
  const TodoRowCard({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onTap,
    this.showDateLabel = true,
  });

  final TodoItem todo;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final bool showDateLabel;

  Widget _buildBadge() {
    if (todo.isDone) return OrdinaBadge.success('Selesai');
    if (todo.isRecurring) {
      return (todo.recurrence == TodoRecurrence.monthly ||
              todo.recurrence == TodoRecurrence.custom)
          ? OrdinaBadge.warning(todo.recurrenceLabel)
          : OrdinaBadge.status(todo.recurrenceLabel);
    }
    if (todo.tag != null && todo.tag!.isNotEmpty) {
      return OrdinaBadge.status(todo.tag!);
    }
    switch (todo.priority) {
      case TodoPriority.high:
        return OrdinaBadge.error('Penting');
      case TodoPriority.medium:
        return OrdinaBadge.warning('Sedang');
      case TodoPriority.low:
        return OrdinaBadge.status('Rendah');
    }
  }

  String _scheduleSubtitle() {
    if (todo.isDone) {
      final t = todo.completedAt ?? todo.scheduledAt;
      return showDateLabel
          ? OrdinaFormatters.formatRelativeDateTime(t)
          : OrdinaFormatters.formatTime(t);
    }
    if (todo.recurrence == TodoRecurrence.monthly) {
      return 'Tgl ${todo.scheduledAt.day} • ${OrdinaFormatters.formatTime(todo.scheduledAt)}';
    }
    if (todo.recurrence == TodoRecurrence.weekly) {
      return '${OrdinaFormatters.formatWeekdaysCompact(todo.weekdays)} • ${OrdinaFormatters.formatTime(todo.scheduledAt)}';
    }
    if (todo.recurrence == TodoRecurrence.daily) {
      return 'Setiap hari • ${OrdinaFormatters.formatTime(todo.scheduledAt)}';
    }
    if (todo.recurrence == TodoRecurrence.yearly) {
      return '${todo.scheduledAt.day} ${OrdinaFormatters.monthShort(todo.scheduledAt.month)} • ${OrdinaFormatters.formatTime(todo.scheduledAt)}';
    }
    if (todo.recurrence == TodoRecurrence.custom) {
      return '${todo.customIntervalDescription} • ${OrdinaFormatters.formatTime(todo.scheduledAt)}';
    }
    return showDateLabel
        ? OrdinaFormatters.formatRelativeDateTime(todo.scheduledAt)
        : OrdinaFormatters.formatTime(todo.scheduledAt);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return OrdinaCard(
      radius: OrdinaRadii.md,
      padding: const EdgeInsets.all(OrdinaSpacing.lg),
      onTap: onTap,
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: todo.isDone ? OrdinaColors.secondary : Colors.transparent,
                  border: Border.all(
                    color: todo.isDone
                        ? OrdinaColors.secondary
                        : cs.outline,
                    width: 2,
                  ),
                ),
                child: todo.isDone
                    ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                    : null,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: OrdinaTypography.titleMd(
                    color: todo.isDone ? cs.onSurfaceVariant : cs.onSurface,
                  ).copyWith(
                    decoration: todo.isDone ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      todo.isDone
                          ? Icons.check_circle_outline_rounded
                          : (todo.isRecurring
                              ? Icons.event_repeat_rounded
                              : Icons.alarm_rounded),
                      size: 14,
                      color: todo.isAlarmMode && !todo.isDone
                          ? OrdinaColors.primary
                          : cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _scheduleSubtitle(),
                        style: OrdinaTypography.monoSm(
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildBadge(),
        ],
      ),
    );
  }
}

OverlayEntry? _activeTopToast;
Timer? _activeTopToastTimer;

void _dismissActiveTopToast() {
  _activeTopToastTimer?.cancel();
  _activeTopToastTimer = null;
  _activeTopToast?.remove();
  _activeTopToast = null;
}

/// Top pill confirmation toast matching Stitch `#save-toast` (`fixed top-gutter-xl`).
void showOrdinaToast(BuildContext context, String message, {bool isError = false}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  _dismissActiveTopToast();

  final entry = OverlayEntry(
    builder: (ctx) => _OrdinaTopToast(
      message: message,
      isError: isError,
      onDismiss: _dismissActiveTopToast,
    ),
  );

  _activeTopToast = entry;
  overlay.insert(entry);
  _activeTopToastTimer = Timer(const Duration(milliseconds: 2400), () {
    _dismissActiveTopToast();
  });
}

class _OrdinaTopToast extends StatefulWidget {
  const _OrdinaTopToast({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  @override
  State<_OrdinaTopToast> createState() => _OrdinaTopToastState();
}

class _OrdinaTopToastState extends State<_OrdinaTopToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.isError ? OrdinaColors.error : OrdinaColors.inverseSurface;
    final fg = widget.isError
        ? OrdinaColors.onError
        : OrdinaColors.inverseOnSurface;
    final iconColor = widget.isError
        ? OrdinaColors.onError
        : OrdinaColors.secondaryContainer;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: Center(
                child: Material(
                  color: Colors.transparent,
                  child: GestureDetector(
                    onTap: widget.onDismiss,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(OrdinaRadii.full),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x2E0B1C30),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.isError
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_rounded,
                            size: 18,
                            color: iconColor,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              widget.message,
                              style: OrdinaTypography.labelLg(color: fg),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Confirmation dialog matching `konfirmasi_hapus_transaksi`.
Future<bool> showOrdinaDeleteDialog(
  BuildContext context, {
  required String title,
  required String description,
  String confirmLabel = 'Ya, Hapus',
}) async {
  final cs = Theme.of(context).colorScheme;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OrdinaRadii.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OrdinaSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: OrdinaTypography.headlineMd(color: cs.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    style: TextButton.styleFrom(
                      backgroundColor: cs.surfaceContainerLow,
                      foregroundColor: cs.onSurface,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Batal',
                      style: OrdinaTypography.labelLg(color: cs.onSurface),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    style: TextButton.styleFrom(
                      backgroundColor: OrdinaColors.error,
                      foregroundColor: OrdinaColors.onError,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      confirmLabel,
                      style: OrdinaTypography.labelLg(color: OrdinaColors.onError),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Quick-Add Bottom Sheet matching `menu_tambah/code.html`.
Future<void> showQuickAddSheet(
  BuildContext context, {
  required VoidCallback onAddFinance,
  required VoidCallback onAddTodo,
}) {
  final cs = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: cs.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(OrdinaRadii.xl)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(OrdinaSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mau catat apa hari ini?',
                  style: OrdinaTypography.headlineMd(color: cs.onSurface),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => Navigator.of(ctx).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded, size: 20, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _QuickSheetTile(
              icon: Icons.payments_outlined,
              iconBg: OrdinaColors.secondaryTint,
              iconFg: OrdinaColors.secondary,
              title: 'Catat Keuangan',
              subtitle: 'Pemasukan, pengeluaran, atau transfer harian',
              onTap: () {
                Navigator.of(ctx).pop();
                onAddFinance();
              },
            ),
            const SizedBox(height: 10),
            _QuickSheetTile(
              icon: Icons.add_task_rounded,
              iconBg: OrdinaColors.primaryTint,
              iconFg: OrdinaColors.primary,
              title: 'Tambah To-Do & Pengingat',
              subtitle: 'Bisa alarm sekali atau berulang periodik',
              onTap: () {
                Navigator.of(ctx).pop();
                onAddTodo();
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _QuickSheetTile extends StatelessWidget {
  const _QuickSheetTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(OrdinaRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(OrdinaRadii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(OrdinaRadii.sm),
                ),
                child: Icon(icon, size: 22, color: iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: OrdinaTypography.titleMd(color: cs.onSurface)),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
