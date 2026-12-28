import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/todo_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import '../widgets/ordina_tour_overlay.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'todo_detail_screen.dart';
import 'todo_filter_sheet.dart';
import 'todo_form_screen.dart';

enum _TodoTabFilter { all, today, upcoming, recurring, done }

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key, this.isActiveTab = false});

  final bool isActiveTab;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final _searchCtrl = TextEditingController();
  _TodoTabFilter _tabFilter = _TodoTabFilter.all;
  TodoFilterCriteria _criteria = const TodoFilterCriteria();
  final _searchRowKey = GlobalKey();
  final _chipsKey = GlobalKey();
  final _listSectionKey = GlobalKey();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TodoItem> _applyFilters(List<TodoItem> items) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final filtered = items.where((item) {
      if (q.isNotEmpty &&
          !item.title.toLowerCase().contains(q) &&
          !item.note.toLowerCase().contains(q)) {
        return false;
      }

      final itemDay = DateTime(
        item.scheduledAt.year,
        item.scheduledAt.month,
        item.scheduledAt.day,
      );

      switch (_tabFilter) {
        case _TodoTabFilter.all:
          break;
        case _TodoTabFilter.today:
          if (item.isDone || item.isRecurring || itemDay != today) return false;
          break;
        case _TodoTabFilter.upcoming:
          if (item.isDone || item.isRecurring || !itemDay.isAfter(today)) {
            return false;
          }
          break;
        case _TodoTabFilter.recurring:
          if (item.isDone || !item.isRecurring) return false;
          break;
        case _TodoTabFilter.done:
          if (!item.isDone) return false;
          break;
      }

      if (_criteria.priority != null && item.priority != _criteria.priority) {
        return false;
      }

      if (_criteria.schedule == TodoScheduleFilter.once && item.isRecurring) {
        return false;
      }
      if (_criteria.schedule == TodoScheduleFilter.recurring && !item.isRecurring) {
        return false;
      }

      return true;
    }).toList();

    switch (_criteria.sort) {
      case TodoSortOption.nearestTime:
        filtered.sort((a, b) {
          if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
          return a.scheduledAt.compareTo(b.scheduledAt);
        });
        break;
      case TodoSortOption.highestPriority:
        filtered.sort((a, b) {
          if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
          return b.priorityWeight.compareTo(a.priorityWeight);
        });
        break;
      case TodoSortOption.newestAdded:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final filtered = _applyFilters(store.todos);

    final showTour = widget.isActiveTab &&
        store.shouldShowTour(OrdinaTourIds.daftarTodo);

    return ProcessTourWrapper(
      showTour: showTour,
      tourTitle: 'Tur Daftar Tugas',
      onFinish: () => store.markTourSeen(OrdinaTourIds.daftarTodo),
      steps: [
        TourStepItem(
          targetKey: _searchRowKey,
          title: 'Cari, Filter & Urutkan',
          description:
              'Cari tugas dengan cepat atau ketuk tombol filter di kanan untuk mengurutkan berdasarkan waktu terdekat & prioritas.',
          icon: Icons.tune_rounded,
          highlightRadius: 999,
        ),
        TourStepItem(
          targetKey: _chipsKey,
          title: 'Kategori Jadwal',
          description:
              'Pisahkan tugas Hari Ini, Mendatang, jadwal Berulang periodik, hingga tugas yang sudah Selesai.',
          icon: Icons.filter_list_rounded,
          highlightRadius: 999,
        ),
        TourStepItem(
          targetKey: _listSectionKey,
          title: 'Centang atau Uji Alarm',
          description:
              'Ketuk lingkaran untuk menandai selesai (alarm otomatis berhenti), atau buka detail tugas untuk ubah jadwal & uji alarm.',
          icon: Icons.alarm_on_rounded,
          highlightRadius: OrdinaRadii.lg,
        ),
      ],
      child: SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: OrdinaShellHeader(
              subtitle: OrdinaFormatters.formatFullDate(DateTime.now()),
              title: 'Daftar To-Do',
              unreadCount: store.unreadNotificationCount,
              initials: store.profile.initials,
              onNotificationsTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
              onProfileTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrdinaSpacing.pageMargin,
              4,
              OrdinaSpacing.pageMargin,
              112,
            ),
            sliver: SliverList.list(
              children: [
                // Search & Filter Row
                Row(
                  key: _searchRowKey,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow:
                              Theme.of(context).brightness == Brightness.light
                                  ? OrdinaTheme.cardShadow
                                  : null,
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Cari tugas atau pengingat...',
                            hintStyle: OrdinaTypography.bodyMd(
                              color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: cs.onSurfaceVariant,
                            ),
                            filled: true,
                            fillColor: cs.surfaceContainerLowest,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide(
                                color: cs.outlineVariant.withValues(alpha: 0.4),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide(
                                color: cs.outlineVariant.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrdinaCircleIconButton(
                      icon: Icons.tune_rounded,
                      tooltip: 'Filter & Urutkan',
                      badgeCount: _criteria.isDefault ? 0 : 1,
                      onTap: () async {
                        final res = await showTodoFilterSheet(
                          context,
                          initial: _criteria,
                        );
                        if (res != null) {
                          setState(() => _criteria = res);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Filter Chips
                SingleChildScrollView(
                  key: _chipsKey,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TabChip(
                        label: 'Semua',
                        selected: _tabFilter == _TodoTabFilter.all,
                        onTap: () => setState(() => _tabFilter = _TodoTabFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: 'Hari Ini',
                        selected: _tabFilter == _TodoTabFilter.today,
                        onTap: () =>
                            setState(() => _tabFilter = _TodoTabFilter.today),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: 'Mendatang',
                        selected: _tabFilter == _TodoTabFilter.upcoming,
                        onTap: () =>
                            setState(() => _tabFilter = _TodoTabFilter.upcoming),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: 'Berulang',
                        selected: _tabFilter == _TodoTabFilter.recurring,
                        onTap: () =>
                            setState(() => _tabFilter = _TodoTabFilter.recurring),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: 'Selesai',
                        selected: _tabFilter == _TodoTabFilter.done,
                        onTap: () =>
                            setState(() => _tabFilter = _TodoTabFilter.done),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (filtered.isEmpty)
                  OrdinaCard(
                    key: _listSectionKey,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: OrdinaColors.primaryTint,
                            borderRadius: BorderRadius.circular(OrdinaRadii.md),
                          ),
                          child: const Icon(
                            Icons.task_alt_rounded,
                            color: OrdinaColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada tugas di kategori ini',
                          style: OrdinaTypography.titleMd(color: cs.onSurface),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tambahkan tugas atau pengingat alarm baru agar harimu tetap teratur.',
                          textAlign: TextAlign.center,
                          style: OrdinaTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OrdinaSecondaryChipButton(
                          label: 'Tambah Tugas',
                          icon: Icons.add_rounded,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TodoFormScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    key: _listSectionKey,
                    children: filtered
                        .map(
                          (todo) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TodoRowCard(
                              todo: todo,
                              onToggle: () => store.toggleTodoDone(todo.id),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TodoDetailScreen(todoId: todo.id),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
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

class _TabChip extends StatelessWidget {
  const _TabChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
