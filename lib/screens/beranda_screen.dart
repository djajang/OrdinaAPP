import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/todo_item.dart';
import '../models/transaction_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/category_catalog.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import 'all_todos_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'todo_detail_screen.dart';
import 'todo_form_screen.dart';
import 'transaction_form_screen.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({
    super.key,
    required this.onSwitchTab,
    this.balanceCardKey,
    this.quickActionsKey,
  });

  final ValueChanged<int> onSwitchTab;
  final GlobalKey? balanceCardKey;
  final GlobalKey? quickActionsKey;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();

    final todayTodos = store.todayTodos;
    final recurringTodos = store.recurringTodos;
    final doneCount = store.todayDoneCount;
    final progress = store.todayProgress;
    final progressPct = (progress * 100).round();

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: OrdinaShellHeader(
              subtitle: OrdinaFormatters.formatFullDate(now),
              title:
                  '${OrdinaFormatters.greetingForHour(now.hour)}, ${store.profile.nickname}',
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
                // Saldo Bulan Ini Card
                OrdinaCard(
                  key: balanceCardKey,
                  onTap: () => onSwitchTab(1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saldo Bulan Ini',
                                style: OrdinaTypography.labelLg(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                OrdinaFormatters.formatRupiah(store.totalBalance),
                                style: OrdinaTypography.displayLgMobile(
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: OrdinaColors.primaryTint,
                              borderRadius: BorderRadius.circular(OrdinaRadii.md),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_outlined,
                              color: OrdinaColors.primary,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(color: cs.outlineVariant.withValues(alpha: 0.35), height: 1),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _FlowMiniTile(
                              icon: Icons.arrow_downward_rounded,
                              iconBg: OrdinaColors.secondaryTint,
                              iconFg: OrdinaColors.secondary,
                              label: 'Pemasukan',
                              value: OrdinaFormatters.formatCompactRupiah(
                                store.monthlyIncome,
                                withSign: true,
                              ),
                              valueColor: OrdinaColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _FlowMiniTile(
                              icon: Icons.arrow_upward_rounded,
                              iconBg: OrdinaColors.errorContainer,
                              iconFg: OrdinaColors.onErrorContainer,
                              label: 'Pengeluaran',
                              value: OrdinaFormatters.formatCompactRupiah(
                                -store.monthlyExpense,
                                withSign: true,
                              ),
                              valueColor: OrdinaColors.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 2-Column Daily Metrics
                Row(
                  children: [
                    Expanded(
                      child: OrdinaCard(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AllTodosScreen()),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: progress,
                                    strokeWidth: 5,
                                    backgroundColor: OrdinaColors.primaryTint,
                                    color: OrdinaColors.primary,
                                    strokeCap: StrokeCap.round,
                                  ),
                                  Text(
                                    '$progressPct%',
                                    style: OrdinaTypography.monoSm(
                                      color: cs.onSurface,
                                    ).copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'To-Do',
                                    style: OrdinaTypography.labelMd(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$doneCount/${todayTodos.length} tugas',
                                    style: OrdinaTypography.titleMd(
                                      color: cs.onSurface,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OrdinaCard(
                        onTap: () => onSwitchTab(2),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: OrdinaColors.tertiaryTint,
                                borderRadius: BorderRadius.circular(OrdinaRadii.sm),
                              ),
                              child: const Icon(
                                Icons.event_repeat_rounded,
                                color: OrdinaColors.tertiary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Event Rutin',
                                    style: OrdinaTypography.labelMd(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${recurringTodos.length} aktif',
                                    style: OrdinaTypography.titleMd(
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Aksi Cepat
                Text(
                  'Aksi Cepat',
                  style: OrdinaTypography.titleLg(color: cs.onSurface),
                ),
                const SizedBox(height: 12),
                Row(
                  key: quickActionsKey,
                  children: [
                    Expanded(
                      child: _QuickActionItem(
                        icon: Icons.arrow_upward_rounded,
                        iconBg: OrdinaColors.errorContainer,
                        iconFg: OrdinaColors.onErrorContainer,
                        label: 'Pengeluaran',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TransactionFormScreen(
                              initialType: TransactionType.expense,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickActionItem(
                        icon: Icons.arrow_downward_rounded,
                        iconBg: OrdinaColors.secondaryTint,
                        iconFg: OrdinaColors.secondary,
                        label: 'Pemasukan',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TransactionFormScreen(
                              initialType: TransactionType.income,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickActionItem(
                        icon: Icons.swap_horiz_rounded,
                        iconBg: OrdinaColors.primaryTint,
                        iconFg: OrdinaColors.primary,
                        label: 'Transfer',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TransactionFormScreen(
                              initialType: TransactionType.transfer,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickActionItem(
                        icon: Icons.add_task_rounded,
                        iconBg: OrdinaColors.tertiaryTint,
                        iconFg: OrdinaColors.tertiary,
                        label: 'Tugas',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const TodoFormScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Tugas & Pengingat Hari Ini
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Tugas & Pengingat',
                        style: OrdinaTypography.titleLg(color: cs.onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrdinaSecondaryChipButton(
                      label: 'Lihat semua',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AllTodosScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (todayTodos.isEmpty)
                  OrdinaCard(
                    child: Row(
                      children: [
                        const Icon(Icons.task_alt_rounded, color: OrdinaColors.secondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Belum ada tugas hari ini. Ketuk + untuk membuat pengingat alarm.',
                            style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...todayTodos.map(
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
                const SizedBox(height: 16),

                // Event Berulang Terdekat
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Event Berulang',
                        style: OrdinaTypography.titleLg(color: cs.onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrdinaSecondaryChipButton(
                      label: 'Jadwal',
                      onTap: () => onSwitchTab(2),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (recurringTodos.isEmpty)
                  OrdinaCard(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: OrdinaColors.tertiaryTint,
                            borderRadius: BorderRadius.circular(OrdinaRadii.sm),
                          ),
                          child: const Icon(
                            Icons.event_repeat_rounded,
                            color: OrdinaColors.tertiary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Belum ada event berulang',
                                style: OrdinaTypography.titleMd(
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                'Jadwalkan tagihan bulanan atau rutinitas mingguanmu.',
                                style: OrdinaTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...recurringTodos.take(3).map(
                        (ev) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _RecurringEventCard(
                            todo: ev,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => TodoDetailScreen(todoId: ev.id),
                              ),
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowMiniTile extends StatelessWidget {
  const _FlowMiniTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(OrdinaRadii.sm),
          ),
          child: Icon(icon, size: 18, color: iconFg),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: OrdinaTypography.labelMd(color: cs.onSurfaceVariant),
              ),
              Text(
                value,
                style: OrdinaTypography.monoMd(color: valueColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return OrdinaCard(
      radius: OrdinaRadii.md,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(OrdinaRadii.sm),
            ),
            child: Icon(icon, size: 20, color: iconFg),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: OrdinaTypography.labelSm(color: cs.onSurface),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _RecurringEventCard extends StatelessWidget {
  const _RecurringEventCard({
    required this.todo,
    required this.onTap,
  });

  final TodoItem todo;
  final VoidCallback onTap;

  String _subtitle() {
    final time = OrdinaFormatters.formatTime(todo.scheduledAt);
    switch (todo.recurrence) {
      case TodoRecurrence.monthly:
        return 'Setiap tanggal ${todo.scheduledAt.day} • $time';
      case TodoRecurrence.weekly:
        return '${OrdinaFormatters.formatWeekdaysList(todo.weekdays)} • $time';
      case TodoRecurrence.daily:
        return 'Setiap hari • $time';
      case TodoRecurrence.yearly:
        return 'Setiap ${todo.scheduledAt.day} ${OrdinaFormatters.monthShort(todo.scheduledAt.month)} • $time';
      case TodoRecurrence.custom:
        return '${todo.customIntervalDescription} • $time';
      case TodoRecurrence.once:
        return OrdinaFormatters.formatRelativeDateTime(todo.scheduledAt);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWarm = todo.recurrence == TodoRecurrence.monthly ||
        todo.recurrence == TodoRecurrence.custom;
    final iconBg = isWarm ? OrdinaColors.tertiaryTint : OrdinaColors.primaryTint;
    final iconFg = isWarm ? OrdinaColors.tertiary : OrdinaColors.primary;

    return OrdinaCard(
      radius: OrdinaRadii.md,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(OrdinaRadii.sm),
            ),
            child: Icon(
              CategoryCatalog.iconForKey(todo.iconKey ?? 'event_repeat'),
              color: iconFg,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: OrdinaTypography.titleMd(color: cs.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _subtitle(),
                  style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          isWarm
              ? OrdinaBadge.warning(todo.recurrenceLabel)
              : OrdinaBadge.status(todo.recurrenceLabel),
        ],
      ),
    );
  }
}
