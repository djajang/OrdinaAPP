import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../theme/ordina_theme.dart';
import '../widgets/ordina_components.dart';

enum TodoSortOption { nearestTime, highestPriority, newestAdded }

enum TodoScheduleFilter { all, once, recurring }

class TodoFilterCriteria {
  const TodoFilterCriteria({
    this.sort = TodoSortOption.nearestTime,
    this.priority,
    this.schedule = TodoScheduleFilter.all,
  });

  final TodoSortOption sort;
  final TodoPriority? priority;
  final TodoScheduleFilter schedule;

  bool get isDefault =>
      sort == TodoSortOption.nearestTime &&
      priority == null &&
      schedule == TodoScheduleFilter.all;
}

Future<TodoFilterCriteria?> showTodoFilterSheet(
  BuildContext context, {
  required TodoFilterCriteria initial,
}) {
  final cs = Theme.of(context).colorScheme;
  return showModalBottomSheet<TodoFilterCriteria>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(OrdinaRadii.xl)),
    ),
    builder: (ctx) => _TodoFilterSheetBody(initial: initial),
  );
}

class _TodoFilterSheetBody extends StatefulWidget {
  const _TodoFilterSheetBody({required this.initial});

  final TodoFilterCriteria initial;

  @override
  State<_TodoFilterSheetBody> createState() => _TodoFilterSheetBodyState();
}

class _TodoFilterSheetBodyState extends State<_TodoFilterSheetBody> {
  late TodoSortOption _sort;
  TodoPriority? _priority;
  late TodoScheduleFilter _schedule;

  @override
  void initState() {
    super.initState();
    _sort = widget.initial.sort;
    _priority = widget.initial.priority;
    _schedule = widget.initial.schedule;
  }

  void _reset() {
    setState(() {
      _sort = TodoSortOption.nearestTime;
      _priority = null;
      _schedule = TodoScheduleFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(OrdinaSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter & Urutkan',
                  style: OrdinaTypography.headlineMd(color: cs.onSurface),
                ),
                Row(
                  children: [
                    OrdinaSecondaryChipButton(label: 'Reset', onTap: _reset),
                    const SizedBox(width: 8),
                    OrdinaCircleIconButton(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            Text(
              'Urutkan Berdasarkan',
              style: OrdinaTypography.titleMd(color: cs.onSurface),
            ),
            const SizedBox(height: 10),
            _SortOptionRow(
              label: 'Waktu Terdekat',
              selected: _sort == TodoSortOption.nearestTime,
              onTap: () => setState(() => _sort = TodoSortOption.nearestTime),
            ),
            const SizedBox(height: 6),
            _SortOptionRow(
              label: 'Prioritas Tertinggi',
              selected: _sort == TodoSortOption.highestPriority,
              onTap: () => setState(() => _sort = TodoSortOption.highestPriority),
            ),
            const SizedBox(height: 6),
            _SortOptionRow(
              label: 'Terbaru Ditambahkan',
              selected: _sort == TodoSortOption.newestAdded,
              onTap: () => setState(() => _sort = TodoSortOption.newestAdded),
            ),
            const SizedBox(height: 18),

            Text(
              'Prioritas',
              style: OrdinaTypography.titleMd(color: cs.onSurface),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterPill(
                  label: 'Semua',
                  selected: _priority == null,
                  onTap: () => setState(() => _priority = null),
                ),
                _FilterPill(
                  label: 'Penting',
                  selected: _priority == TodoPriority.high,
                  onTap: () => setState(() => _priority = TodoPriority.high),
                ),
                _FilterPill(
                  label: 'Sedang',
                  selected: _priority == TodoPriority.medium,
                  onTap: () => setState(() => _priority = TodoPriority.medium),
                ),
                _FilterPill(
                  label: 'Rendah',
                  selected: _priority == TodoPriority.low,
                  onTap: () => setState(() => _priority = TodoPriority.low),
                ),
              ],
            ),
            const SizedBox(height: 18),

            Text(
              'Jenis Jadwal',
              style: OrdinaTypography.titleMd(color: cs.onSurface),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterPill(
                  label: 'Semua',
                  selected: _schedule == TodoScheduleFilter.all,
                  onTap: () => setState(() => _schedule = TodoScheduleFilter.all),
                ),
                _FilterPill(
                  label: 'Sekali',
                  selected: _schedule == TodoScheduleFilter.once,
                  onTap: () => setState(() => _schedule = TodoScheduleFilter.once),
                ),
                _FilterPill(
                  label: 'Berulang Periodik',
                  selected: _schedule == TodoScheduleFilter.recurring,
                  onTap: () =>
                      setState(() => _schedule = TodoScheduleFilter.recurring),
                ),
              ],
            ),
            const SizedBox(height: 24),

            OrdinaPrimaryButton(
              label: 'Terapkan Filter',
              icon: Icons.check_rounded,
              onPressed: () {
                Navigator.of(context).pop(
                  TodoFilterCriteria(
                    sort: _sort,
                    priority: _priority,
                    schedule: _schedule,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SortOptionRow extends StatelessWidget {
  const _SortOptionRow({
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
      color: selected ? OrdinaColors.primaryTint : cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(OrdinaRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(OrdinaRadii.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(OrdinaRadii.md),
            border: Border.all(
              color: selected
                  ? OrdinaColors.primary.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: OrdinaTypography.bodyMd(
                  color: selected ? OrdinaColors.primary : cs.onSurface,
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: selected ? OrdinaColors.primary : cs.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
      color: selected ? OrdinaColors.primary : cs.surfaceContainerLow,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
