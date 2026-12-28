import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import 'keuangan_screen.dart';
import 'transaction_detail_screen.dart';

class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key});

  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen> {
  final _searchCtrl = TextEditingController();
  TransactionType? _typeFilter;
  String _walletFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final q = _searchCtrl.text.trim().toLowerCase();

    final filtered = store.transactions.where((tx) {
      if (_typeFilter != null && tx.type != _typeFilter) return false;
      if (_walletFilter != 'all' &&
          tx.walletId != _walletFilter &&
          tx.toWalletId != _walletFilter) {
        return false;
      }
      if (q.isNotEmpty &&
          !tx.title.toLowerCase().contains(q) &&
          !tx.categoryName.toLowerCase().contains(q) &&
          !tx.note.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();

    // Group by calendar date
    final Map<String, List<TransactionItem>> grouped = {};
    for (final tx in filtered) {
      final heading = OrdinaFormatters.formatDateGroupHeading(tx.dateTime);
      grouped.putIfAbsent(heading, () => []).add(tx);
    }

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            const OrdinaTaskHeader(title: 'Riwayat Transaksi'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  OrdinaSpacing.pageMargin,
                  4,
                  OrdinaSpacing.pageMargin,
                  24,
                ),
                children: [
                  // Search
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari catatan atau kategori...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: cs.onSurfaceVariant,
                      ),
                      fillColor: cs.surfaceContainerLowest,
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
                  const SizedBox(height: 12),

                  // Wallet Filter Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _walletFilter,
                    decoration: InputDecoration(
                      fillColor: cs.surfaceContainerLowest,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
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
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('Semua Dompet'),
                      ),
                      ...store.wallets.map(
                        (w) => DropdownMenuItem(
                          value: w.id,
                          child: Text(w.name),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _walletFilter = v);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Type Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _HistoryChip(
                          label: 'Semua',
                          selected: _typeFilter == null,
                          onTap: () => setState(() => _typeFilter = null),
                        ),
                        const SizedBox(width: 8),
                        _HistoryChip(
                          label: 'Pengeluaran',
                          selected: _typeFilter == TransactionType.expense,
                          onTap: () => setState(
                            () => _typeFilter = TransactionType.expense,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HistoryChip(
                          label: 'Pemasukan',
                          selected: _typeFilter == TransactionType.income,
                          onTap: () => setState(
                            () => _typeFilter = TransactionType.income,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HistoryChip(
                          label: 'Transfer',
                          selected: _typeFilter == TransactionType.transfer,
                          onTap: () => setState(
                            () => _typeFilter = TransactionType.transfer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (grouped.isEmpty)
                    OrdinaCard(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'Tidak ada transaksi yang cocok dengan filter.',
                          style: OrdinaTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ...grouped.entries.map((group) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.key,
                              style: OrdinaTypography.labelLg(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...group.value.map((tx) {
                              final fromName =
                                  store.walletById(tx.walletId)?.name ?? 'Dompet';
                              final toName =
                                  store.walletById(tx.toWalletId)?.name;
                              final timeStr =
                                  OrdinaFormatters.formatTime(tx.dateTime);
                              final sub = tx.type == TransactionType.transfer
                                  ? '$fromName → ${toName ?? 'Akun'} • $timeStr'
                                  : '$fromName • $timeStr';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: TransactionRowTile(
                                  tx: tx,
                                  subtitle: sub,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TransactionDetailScreen(txId: tx.id),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  const _HistoryChip({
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
