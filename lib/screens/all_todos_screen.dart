import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../widgets/ordina_components.dart';
import 'todo_detail_screen.dart';
import 'todo_form_screen.dart';

class AllTodosScreen extends StatelessWidget {
  const AllTodosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todayActive = store.todos.where((t) {
      if (t.isDone || t.isRecurring) return false;
      final d = DateTime(t.scheduledAt.year, t.scheduledAt.month, t.scheduledAt.day);
      return d == today;
    }).toList();

    final upcomingAndRecurring = store.todos.where((t) {
      if (t.isDone) return false;
      if (t.isRecurring) return true;
      final d = DateTime(t.scheduledAt.year, t.scheduledAt.month, t.scheduledAt.day);
      return d.isAfter(today);
    }).toList();

    final completed = store.todos.where((t) => t.isDone).toList();
    final totalToday = store.todayTodos.length;
    final doneToday = store.todayDoneCount;
    final progress = totalToday == 0 ? 0.0 : doneToday / totalToday;
    final pct = (progress * 100).round();

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            OrdinaTaskHeader(
              title: 'Tugas & Pengingat',
              trailing: OrdinaCircleIconButton(
                icon: Icons.add_rounded,
                tooltip: 'Tambah tugas baru',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TodoFormScreen()),
                ),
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
                  // Progres Hari Ini Card
                  OrdinaCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Progres Hari Ini',
                                  style: OrdinaTypography.labelMd(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$doneToday dari $totalToday selesai',
                                  style: OrdinaTypography.headlineMd(
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: OrdinaColors.primaryTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$pct%',
                                style: OrdinaTypography.monoMd(
                                  color: OrdinaColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: cs.surfaceContainerLow,
                            color: OrdinaColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Hari Ini
                  _SectionRow(
                    title: 'Hari Ini',
                    countLabel: '${todayActive.length} aktif',
                  ),
                  const SizedBox(height: 10),
                  if (todayActive.isEmpty)
                    OrdinaCard(
                      child: Text(
                        totalToday == 0
                            ? 'Belum ada tugas untuk hari ini.'
                            : 'Semua tugas hari ini sudah selesai!',
                        style: OrdinaTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    ...todayActive.map(
                      (todo) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TodoRowCard(
                          todo: todo,
                          showDateLabel: false,
                          onToggle: () => store.toggleTodoDone(todo.id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TodoDetailScreen(todoId: todo.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),

                  // Mendatang & Berulang
                  _SectionRow(
                    title: 'Mendatang & Berulang',
                    countLabel: '${upcomingAndRecurring.length} jadwal',
                  ),
                  const SizedBox(height: 10),
                  if (upcomingAndRecurring.isEmpty)
                    OrdinaCard(
                      child: Text(
                        'Belum ada jadwal mendatang atau berulang.',
                        style: OrdinaTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    ...upcomingAndRecurring.map(
                      (todo) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TodoRowCard(
                          todo: todo,
                          onToggle: () => store.toggleTodoDone(todo.id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TodoDetailScreen(todoId: todo.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),

                  // Selesai
                  _SectionRow(
                    title: 'Selesai',
                    countLabel: '${completed.length} tugas',
                  ),
                  const SizedBox(height: 10),
                  if (completed.isEmpty)
                    OrdinaCard(
                      child: Text(
                        'Belum ada tugas yang selesai.',
                        style: OrdinaTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    ...completed.map(
                      (todo) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TodoRowCard(
                          todo: todo,
                          showDateLabel: false,
                          onToggle: () => store.toggleTodoDone(todo.id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TodoDetailScreen(todoId: todo.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Bottom Action Bar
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
              child: OrdinaPrimaryButton(
                label: 'Tambah Tugas Baru',
                icon: Icons.add_task_rounded,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TodoFormScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.title, required this.countLabel});

  final String title;
  final String countLabel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: OrdinaTypography.titleMd(color: cs.onSurface)),
        Text(
          countLabel,
          style: OrdinaTypography.labelMd(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
