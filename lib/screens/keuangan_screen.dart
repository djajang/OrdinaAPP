import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/category_catalog.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import '../widgets/ordina_tour_overlay.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'riwayat_transaksi_screen.dart';
import 'transaction_detail_screen.dart';
import 'transaction_form_screen.dart';
import 'wallets_screen.dart';

class KeuanganScreen extends StatefulWidget {
  const KeuanganScreen({super.key, this.isActiveTab = false});

  final bool isActiveTab;

  @override
  State<KeuanganScreen> createState() => _KeuanganScreenState();
}

class _KeuanganScreenState extends State<KeuanganScreen> {
  TransactionType? _filter;
  final _balanceKey = GlobalKey();
  final _topExpenseKey = GlobalKey();
  final _historyHeaderKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();

    final topCategories = store.topExpenseCategories;
    final barColors = [
      OrdinaColors.primary,
      OrdinaColors.tertiary,
      OrdinaColors.secondary,
    ];

    final visibleTx = store.transactions.where((t) {
      if (_filter == null) return true;
      return t.type == _filter;
    }).take(6).toList();

    final showTour = widget.isActiveTab &&
        store.shouldShowTour(OrdinaTourIds.keuangan);

    return ProcessTourWrapper(
      showTour: showTour,
      tourTitle: 'Tur Keuangan',
      onFinish: () => store.markTourSeen(OrdinaTourIds.keuangan),
      steps: [
        TourStepItem(
          targetKey: _balanceKey,
          title: 'Saldo & Dompet',
          description:
              'Total saldo seluruh dompet beserta pemasukan & pengeluaran bulan berjalan. Ketuk kartu ini untuk kelola Dompet & Rekening.',
          icon: Icons.account_balance_wallet_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _topExpenseKey,
          title: 'Pengeluaran Terbesar',
          description:
              'Pantau 3 kategori pengeluaran terbesar bulan ini secara otomatis dalam bentuk progress bar.',
          icon: Icons.bar_chart_rounded,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _historyHeaderKey,
          title: 'Riwayat & Filter Transaksi',
          description:
              'Filter cepat Pengeluaran atau Pemasukan, atau ketuk Lihat semua untuk mencari transaksi berdasarkan dompet & tanggal.',
          icon: Icons.receipt_long_outlined,
          highlightRadius: OrdinaRadii.md,
        ),
      ],
      child: SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: OrdinaShellHeader(
              subtitle: OrdinaFormatters.formatFullDate(now),
              title: 'Keuangan',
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
                // Saldo Bulan Ini (tap to open Dompet & Rekening)
                OrdinaCard(
                  key: _balanceKey,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WalletsScreen()),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'Saldo Bulan Ini',
                                      style: OrdinaTypography.labelLg(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: OrdinaColors.primaryTint,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${store.wallets.length} dompet',
                                            style: OrdinaTypography.labelSm(
                                              color: OrdinaColors.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                            size: 14,
                                            color: OrdinaColors.primary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  OrdinaFormatters.formatRupiah(
                                    store.totalBalance,
                                  ),
                                  style: OrdinaTypography.displayLgMobile(
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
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
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: OrdinaColors.secondaryTint,
                                    borderRadius:
                                        BorderRadius.circular(OrdinaRadii.sm),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_downward_rounded,
                                    size: 18,
                                    color: OrdinaColors.secondary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pemasukan',
                                        style: OrdinaTypography.labelMd(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        OrdinaFormatters.formatCompactRupiah(
                                          store.monthlyIncome,
                                          withSign: true,
                                        ),
                                        style: OrdinaTypography.monoMd(
                                          color: OrdinaColors.secondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: OrdinaColors.errorContainer,
                                    borderRadius:
                                        BorderRadius.circular(OrdinaRadii.sm),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_upward_rounded,
                                    size: 18,
                                    color: OrdinaColors.onErrorContainer,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pengeluaran',
                                        style: OrdinaTypography.labelMd(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        OrdinaFormatters.formatCompactRupiah(
                                          -store.monthlyExpense,
                                          withSign: true,
                                        ),
                                        style: OrdinaTypography.monoMd(
                                          color: OrdinaColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Pengeluaran Terbesar
                OrdinaCard(
                  key: _topExpenseKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Pengeluaran Terbesar',
                              style:
                                  OrdinaTypography.titleMd(color: cs.onSurface),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            OrdinaFormatters.monthName(now.month),
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (topCategories.isEmpty)
                        Text(
                          'Belum ada pengeluaran bulan ini.',
                          style: OrdinaTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ),
                        )
                      else
                        ...topCategories.asMap().entries.map((entry) {
                          final i = entry.key;
                          final cat = entry.value;
                          final pct = (cat.percentage * 100).round();
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: i < topCategories.length - 1 ? 14 : 0,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cat.categoryName,
                                      style: OrdinaTypography.bodyMd(
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    Text(
                                      '${OrdinaFormatters.formatRupiah(cat.amount)} ($pct%)',
                                      style: OrdinaTypography.monoSm(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: cat.percentage,
                                    minHeight: 8,
                                    backgroundColor: cs.surfaceContainerLow,
                                    color: barColors[i % barColors.length],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Riwayat Transaksi Header
                Row(
                  key: _historyHeaderKey,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Riwayat Transaksi',
                        style: OrdinaTypography.titleLg(color: cs.onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrdinaSecondaryChipButton(
                      label: 'Lihat semua',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RiwayatTransaksiScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TxFilterPill(
                        label: 'Semua',
                        selected: _filter == null,
                        onTap: () => setState(() => _filter = null),
                      ),
                      const SizedBox(width: 8),
                      _TxFilterPill(
                        label: 'Pengeluaran',
                        selected: _filter == TransactionType.expense,
                        onTap: () =>
                            setState(() => _filter = TransactionType.expense),
                      ),
                      const SizedBox(width: 8),
                      _TxFilterPill(
                        label: 'Pemasukan',
                        selected: _filter == TransactionType.income,
                        onTap: () =>
                            setState(() => _filter = TransactionType.income),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Transaction list
                if (visibleTx.isEmpty)
                  OrdinaCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: OrdinaColors.secondaryTint,
                            borderRadius: BorderRadius.circular(OrdinaRadii.md),
                          ),
                          child: const Icon(
                            Icons.receipt_long_outlined,
                            color: OrdinaColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada catatan transaksi',
                          style: OrdinaTypography.titleMd(color: cs.onSurface),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mulai catat pemasukan atau pengeluaran pertamamu agar saldo & statistik tampil otomatis.',
                          textAlign: TextAlign.center,
                          style: OrdinaTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        OrdinaSecondaryChipButton(
                          label: 'Catat Transaksi',
                          icon: Icons.add_rounded,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TransactionFormScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...visibleTx.map(
                    (tx) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TransactionRowTile(
                        tx: tx,
                        subtitle: OrdinaFormatters.formatRelativeDateTime(
                          tx.dateTime,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                TransactionDetailScreen(txId: tx.id),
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
    ),
    );
  }
}

class _TxFilterPill extends StatelessWidget {
  const _TxFilterPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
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

class TransactionRowTile extends StatelessWidget {
  const TransactionRowTile({
    super.key,
    required this.tx,
    required this.subtitle,
    required this.onTap,
  });

  final TransactionItem tx;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg) = CategoryCatalog.colorsForCategory(
      tx.categoryId,
      isIncome: tx.type == TransactionType.income,
      isTransfer: tx.type == TransactionType.transfer,
    );

    final (amountText, amountColor) = switch (tx.type) {
      TransactionType.expense => (
          '-${OrdinaFormatters.formatRupiah(tx.amount)}',
          OrdinaColors.error
        ),
      TransactionType.income => (
          '+${OrdinaFormatters.formatRupiah(tx.amount)}',
          OrdinaColors.secondary
        ),
      TransactionType.transfer => (
          OrdinaFormatters.formatRupiah(tx.amount),
          OrdinaColors.primary
        ),
    };

    return OrdinaCard(
      radius: OrdinaRadii.md,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(OrdinaRadii.sm),
            ),
            child: Icon(
              CategoryCatalog.iconForKey(tx.categoryIcon),
              size: 20,
              color: fg,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: OrdinaTypography.titleMd(color: cs.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: OrdinaTypography.labelMd(color: cs.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountText,
            style: OrdinaTypography.monoMd(color: amountColor),
          ),
        ],
      ),
    );
  }
}
