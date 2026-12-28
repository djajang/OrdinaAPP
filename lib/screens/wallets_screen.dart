import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import '../widgets/ordina_tour_overlay.dart';
import 'wallet_form_screen.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});

  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  final _totalCardKey = GlobalKey();
  final _addBtnKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;

    return ProcessTourWrapper(
      showTour: store.shouldShowTour(OrdinaTourIds.dompet),
      tourTitle: 'Tur Dompet & Rekening',
      onFinish: () => store.markTourSeen(OrdinaTourIds.dompet),
      steps: [
        TourStepItem(
          targetKey: _totalCardKey,
          title: 'Total Semua Sumber Dana',
          description:
              'Saldo seluruh dompet tunai, rekening bank, dan e-wallet kamu digabungkan otomatis di sini. Ketuk salah satu akun untuk mengubah saldo awal.',
          icon: Icons.account_balance_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _addBtnKey,
          title: 'Tambah Akun Baru',
          description:
              'Tambahkan Rekening Bank atau E-Wallet (GoPay, OVO, DANA, dll.) agar kamu bisa mencatat pengeluaran per dompet & transfer antar akun.',
          icon: Icons.add_circle_outline_rounded,
          highlightRadius: 999,
        ),
      ],
      child: Scaffold(
        backgroundColor: cs.surface,
        body: SafeArea(
          child: Column(
            children: [
              const OrdinaTaskHeader(title: 'Dompet & Rekening'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    OrdinaSpacing.pageMargin,
                    4,
                    OrdinaSpacing.pageMargin,
                    24,
                  ),
                  children: [
                    // Total Semua Akun
                    OrdinaCard(
                      key: _totalCardKey,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Semua Akun',
                                style: OrdinaTypography.labelMd(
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
                              Icons.account_balance_outlined,
                              color: OrdinaColors.primary,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    Text(
                      'Daftar Akun Aktif',
                      style: OrdinaTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 10),
                    ...store.wallets.map((w) {
                      final (bg, fg) = w.accentColors;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: OrdinaCard(
                          radius: OrdinaRadii.md,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => WalletFormScreen(existing: w),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius:
                                      BorderRadius.circular(OrdinaRadii.sm),
                                ),
                                child: Icon(w.icon, size: 20, color: fg),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      w.name,
                                      style: OrdinaTypography.titleMd(
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    Text(
                                      w.subtitle,
                                      style: OrdinaTypography.labelMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                OrdinaFormatters.formatRupiah(w.balance),
                                style:
                                    OrdinaTypography.monoMd(color: cs.onSurface),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // Fixed Bottom CTA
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
                  key: _addBtnKey,
                  label: 'Tambah Akun Baru',
                  icon: Icons.add_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WalletFormScreen()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
