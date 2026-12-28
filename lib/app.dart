import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/main_shell_screen.dart';
import 'screens/onboarding_screen.dart';
import 'state/ordina_store.dart';
import 'theme/ordina_theme.dart';

class OrdinaApp extends StatelessWidget {
  const OrdinaApp({super.key, this.store});

  final OrdinaStore? store;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OrdinaStore>(
      create: (_) {
        final s = store ?? OrdinaStore();
        if (!s.isLoaded) {
          s.init();
        }
        return s;
      },
      child: Consumer<OrdinaStore>(
        builder: (context, store, _) {
          return MaterialApp(
            title: 'OrdinaApp',
            debugShowCheckedModeBanner: false,
            theme: OrdinaTheme.light(),
            darkTheme: OrdinaTheme.dark(),
            themeMode: store.profile.themeMode,
            home: _AppEntryGate(store: store),
          );
        },
      ),
    );
  }
}

class _AppEntryGate extends StatelessWidget {
  const _AppEntryGate({required this.store});

  final OrdinaStore store;

  @override
  Widget build(BuildContext context) {
    if (!store.isLoaded) {
      return Scaffold(
        backgroundColor: OrdinaColors.surface,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/ordina_logo.png',
                  width: 72,
                  height: 72,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'OrdinaApp',
                style: OrdinaTypography.headlineLg(
                  color: OrdinaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!store.profile.hasSeenOnboarding) {
      return const OnboardingScreen();
    }

    return const MainShellScreen();
  }
}
