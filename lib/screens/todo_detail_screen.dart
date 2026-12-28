import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/todo_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import 'alarm_ringing_screen.dart';
import 'todo_form_screen.dart';

class TodoDetailScreen extends StatelessWidget {
  const TodoDetailScreen({super.key, required this.todoId});

  final String todoId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final todo = store.todoById(todoId);
    final cs = Theme.of(context).colorScheme;

    if (todo == null) {
      return Scaffold(
        backgroundColor: cs.surface,
        body: SafeArea(
          child: Column(
            children: [
              const OrdinaTaskHeader(title: 'Detail Tugas'),
              Expanded(
                child: Center(
                  child: Text(
                    'Tugas tidak ditemukan',
                    style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final prioBadge = switch (todo.priority) {
      TodoPriority.high => OrdinaBadge.error('Penting'),
      TodoPriority.medium => OrdinaBadge.warning('Sedang'),
      TodoPriority.low => OrdinaBadge.status('Rendah'),
    };

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            const OrdinaTaskHeader(title: 'Detail Tugas'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  OrdinaSpacing.pageMargin,
                  4,
                  OrdinaSpacing.pageMargin,
                  24,
                ),
                children: [
                  // Ringkasan Tugas
                  OrdinaCard(
                    padding: const EdgeInsets.all(OrdinaSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OrdinaBadge.status(
                              todo.isRecurring
                                  ? 'Event Berulang'
                                  : 'Tugas Harian',
                            ),
                            prioBadge,
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          todo.title,
                          style: OrdinaTypography.headlineLg(
                            color: todo.isDone
                                ? cs.onSurfaceVariant
                                : cs.onSurface,
                          ).copyWith(
                            decoration:
                                todo.isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Divider(
                          color: cs.outlineVariant.withValues(alpha: 0.35),
                          height: 1,
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () => store.toggleTodoDone(todo.id),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tandai selesai hari ini',
                                style: OrdinaTypography.titleMd(
                                  color: cs.onSurface,
                                ),
                              ),
                              Checkbox(
                                value: todo.isDone,
                                activeColor: OrdinaColors.secondary,
                                shape: const CircleBorder(),
                                onChanged: (_) => store.toggleTodoDone(todo.id),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Jadwal & Pengingat
                  Text(
                    'Jadwal & Pengingat',
                    style: OrdinaTypography.titleMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: 10),
                  OrdinaCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrdinaSpacing.lg,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          label: 'Pengingat',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                todo.hasReminder
                                    ? Icons.alarm_rounded
                                    : Icons.alarm_off_rounded,
                                size: 18,
                                color: todo.hasReminder
                                    ? OrdinaColors.primary
                                    : cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                todo.hasReminder
                                    ? '${OrdinaFormatters.formatTime(todo.scheduledAt)} WIB'
                                    : 'Nonaktif',
                                style: OrdinaTypography.monoMd(
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: cs.outlineVariant.withValues(alpha: 0.35),
                          height: 1,
                        ),
                        _DetailRow(
                          label: 'Mode Notifikasi',
                          trailing: Text(
                            todo.isAlarmMode
                                ? 'Alarm Berbunyi (Penuh)'
                                : 'Notifikasi Standar',
                            style: OrdinaTypography.titleMd(
                              color: todo.isAlarmMode
                                  ? OrdinaColors.primary
                                  : cs.onSurface,
                            ),
                          ),
                        ),
                        Divider(
                          color: cs.outlineVariant.withValues(alpha: 0.35),
                          height: 1,
                        ),
                        _DetailRow(
                          label: 'Pengulangan',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.event_repeat_rounded,
                                size: 18,
                                color: OrdinaColors.tertiary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                todo.recurrenceLabel,
                                style: OrdinaTypography.titleMd(
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (todo.recurrence == TodoRecurrence.weekly &&
                            todo.weekdays.isNotEmpty) ...[
                          Divider(
                            color: cs.outlineVariant.withValues(alpha: 0.35),
                            height: 1,
                          ),
                          _DetailRow(
                            label: 'Hari Aktif',
                            trailing: Text(
                              OrdinaFormatters.formatWeekdaysList(todo.weekdays),
                              style: OrdinaTypography.titleMd(
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ],
                        if (todo.recurrence == TodoRecurrence.custom) ...[
                          Divider(
                            color: cs.outlineVariant.withValues(alpha: 0.35),
                            height: 1,
                          ),
                          _DetailRow(
                            label: 'Interval Kustom',
                            trailing: Text(
                              '${todo.customIntervalDescription} sekali',
                              style: OrdinaTypography.titleMd(
                                color: OrdinaColors.tertiary,
                              ),
                            ),
                          ),
                        ],
                        Divider(
                          color: cs.outlineVariant.withValues(alpha: 0.35),
                          height: 1,
                        ),
                        _DetailRow(
                          label: 'Mulai Tanggal',
                          trailing: Text(
                            OrdinaFormatters.formatDateLong(todo.scheduledAt),
                            style: OrdinaTypography.titleMd(color: cs.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Uji Alarm Cepat
                  OrdinaCard(
                    color: OrdinaColors.primaryTint,
                    onTap: () async {
                      final scheduled = await store.triggerTestAlarm(todo: todo);
                      if (!context.mounted) return;
                      if (scheduled) {
                        showOrdinaToast(
                          context,
                          'Alarm uji "${todo.title}" akan berbunyi dalam 5 detik...',
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            fullscreenDialog: true,
                            builder: (_) => AlarmRingingScreen(
                              previewTodo: todo,
                            ),
                          ),
                        );
                      }
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: OrdinaColors.primary,
                            borderRadius: BorderRadius.circular(OrdinaRadii.sm),
                          ),
                          child: const Icon(
                            Icons.notifications_active_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Uji Alarm Sekarang',
                                style: OrdinaTypography.titleMd(
                                  color: OrdinaColors.primary,
                                ),
                              ),
                              Text(
                                'Lihat tampilan layar penuh & bunyi alarm tugas ini',
                                style: OrdinaTypography.labelMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.play_arrow_rounded,
                          color: OrdinaColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Catatan
                  Text(
                    'Catatan',
                    style: OrdinaTypography.titleMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: 10),
                  OrdinaCard(
                    child: Text(
                      todo.note.isNotEmpty
                          ? todo.note
                          : 'Belum ada catatan tambahan untuk tugas ini.',
                      style: OrdinaTypography.bodyMd(
                        color: todo.note.isNotEmpty
                            ? cs.onSurface
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Fixed Bottom Action Bar
            Container(
              padding: const EdgeInsets.fromLTRB(
                OrdinaSpacing.pageMargin,
                14,
                OrdinaSpacing.pageMargin,
                16,
              ),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                boxShadow: OrdinaTheme.bottomBarShadow,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: TextButton.icon(
                      onPressed: () async {
                        final ok = await showOrdinaDeleteDialog(
                          context,
                          title: 'Hapus tugas ini?',
                          description:
                              'Tugas "${todo.title}" beserta jadwal alarmnya akan dihapus permanen.',
                        );
                        if (ok && context.mounted) {
                          await store.deleteTodo(todo.id);
                          if (!context.mounted) return;
                          showOrdinaToast(context, 'Tugas berhasil dihapus');
                          Navigator.of(context).pop();
                        }
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: OrdinaColors.errorContainer,
                        foregroundColor: OrdinaColors.onErrorContainer,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(
                        'Hapus',
                        style: OrdinaTypography.labelLg(
                          color: OrdinaColors.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: OrdinaPrimaryButton(
                      label: 'Ubah Tugas',
                      icon: Icons.edit_outlined,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TodoFormScreen(existing: todo),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.trailing});

  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Flexible(child: trailing),
        ],
      ),
    );
  }
}
