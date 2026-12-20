import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/vitality_theme.dart';
import 'core/widgets/apple_music_components.dart';
import 'features/action_plan/action_plan_tab.dart';
import 'features/nutrition/nourish_tab.dart';
import 'features/profile/profile_tab.dart';
import 'features/tracker/tracker_tab.dart';
import 'state/vitality_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: VitalityApp()));
}

class VitalityApp extends StatelessWidget {
  const VitalityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vyayam',
      debugShowCheckedModeBanner: false,
      theme: VitalityTheme.light(),
      home: const VitalityShell(),
    );
  }
}

class VitalityShell extends ConsumerWidget {
  const VitalityShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(tabIndexProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: VitalityColors.background,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: currentTab,
          children: const [
            ProfileTab(),
            ActionPlanTab(),
            TrackerTab(),
            NourishTab(),
          ],
        ),
      ),
      bottomNavigationBar: FrostedSurface(
        child: SafeArea(
          top: false,
          child: NavigationBar(
            height: 68,
            elevation: 0,
            backgroundColor: Colors.transparent,
            indicatorColor: VitalityColors.secondary,
            selectedIndex: currentTab,
            onDestinationSelected: (idx) =>
                ref.read(tabIndexProvider.notifier).setTab(idx),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(
                  Icons.person_rounded,
                  color: VitalityColors.primaryDark,
                ),
                label: strings.tr('tab_profile'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.spa_outlined),
                selectedIcon: const Icon(
                  Icons.spa_rounded,
                  color: VitalityColors.primaryDark,
                ),
                label: strings.tr('tab_plan'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.insights_outlined),
                selectedIcon: const Icon(
                  Icons.insights_rounded,
                  color: VitalityColors.primaryDark,
                ),
                label: strings.tr('tab_tracker'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.eco_outlined),
                selectedIcon: const Icon(
                  Icons.eco_rounded,
                  color: VitalityColors.primaryDark,
                ),
                label: strings.tr('tab_nourish'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
