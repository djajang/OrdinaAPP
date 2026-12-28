import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../widgets/ordina_components.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _slides = [
    (
      headlinePrefix: 'Keseharianmu, ',
      headlineAccent: 'Tertata',
      headlineSuffix: ' dalam Satu Tempat',
      body:
          'Catat keuangan harian, atur to-do berpengingat alarm, dan kelola rutinitas berulang dengan tenang.',
      icon: Icons.auto_awesome_rounded,
      cardTitle: 'Ringkas & Tenang',
      cardMetrics: ['Catat Keuangan', 'Pengingat Alarm', 'Event Rutin'],
    ),
    (
      headlinePrefix: 'Pengingat ',
      headlineAccent: 'Alarm Tepat Waktu',
      headlineSuffix: ' untuk Tugasmu',
      body:
          'Atur alarm berbunyi nyaring untuk tagihan, olahraga, atau jadwal penting — sekali jalan maupun berulang periodik.',
      icon: Icons.alarm_on_rounded,
      cardTitle: 'Alarm Berulang Otomatis',
      cardMetrics: ['Sen & Kam • 17:30', 'Tgl 10 • 09:00', 'Tunda 5 Menit'],
    ),
    (
      headlinePrefix: 'Pantau ',
      headlineAccent: 'Keuangan & Dompet',
      headlineSuffix: ' Tanpa Ribet',
      body:
          'Kelola dompet tunai, rekening bank, e-wallet, anggaran bulanan, dan sinkronkan dengan akun Google Firebase.',
      icon: Icons.account_balance_wallet_rounded,
      cardTitle: 'Kontrol Penuh Anggaran',
      cardMetrics: ['Dompet & Bank', 'Transfer Cepat', 'Peringatan 80%'],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _startLocal() async {
    await context.read<OrdinaStore>().completeOnboarding(markSignedIn: true);
  }

  void _openLogin() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OrdinaSpacing.pageMargin,
            vertical: OrdinaSpacing.lg,
          ),
          child: Column(
            children: [
              // Top Brand & Skip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(OrdinaRadii.md),
                        child: Image.asset(
                          'assets/images/ordina_logo.png',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'OrdinaApp',
                        style: OrdinaTypography.titleLg(color: cs.onSurface),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _startLocal,
                    style: TextButton.styleFrom(
                      foregroundColor: cs.onSurfaceVariant,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Lewati',
                      style: OrdinaTypography.labelMd(color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),

              // PageView Hero
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  itemCount: _slides.length,
                  itemBuilder: (context, idx) {
                    final slide = _slides[idx];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: OrdinaTypography.displayLgMobile(
                              color: cs.onSurface,
                            ),
                            children: [
                              TextSpan(text: slide.headlinePrefix),
                              TextSpan(
                                text: slide.headlineAccent,
                                style: const TextStyle(color: OrdinaColors.primary),
                              ),
                              TextSpan(text: slide.headlineSuffix),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.body,
                          style: OrdinaTypography.bodyLg(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 28),
                        _HeroIllustrationCard(
                          icon: slide.icon,
                          title: slide.cardTitle,
                          chips: slide.cardMetrics,
                        ),
                      ],
                    );
                  },
                ),
              ),

              // 3-Step Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active
                          ? OrdinaColors.primary
                          : OrdinaColors.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Bottom CTA
              OrdinaPrimaryButton(
                label: _pageIndex < _slides.length - 1
                    ? 'Lanjut'
                    : 'Mulai Sekarang',
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () {
                  if (_pageIndex < _slides.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                    );
                  } else {
                    _startLocal();
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Sudah punya akun? ',
                    style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                  GestureDetector(
                    onTap: _openLogin,
                    child: Text(
                      'Masuk',
                      style: OrdinaTypography.labelLg(color: OrdinaColors.primary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroIllustrationCard extends StatelessWidget {
  const _HeroIllustrationCard({
    required this.icon,
    required this.title,
    required this.chips,
  });

  final IconData icon;
  final String title;
  final List<String> chips;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF3525CD),
            Color(0xFF4F46E5),
            Color(0xFF006A61),
          ],
        ),
        borderRadius: BorderRadius.circular(OrdinaRadii.xl),
        boxShadow: OrdinaTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(OrdinaRadii.md),
            ),
            child: Icon(icon, size: 28, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: OrdinaTypography.headlineMd(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chips
                .map(
                  (c) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      c,
                      style: OrdinaTypography.monoSm(color: Colors.white),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
