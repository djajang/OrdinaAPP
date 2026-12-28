import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/alarm_service.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../widgets/ordina_components.dart';
import '../widgets/ordina_tour_overlay.dart';
import 'alarm_ringing_screen.dart';
import 'beranda_screen.dart';
import 'keuangan_screen.dart';
import 'pengaturan_screen.dart';
import 'todo_form_screen.dart';
import 'todo_list_screen.dart';
import 'transaction_form_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentTab = 0;
  StreamSubscription<AlarmSettings?>? _ringSub;
  int? _showingAlarmId;

  // GlobalKeys for the first-install interactive spotlight tour
  final GlobalKey _balanceCardKey = GlobalKey();
  final GlobalKey _quickActionsKey = GlobalKey();
  final GlobalKey _fabKey = GlobalKey();
  final GlobalKey _keuanganTabKey = GlobalKey();
  final GlobalKey _tugasTabKey = GlobalKey();
  final GlobalKey _pengaturanTabKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _ringSub = AlarmService.instance.ringingStream.listen(_onAlarmRinging);
    // Cold-start safety: if a real alarm woke the app before MainShellScreen mounted,
    // immediately present the single AlarmRingingScreen once.
    final active = AlarmService.instance.currentRinging;
    if (active != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onAlarmRinging(active));
    }
  }

  void _onAlarmRinging(AlarmSettings? settings) {
    if (!mounted || settings == null) return;
    if (_showingAlarmId == settings.id) return;
    _showingAlarmId = settings.id;

    Navigator.of(context)
        .push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => AlarmRingingScreen(alarmSettings: settings),
          ),
        )
        .then((_) => _showingAlarmId = null);
  }

  @override
  void dispose() {
    _ringSub?.cancel();
    super.dispose();
  }

  void _openQuickSheet() {
    showQuickAddSheet(
      context,
      onAddFinance: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
      ),
      onAddTodo: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TodoFormScreen()),
      ),
    );
  }

  List<TourStepItem> _buildTourSteps() => [
        TourStepItem(
          targetKey: _balanceCardKey,
          title: 'Ringkasan Saldo & Arus Kas',
          description:
              'Semua dimulai dari Rp 0. Setiap pemasukan dan pengeluaran yang kamu catat akan otomatis menghitung total saldo bulan ini.',
          icon: Icons.account_balance_wallet_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _quickActionsKey,
          title: 'Aksi Cepat Harian',
          description:
              'Satu ketukan untuk langsung mencatat pengeluaran, pemasukan, transfer antar dompet, atau membuat tugas baru.',
          icon: Icons.flash_on_rounded,
          highlightRadius: OrdinaRadii.md,
        ),
        TourStepItem(
          targetKey: _fabKey,
          title: 'Tombol Tambah Cepat (+)',
          description:
              'Dari halaman mana saja, ketuk tombol + di tengah ini untuk mencatat keuangan atau menjadwalkan pengingat alarm.',
          icon: Icons.add_circle_outline_rounded,
          highlightRadius: 999,
          padding: const EdgeInsets.all(8),
        ),
        TourStepItem(
          targetKey: _keuanganTabKey,
          title: 'Pantau Keuangan',
          description:
              'Lihat grafik kategori pengeluaran terbesar, filter riwayat transaksi, dan pantau anggaran bulananmu.',
          icon: Icons.pie_chart_outline_rounded,
          highlightRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        ),
        TourStepItem(
          targetKey: _tugasTabKey,
          title: 'To-Do & Alarm Berbunyi',
          description:
              'Buat daftar tugas dengan Mode Alarm Berbunyi (layar penuh & tunda 5 menit) serta jadwal berulang harian, mingguan, atau bulanan.',
          icon: Icons.alarm_on_rounded,
          highlightRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        ),
        TourStepItem(
          targetKey: _pengaturanTabKey,
          title: 'Dompet, Uji Alarm & Cloud',
          description:
              'Tambahkan Rekening Bank / E-Wallet, atur anggaran bulanan, uji suara alarm, dan sambungkan akun Google Firebase di menu Pengaturan.',
          icon: Icons.settings_outlined,
          highlightRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final showTour = store.shouldShowTour(OrdinaTourIds.beranda);

    final pages = [
      BerandaScreen(
        onSwitchTab: (i) => setState(() => _currentTab = i),
        balanceCardKey: _balanceCardKey,
        quickActionsKey: _quickActionsKey,
      ),
      KeuanganScreen(isActiveTab: _currentTab == 1 && !showTour),
      TodoListScreen(isActiveTab: _currentTab == 2 && !showTour),
      PengaturanScreen(
        onReplayTour: () async {
          setState(() => _currentTab = 0);
          await store.resetAllTours();
        },
      ),
    ];

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          IndexedStack(index: _currentTab, children: pages),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _OrdinaBottomNavBar(
              currentIndex: _currentTab,
              onTabSelected: (i) => setState(() => _currentTab = i),
              onFabTap: _openQuickSheet,
              fabKey: _fabKey,
              keuanganTabKey: _keuanganTabKey,
              tugasTabKey: _tugasTabKey,
              pengaturanTabKey: _pengaturanTabKey,
            ),
          ),
          if (showTour)
            Positioned.fill(
              child: OrdinaTourOverlay(
                tourLabel: 'Tur Beranda',
                steps: _buildTourSteps(),
                onFinish: () => store.markTourSeen(OrdinaTourIds.beranda),
              ),
            ),
        ],
      ),
    );
  }
}

class _OrdinaBottomNavBar extends StatelessWidget {
  const _OrdinaBottomNavBar({
    required this.currentIndex,
    required this.onTabSelected,
    required this.onFabTap,
    required this.fabKey,
    required this.keuanganTabKey,
    required this.tugasTabKey,
    required this.pengaturanTabKey,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onFabTap;
  final GlobalKey fabKey;
  final GlobalKey keuanganTabKey;
  final GlobalKey tugasTabKey;
  final GlobalKey pengaturanTabKey;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            border: Border(
              top: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            boxShadow: OrdinaTheme.bottomBarShadow,
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _NavTabButton(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: 'Beranda',
                      active: currentIndex == 0,
                      onTap: () => onTabSelected(0),
                    ),
                  ),
                  Expanded(
                    child: _NavTabButton(
                      key: keuanganTabKey,
                      icon: Icons.account_balance_wallet_outlined,
                      activeIcon: Icons.account_balance_wallet_rounded,
                      label: 'Keuangan',
                      active: currentIndex == 1,
                      onTap: () => onTabSelected(1),
                    ),
                  ),
                  const SizedBox(width: 64),
                  Expanded(
                    child: _NavTabButton(
                      key: tugasTabKey,
                      icon: Icons.task_alt_outlined,
                      activeIcon: Icons.task_alt_rounded,
                      label: 'Tugas',
                      active: currentIndex == 2,
                      onTap: () => onTabSelected(2),
                    ),
                  ),
                  Expanded(
                    child: _NavTabButton(
                      key: pengaturanTabKey,
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings_rounded,
                      label: 'Pengaturan',
                      active: currentIndex == 3,
                      onTap: () => onTabSelected(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -22,
          child: GestureDetector(
            key: fabKey,
            onTap: onFabTap,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: OrdinaColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: OrdinaColors.primary.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 28,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    super.key,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = active ? OrdinaColors.primary : cs.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(OrdinaRadii.sm),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: OrdinaTypography.labelSm(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
