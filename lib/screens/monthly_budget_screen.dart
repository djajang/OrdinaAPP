import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import '../widgets/ordina_tour_overlay.dart';

class MonthlyBudgetScreen extends StatefulWidget {
  const MonthlyBudgetScreen({super.key});

  @override
  State<MonthlyBudgetScreen> createState() => _MonthlyBudgetScreenState();
}

class _MonthlyBudgetScreenState extends State<MonthlyBudgetScreen> {
  late TextEditingController _budgetCtrl;
  late bool _alert80;
  final _usageCardKey = GlobalKey();
  final _targetCardKey = GlobalKey();
  final _alertCardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final p = context.read<OrdinaStore>().profile;
    _budgetCtrl = TextEditingController(
      text: p.monthlyBudget > 0
          ? OrdinaFormatters.formatNumber(p.monthlyBudget)
          : '',
    );
    _alert80 = p.budgetAlert80;
  }

  @override
  void dispose() {
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final val = OrdinaFormatters.parseRupiahInput(_budgetCtrl.text);
    if (val <= 0) {
      showOrdinaToast(context, 'Masukkan batas anggaran lebih dari Rp 0', isError: true);
      return;
    }
    await context.read<OrdinaStore>().updateSettings(
          monthlyBudget: val,
          budgetAlert80: _alert80,
        );
    if (!mounted) return;
    showOrdinaToast(context, 'Anggaran bulanan diperbarui');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final currentBudget = OrdinaFormatters.parseRupiahInput(_budgetCtrl.text);
    final ratio = currentBudget > 0
        ? (store.monthlyExpense / currentBudget).clamp(0.0, 1.0)
        : 0.0;
    final pct = (ratio * 100).round();

    return ProcessTourWrapper(
      showTour: store.shouldShowTour(OrdinaTourIds.anggaran),
      tourTitle: 'Tur Anggaran Bulanan',
      onFinish: () => store.markTourSeen(OrdinaTourIds.anggaran),
      steps: [
        TourStepItem(
          targetKey: _usageCardKey,
          title: 'Pantau Pemakaian Bulan Ini',
          description:
              'Bar ini menghitung otomatis persentase pengeluaran bulan ini terhadap batas anggaranmu.',
          icon: Icons.donut_large_rounded,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _targetCardKey,
          title: 'Tentukan Batas Bulanan',
          description:
              'Ketik target pengeluaran maksimalmu atau pilih preset cepat 2 jt, 3 jt, atau 5 jt.',
          icon: Icons.savings_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _alertCardKey,
          title: 'Peringatan Otomatis 80%',
          description:
              'Jika aktif, OrdinaApp akan mengirim notifikasi saat pengeluaranmu mencapai 80% batas bulanan.',
          icon: Icons.notifications_active_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
      ],
      child: Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            const OrdinaTaskHeader(title: 'Anggaran Bulanan'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  OrdinaSpacing.pageMargin,
                  4,
                  OrdinaSpacing.pageMargin,
                  24,
                ),
                children: [
                  // Current Usage Summary
                  OrdinaCard(
                    key: _usageCardKey,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Terpakai Bulan Ini',
                              style: OrdinaTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '$pct%',
                              style: OrdinaTypography.monoSm(
                                color: ratio >= 0.8
                                    ? OrdinaColors.error
                                    : OrdinaColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 10,
                            backgroundColor: cs.surfaceContainerLow,
                            color: ratio >= 0.8
                                ? OrdinaColors.error
                                : OrdinaColors.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              OrdinaFormatters.formatRupiah(store.monthlyExpense),
                              style: OrdinaTypography.monoSm(color: cs.onSurface),
                            ),
                            Text(
                              'dari ${OrdinaFormatters.formatRupiah(currentBudget)}',
                              style: OrdinaTypography.monoSm(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Target Input Card
                  OrdinaCard(
                    key: _targetCardKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Batas Pengeluaran per Bulan',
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
                                controller: _budgetCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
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
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            ('2 jt', '2.000.000', 2000000),
                            ('3 jt', '3.000.000', 3000000),
                            ('5 jt', '5.000.000', 5000000),
                          ].map((preset) {
                            final active = currentBudget == preset.$3;
                            return InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () =>
                                  setState(() => _budgetCtrl.text = preset.$2),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? OrdinaColors.primaryTint
                                      : cs.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  preset.$1,
                                  style: OrdinaTypography.monoSm(
                                    color: active
                                        ? OrdinaColors.primary
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Alert Threshold
                  OrdinaCard(
                    key: _alertCardKey,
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
                            Icons.notifications_active_outlined,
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
                                'Peringatan 80%',
                                style:
                                    OrdinaTypography.titleMd(color: cs.onSurface),
                              ),
                              Text(
                                'Ingatkan saat mendekati batas',
                                style: OrdinaTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OrdinaSwitch(
                          value: _alert80,
                          onChanged: (v) => setState(() => _alert80 = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Fixed Submit Bar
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
                label: 'Simpan Anggaran',
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
