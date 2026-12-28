import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_notification.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import 'monthly_budget_screen.dart';
import 'todo_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategory? _filter;

  String _timeAgo(DateTime ts) {
    final diff = DateTime.now().difference(ts);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24 && ts.day == DateTime.now().day) {
      return '${diff.inHours} jam lalu';
    }
    return OrdinaFormatters.formatRelativeDateTime(ts);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();

    final list = store.notifications.where((n) {
      if (_filter == null) return true;
      return n.category == _filter;
    }).toList();

    final todayItems = list
        .where((n) =>
            n.timestamp.year == now.year &&
            n.timestamp.month == now.month &&
            n.timestamp.day == now.day)
        .toList();
    final earlierItems = list.where((n) => !todayItems.contains(n)).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdinaSpacing.pageMargin,
                OrdinaSpacing.lg,
                OrdinaSpacing.pageMargin,
                OrdinaSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OrdinaCircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Text(
                    'Notifikasi',
                    style: OrdinaTypography.headlineMd(color: cs.onSurface),
                  ),
                  OrdinaSecondaryChipButton(
                    label: 'Tandai dibaca',
                    onTap: () {
                      store.markAllNotificationsRead();
                      showOrdinaToast(
                        context,
                        'Semua notifikasi ditandai dibaca',
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  OrdinaSpacing.pageMargin,
                  4,
                  OrdinaSpacing.pageMargin,
                  24,
                ),
                children: [
                  Row(
                    children: [
                      _NotifChip(
                        label: 'Semua (${store.unreadNotificationCount})',
                        selected: _filter == null,
                        onTap: () => setState(() => _filter = null),
                      ),
                      const SizedBox(width: 8),
                      _NotifChip(
                        label: 'Pengingat',
                        selected: _filter == NotificationCategory.todo,
                        onTap: () => setState(
                          () => _filter = NotificationCategory.todo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _NotifChip(
                        label: 'Keuangan',
                        selected: _filter == NotificationCategory.finance,
                        onTap: () => setState(
                          () => _filter = NotificationCategory.finance,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (todayItems.isNotEmpty) ...[
                    Text(
                      'Hari Ini',
                      style: OrdinaTypography.labelLg(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...todayItems.map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NotificationCard(
                          item: n,
                          timeLabel: _timeAgo(n.timestamp),
                          onTap: () {
                            store.markNotificationRead(n.id);
                            if (n.targetId != null &&
                                store.todoById(n.targetId) != null) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TodoDetailScreen(todoId: n.targetId!),
                                ),
                              );
                            } else if (n.category ==
                                NotificationCategory.finance) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const MonthlyBudgetScreen(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (earlierItems.isNotEmpty) ...[
                    Text(
                      'Sebelumnya',
                      style: OrdinaTypography.labelLg(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...earlierItems.map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NotificationCard(
                          item: n,
                          timeLabel: _timeAgo(n.timestamp),
                          onTap: () => store.markNotificationRead(n.id),
                        ),
                      ),
                    ),
                  ],

                  if (list.isEmpty)
                    OrdinaCard(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'Belum ada notifikasi di kategori ini.',
                          style: OrdinaTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifChip extends StatelessWidget {
  const _NotifChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? OrdinaColors.primary : cs.surfaceContainerLowest,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: OrdinaTypography.labelMd(
              color: selected ? OrdinaColors.onPrimary : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.timeLabel,
    required this.onTap,
  });

  final AppNotification item;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (item.iconKey) {
      'alarm' => (
          OrdinaColors.errorContainer,
          OrdinaColors.onErrorContainer,
          Icons.alarm_rounded
        ),
      'wallet' => (
          OrdinaColors.tertiaryTint,
          OrdinaColors.tertiary,
          Icons.account_balance_wallet_outlined
        ),
      'event_repeat' => (
          OrdinaColors.primaryTint,
          OrdinaColors.primary,
          Icons.event_repeat_rounded
        ),
      _ => (
          OrdinaColors.secondaryTint,
          OrdinaColors.secondary,
          Icons.payments_outlined
        ),
    };

    return OrdinaCard(
      radius: OrdinaRadii.md,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(OrdinaRadii.sm),
            ),
            child: Icon(icon, size: 20, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: OrdinaTypography.titleMd(color: cs.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  item.body,
                  style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  timeLabel,
                  style: OrdinaTypography.monoSm(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (!item.isRead) ...[
            const SizedBox(width: 8),
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 4),
              decoration: const BoxDecoration(
                color: OrdinaColors.error,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
