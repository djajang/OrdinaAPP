import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/category_catalog.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import 'transaction_form_screen.dart';

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.txId});

  final String txId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final tx = store.transactionById(txId);
    final cs = Theme.of(context).colorScheme;

    if (tx == null) {
      return Scaffold(
        backgroundColor: cs.surface,
        body: SafeArea(
          child: Column(
            children: [
              const OrdinaTaskHeader(title: 'Detail Transaksi'),
              Expanded(
                child: Center(
                  child: Text(
                    'Transaksi tidak ditemukan',
                    style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isTransfer = tx.type == TransactionType.transfer;
    final fromWallet = store.walletById(tx.walletId);
    final toWallet = store.walletById(tx.toWalletId);
    final (iconBg, iconFg) = CategoryCatalog.colorsForCategory(
      tx.categoryId,
      isIncome: tx.type == TransactionType.income,
      isTransfer: isTransfer,
    );

    final (badge, amountStr, amountColor) = switch (tx.type) {
      TransactionType.expense => (
          OrdinaBadge.error('Pengeluaran'),
          '-${OrdinaFormatters.formatRupiah(tx.amount)}',
          OrdinaColors.error,
        ),
      TransactionType.income => (
          OrdinaBadge.success('Pemasukan'),
          '+${OrdinaFormatters.formatRupiah(tx.amount)}',
          OrdinaColors.secondary,
        ),
      TransactionType.transfer => (
          OrdinaBadge.status('Transfer Dana'),
          OrdinaFormatters.formatRupiah(tx.amount),
          OrdinaColors.primary,
        ),
    };

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            OrdinaTaskHeader(
              title: isTransfer ? 'Detail Transfer' : 'Detail Transaksi',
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
                  // Summary Card
                  OrdinaCard(
                    padding: const EdgeInsets.all(OrdinaSpacing.xl),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(OrdinaRadii.md),
                          ),
                          child: Icon(
                            CategoryCatalog.iconForKey(tx.categoryIcon),
                            size: 28,
                            color: iconFg,
                          ),
                        ),
                        const SizedBox(height: 12),
                        badge,
                        const SizedBox(height: 8),
                        Text(
                          tx.title,
                          textAlign: TextAlign.center,
                          style: OrdinaTypography.headlineMd(color: cs.onSurface),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          amountStr,
                          style: OrdinaTypography.displayLgMobile(
                            color: amountColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${OrdinaFormatters.formatFullDate(tx.dateTime)} • ${OrdinaFormatters.formatTime(tx.dateTime)} WIB',
                          style: OrdinaTypography.labelMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Alur Sumber Dana (Transfer only)
                  if (isTransfer) ...[
                    Text(
                      'Alur Sumber Dana',
                      style: OrdinaTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 10),
                    OrdinaCard(
                      child: Column(
                        children: [
                          _TransferNodeRow(
                            icon: fromWallet?.icon ??
                                Icons.account_balance_outlined,
                            iconColor: cs.onSurface,
                            label: 'Dari',
                            walletName: fromWallet?.name ?? 'Rekening',
                            amountText:
                                '-${OrdinaFormatters.formatRupiah(tx.amount)}',
                            amountColor: OrdinaColors.error,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: OrdinaColors.primaryTint,
                              child: Icon(
                                Icons.arrow_downward_rounded,
                                size: 18,
                                color: OrdinaColors.primary,
                              ),
                            ),
                          ),
                          _TransferNodeRow(
                            icon: toWallet?.icon ?? Icons.wallet_outlined,
                            iconColor: OrdinaColors.secondary,
                            label: 'Ke',
                            walletName: toWallet?.name ?? 'E-Wallet',
                            amountText:
                                '+${OrdinaFormatters.formatRupiah(tx.amount)}',
                            amountColor: OrdinaColors.secondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Rincian Pencatatan
                  Text(
                    'Rincian Pencatatan',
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
                        if (!isTransfer) ...[
                          _InfoLine(
                            label: 'Kategori',
                            value: tx.categoryName,
                            icon: CategoryCatalog.iconForKey(tx.categoryIcon),
                            iconColor: iconFg,
                          ),
                          Divider(
                            color: cs.outlineVariant.withValues(alpha: 0.35),
                            height: 1,
                          ),
                          _InfoLine(
                            label: 'Sumber Dana',
                            value: fromWallet?.name ?? 'Dompet Utama',
                            icon: Icons.account_balance_wallet_outlined,
                            iconColor: OrdinaColors.secondary,
                          ),
                          Divider(
                            color: cs.outlineVariant.withValues(alpha: 0.35),
                            height: 1,
                          ),
                        ],
                        _InfoLine(
                          label: 'Tanggal',
                          value: OrdinaFormatters.formatDateLong(tx.dateTime),
                        ),
                        Divider(
                          color: cs.outlineVariant.withValues(alpha: 0.35),
                          height: 1,
                        ),
                        _InfoLine(
                          label: 'Waktu',
                          value: OrdinaFormatters.formatTime(tx.dateTime),
                          isMono: true,
                        ),
                        Divider(
                          color: cs.outlineVariant.withValues(alpha: 0.35),
                          height: 1,
                        ),
                        _InfoLine(
                          label: 'ID Catatan',
                          value: tx.code,
                          isMono: true,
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
                      tx.note.isNotEmpty
                          ? tx.note
                          : 'Tidak ada catatan tambahan.',
                      style: OrdinaTypography.bodyMd(
                        color: tx.note.isNotEmpty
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
                          title: isTransfer
                              ? 'Hapus catatan transfer?'
                              : 'Hapus transaksi ini?',
                          description: isTransfer
                              ? 'Transfer sebesar ${OrdinaFormatters.formatRupiah(tx.amount)} dari ${fromWallet?.name ?? 'Rekening'} ke ${toWallet?.name ?? 'Tujuan'} akan dihapus dan saldo dikembalikan.'
                              : 'Catatan ${tx.title} sebesar ${OrdinaFormatters.formatRupiah(tx.amount)} akan dihapus permanen dan saldo dompet disesuaikan.',
                        );
                        if (ok && context.mounted) {
                          await store.deleteTransaction(tx.id);
                          if (!context.mounted) return;
                          showOrdinaToast(context, 'Catatan berhasil dihapus');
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
                      label: isTransfer ? 'Ubah Transfer' : 'Ubah Transaksi',
                      icon: Icons.edit_outlined,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TransactionFormScreen(
                            initialType: tx.type,
                            existing: tx,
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

class _TransferNodeRow extends StatelessWidget {
  const _TransferNodeRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.walletName,
    required this.amountText,
    required this.amountColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String walletName;
  final String amountText;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(OrdinaRadii.md),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(OrdinaRadii.sm),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: OrdinaTypography.labelMd(color: cs.onSurfaceVariant),
                ),
                Text(
                  walletName,
                  style: OrdinaTypography.titleMd(color: cs.onSurface),
                ),
              ],
            ),
          ),
          Text(
            amountText,
            style: OrdinaTypography.monoSm(color: amountColor),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.isMono = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final bool isMono;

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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: iconColor ?? cs.onSurface),
                const SizedBox(width: 6),
              ],
              Text(
                value,
                style: isMono
                    ? OrdinaTypography.monoMd(color: cs.onSurface)
                    : OrdinaTypography.titleMd(color: cs.onSurface),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
