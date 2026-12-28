import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import 'alarm_ringing_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'monthly_budget_screen.dart';
import 'notifications_screen.dart';
import 'wallets_screen.dart';

class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key, this.onReplayTour});

  final VoidCallback? onReplayTour;

  Future<void> _pickCurrency(BuildContext context, OrdinaStore store) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Pilih Mata Uang')),
            ListTile(
              title: const Text('IDR (Rp) — Rupiah'),
              trailing: store.profile.currencyCode == 'IDR'
                  ? const Icon(Icons.check_rounded, color: OrdinaColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop('IDR'),
            ),
            ListTile(
              title: const Text('USD (\$) — US Dollar'),
              trailing: store.profile.currencyCode == 'USD'
                  ? const Icon(Icons.check_rounded, color: OrdinaColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop('USD'),
            ),
            ListTile(
              title: const Text('SGD (S\$) — Singapore Dollar'),
              trailing: store.profile.currencyCode == 'SGD'
                  ? const Icon(Icons.check_rounded, color: OrdinaColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop('SGD'),
            ),
          ],
        ),
      ),
    );
    if (choice != null) {
      await store.updateSettings(currencyCode: choice);
    }
  }

  Future<void> _pickTheme(BuildContext context, OrdinaStore store) async {
    final choice = await showModalBottomSheet<ThemeMode>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Pilih Tema Tampilan')),
            ListTile(
              leading: const Icon(Icons.light_mode_outlined),
              title: const Text('Terang (Keseharian)'),
              trailing: store.profile.themeMode == ThemeMode.light
                  ? const Icon(Icons.check_rounded, color: OrdinaColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(ThemeMode.light),
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Gelap'),
              trailing: store.profile.themeMode == ThemeMode.dark
                  ? const Icon(Icons.check_rounded, color: OrdinaColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(ThemeMode.dark),
            ),
            ListTile(
              leading: const Icon(Icons.brightness_auto_outlined),
              title: const Text('Ikuti Sistem'),
              trailing: store.profile.themeMode == ThemeMode.system
                  ? const Icon(Icons.check_rounded, color: OrdinaColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(ThemeMode.system),
            ),
          ],
        ),
      ),
    );
    if (choice != null) {
      await store.updateSettings(themeMode: choice);
    }
  }

  Future<void> _pickSummaryTime(BuildContext context, OrdinaStore store) async {
    final parts = store.profile.dailySummaryTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 7,
      minute: int.tryParse(parts.last) ?? 30,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      await store.updateSettings(dailySummaryTime: formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final p = store.profile;

    final backupLabel = p.lastBackupAt != null
        ? OrdinaFormatters.formatRelativeDateTime(p.lastBackupAt!).split('•').first.trim()
        : 'Belum pernah';

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: OrdinaShellHeader(
              subtitle: OrdinaFormatters.formatFullDate(DateTime.now()),
              title: 'Pengaturan',
              unreadCount: store.unreadNotificationCount,
              initials: p.initials,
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
                // Identity Block
                OrdinaCard(
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: OrdinaColors.primaryTint,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p.initials,
                          style: OrdinaTypography.headlineMd(
                            color: OrdinaColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.fullName,
                              style: OrdinaTypography.titleMd(
                                color: cs.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              p.email,
                              style: OrdinaTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OrdinaSecondaryChipButton(
                        label: 'Ubah',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Group 1: Keuangan
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'Keuangan',
                    style: OrdinaTypography.labelLg(color: cs.onSurfaceVariant),
                  ),
                ),
                OrdinaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingNavRow(
                        icon: Icons.payments_outlined,
                        iconBg: OrdinaColors.secondaryTint,
                        iconFg: OrdinaColors.secondary,
                        title: 'Mata Uang',
                        trailingText: p.currencyLabel,
                        isMono: true,
                        onTap: () => _pickCurrency(context, store),
                      ),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      _SettingNavRow(
                        icon: Icons.savings_outlined,
                        iconBg: OrdinaColors.primaryTint,
                        iconFg: OrdinaColors.primary,
                        title: 'Anggaran Bulanan',
                        trailingText: p.monthlyBudget > 0
                            ? OrdinaFormatters.formatRupiah(p.monthlyBudget)
                            : 'Belum diatur',
                        isMono: p.monthlyBudget > 0,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const MonthlyBudgetScreen(),
                          ),
                        ),
                      ),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      _SettingNavRow(
                        icon: Icons.account_balance_outlined,
                        iconBg: OrdinaColors.tertiaryTint,
                        iconFg: OrdinaColors.tertiary,
                        title: 'Dompet & Rekening',
                        trailingText: '${store.wallets.length} akun',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const WalletsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Group 2: Tugas & Pengingat
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'Tugas & Pengingat',
                    style: OrdinaTypography.labelLg(color: cs.onSurfaceVariant),
                  ),
                ),
                OrdinaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingToggleRow(
                        icon: Icons.notifications_active_outlined,
                        iconBg: OrdinaColors.primaryTint,
                        iconFg: OrdinaColors.primary,
                        title: 'Notifikasi Pengingat',
                        value: p.notificationsEnabled,
                        onChanged: (v) =>
                            store.updateSettings(notificationsEnabled: v),
                      ),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      _SettingNavRow(
                        icon: Icons.schedule_rounded,
                        iconBg: OrdinaColors.tertiaryTint,
                        iconFg: OrdinaColors.tertiary,
                        title: 'Ringkasan Harian',
                        trailingText: p.dailySummaryTime,
                        isMono: true,
                        onTap: () => _pickSummaryTime(context, store),
                      ),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      _SettingToggleRow(
                        icon: Icons.vibration_rounded,
                        iconBg: cs.surfaceContainerLow,
                        iconFg: cs.onSurface,
                        title: 'Suara & Getar Alarm',
                        value: p.soundAndVibrate,
                        onChanged: (v) =>
                            store.updateSettings(soundAndVibrate: v),
                      ),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      _SettingNavRow(
                        icon: Icons.alarm_on_rounded,
                        iconBg: OrdinaColors.errorContainer,
                        iconFg: OrdinaColors.onErrorContainer,
                        title: 'Uji Alarm Pengingat',
                        trailingText: '5 detik',
                        onTap: () async {
                          final scheduled = await store.triggerTestAlarm();
                          if (!context.mounted) return;
                          if (scheduled) {
                            showOrdinaToast(
                              context,
                              'Alarm uji akan berbunyi dalam 5 detik...',
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                fullscreenDialog: true,
                                builder: (_) => const AlarmRingingScreen(),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Group 3: Aplikasi & Data
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'Aplikasi & Data',
                    style: OrdinaTypography.labelLg(color: cs.onSurfaceVariant),
                  ),
                ),
                OrdinaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingNavRow(
                        icon: Icons.light_mode_outlined,
                        iconBg: cs.surfaceContainerLow,
                        iconFg: cs.onSurface,
                        title: 'Tema Tampilan',
                        trailingText: p.themeLabel,
                        onTap: () => _pickTheme(context, store),
                      ),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      _SettingNavRow(
                        icon: Icons.cloud_done_outlined,
                        iconBg: OrdinaColors.secondaryTint,
                        iconFg: OrdinaColors.secondary,
                        title: store.isFirebaseReady
                            ? 'Cadangkan ke Firebase'
                            : 'Cadangkan Data (Hybrid)',
                        trailingText:
                            store.isSyncing ? 'Menyinkronkan...' : backupLabel,
                        onTap: () async {
                          final msg = await store.syncToCloud();
                          if (!context.mounted) return;
                          showOrdinaToast(context, msg);
                        },
                      ),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        height: 1,
                      ),
                      _SettingNavRow(
                        icon: Icons.explore_outlined,
                        iconBg: OrdinaColors.primaryTint,
                        iconFg: OrdinaColors.primary,
                        title: 'Putar Ulang Tur Aplikasi',
                        trailingText: 'Panduan',
                        onTap: () {
                          if (onReplayTour != null) {
                            onReplayTour!();
                          } else {
                            store.resetTour();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Logout button
                OutlinedButton.icon(
                  onPressed: () async {
                    await store.signOut();
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: cs.surfaceContainerLowest,
                    foregroundColor: OrdinaColors.error,
                    side: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(OrdinaRadii.lg),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: Text(
                    'Keluar dari Akun',
                    style: OrdinaTypography.labelLg(color: OrdinaColors.error),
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

class _SettingNavRow extends StatelessWidget {
  const _SettingNavRow({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.trailingText,
    required this.onTap,
    this.isMono = false,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String trailingText;
  final VoidCallback onTap;
  final bool isMono;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(OrdinaSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(OrdinaRadii.sm),
              ),
              child: Icon(icon, size: 20, color: iconFg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: OrdinaTypography.titleMd(color: cs.onSurface),
              ),
            ),
            Text(
              trailingText,
              style: isMono
                  ? OrdinaTypography.monoSm(color: cs.onSurfaceVariant)
                  : OrdinaTypography.labelMd(color: cs.onSurfaceVariant),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: cs.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingToggleRow extends StatelessWidget {
  const _SettingToggleRow({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(OrdinaSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(OrdinaRadii.sm),
            ),
            child: Icon(icon, size: 20, color: iconFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: OrdinaTypography.titleMd(color: cs.onSurface),
            ),
          ),
          OrdinaSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
