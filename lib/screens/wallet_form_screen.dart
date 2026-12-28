import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/wallet_account.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';

class WalletFormScreen extends StatefulWidget {
  const WalletFormScreen({super.key, this.existing});

  final WalletAccount? existing;

  @override
  State<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends State<WalletFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late WalletType _type;
  late WalletAccent _accent;
  late final TextEditingController _balanceCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _noteCtrl;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.type ?? WalletType.bank;
    _accent = ex?.accent ?? WalletAccent.indigo;
    _balanceCtrl = TextEditingController(
      text: ex != null ? OrdinaFormatters.formatNumber(ex.balance) : '0',
    );
    _nameCtrl = TextEditingController(text: ex?.name ?? '');
    _noteCtrl = TextEditingController(text: ex?.subtitle ?? '');
  }

  @override
  void dispose() {
    _balanceCtrl.dispose();
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final balance = OrdinaFormatters.parseRupiahInput(_balanceCtrl.text);
    final wallet = WalletAccount(
      id: widget.existing?.id ?? 'wallet_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      subtitle: _noteCtrl.text.trim().isNotEmpty
          ? _noteCtrl.text.trim()
          : _type.name,
      type: _type,
      balance: balance,
      accent: _accent,
    );
    await context.read<OrdinaStore>().saveWallet(wallet, isEdit: _isEdit);
    if (!mounted) return;
    showOrdinaToast(
      context,
      _isEdit ? 'Akun berhasil diperbarui' : 'Akun baru ditambahkan',
    );
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ex = widget.existing;
    if (ex == null) return;
    final store = context.read<OrdinaStore>();
    if (store.wallets.length <= 1) {
      showOrdinaToast(
        context,
        'Minimal harus ada 1 akun dompet aktif.',
        isError: true,
      );
      return;
    }
    final ok = await showOrdinaDeleteDialog(
      context,
      title: 'Hapus dompet ini?',
      description:
          'Akun ${ex.name} akan dihapus dari daftar aktif. Riwayat transaksi lama tetap tersimpan.',
    );
    if (ok && mounted) {
      await store.deleteWallet(ex.id);
      if (!mounted) return;
      showOrdinaToast(context, 'Akun ${ex.name} dihapus');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            OrdinaTaskHeader(title: _isEdit ? 'Kelola Akun' : 'Tambah Akun'),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    OrdinaSpacing.pageMargin,
                    4,
                    OrdinaSpacing.pageMargin,
                    24,
                  ),
                  children: [
                    // Jenis Akun
                    Text(
                      'Jenis Akun',
                      style: OrdinaTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        (WalletType.cash, Icons.wallet_outlined, 'Tunai'),
                        (WalletType.bank, Icons.account_balance_outlined, 'Bank'),
                        (WalletType.ewallet, Icons.smartphone_outlined, 'E-Wallet'),
                      ].map((t) {
                        final selected = _type == t.$1;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(OrdinaRadii.md),
                              onTap: () => setState(() => _type = t.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? OrdinaColors.primaryTint
                                      : cs.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(OrdinaRadii.md),
                                  border: Border.all(
                                    color: selected
                                        ? OrdinaColors.primary
                                            .withValues(alpha: 0.35)
                                        : cs.outlineVariant
                                            .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      t.$2,
                                      size: 22,
                                      color: selected
                                          ? OrdinaColors.primary
                                          : cs.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      t.$3,
                                      style: OrdinaTypography.labelMd(
                                        color: selected
                                            ? OrdinaColors.primary
                                            : cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // Saldo Saat Ini
                    OrdinaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saldo Saat Ini',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                'Rp',
                                style: OrdinaTypography.headlineMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _balanceCtrl,
                                  keyboardType: TextInputType.number,
                                  style: OrdinaTypography.displayLgMobile(
                                    color: cs.onSurface,
                                  ),
                                  decoration: const InputDecoration(
                                    filled: false,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Divider(
                            color: cs.outlineVariant.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Perbarui saldo secara manual atau biarkan otomatis mengikuti transaksi.',
                            style: OrdinaTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Identitas Akun
                    OrdinaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nama Akun',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: BCA Utama, GoPay, Dompet',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Nama akun wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Keterangan Singkat',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _noteCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: Kebutuhan harian atau gaji',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Warna Label
                    Text(
                      'Warna Label',
                      style: OrdinaTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        (WalletAccent.indigo, 'Indigo', OrdinaColors.primary),
                        (WalletAccent.teal, 'Teal', OrdinaColors.secondary),
                        (WalletAccent.amber, 'Amber', OrdinaColors.tertiary),
                      ].map((c) {
                        final selected = _accent == c.$1;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => setState(() => _accent = c.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? OrdinaColors.primaryTint
                                      : cs.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: selected
                                        ? OrdinaColors.primary
                                            .withValues(alpha: 0.35)
                                        : cs.outlineVariant
                                            .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: c.$3,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      c.$2,
                                      style: OrdinaTypography.labelMd(
                                        color: selected
                                            ? OrdinaColors.primary
                                            : cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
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
                  if (_isEdit) ...[
                    Expanded(
                      flex: 1,
                      child: TextButton.icon(
                        onPressed: _delete,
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
                  ],
                  Expanded(
                    flex: 2,
                    child: OrdinaPrimaryButton(
                      label: 'Simpan Akun',
                      icon: Icons.check_rounded,
                      onPressed: _save,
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
