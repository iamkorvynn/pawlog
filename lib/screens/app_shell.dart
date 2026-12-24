import 'package:material_ui/material_ui.dart';

import '../state/pawlog_controller.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/phosphor_shim.dart';
import 'add_edit_pet_screen.dart';
import 'form_sheets.dart';
import 'history_stats_screen.dart';
import 'home_screen.dart';
import 'pets_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';

/// Main application shell with M3 NavigationBar (Home, Pets, Today, History,
/// Settings) and animated contextual FAB.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _setTab(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  void _onFabPressed() {
    final controller = PawLogScope.of(context);
    if (_index == 2 && controller.activePets.isNotEmpty) {
      showCareScheduleSheet(context, petId: controller.activePets.first.id);
      return;
    }
    Navigator.of(context).push(
      PawPageRoute(
        builder: (_) => const AddEditPetScreen(),
        slideFromBottom: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showFab = _index == 0 || _index == 1 || _index == 2;
    final fabLabel = _index == 2 ? 'Add care' : 'Add pet';

    final pages = [
      HomeScreen(onNavigateTab: _setTab),
      const PetsScreen(),
      const TodayScreen(),
      const HistoryStatsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: showFab
          ? AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                ),
                child: child,
              ),
              child: FloatingActionButton.extended(
                key: ValueKey(fabLabel),
                onPressed: _onFabPressed,
                icon: AnimatedRotation(
                  turns: _index == 2 ? 0.25 : 0.0,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: const PhosphorIcon(
                    PhosphorIconsBold.plus,
                    size: 20,
                  ),
                ),
                label: Text(fabLabel),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _setTab,
        destinations: const [
          NavigationDestination(
            icon: PhosphorIcon(PhosphorIconsRegular.house, size: 22),
            selectedIcon: PhosphorIcon(PhosphorIconsFill.house, size: 22),
            label: 'Home',
          ),
          NavigationDestination(
            icon: PhosphorIcon(PhosphorIconsRegular.pawPrint, size: 22),
            selectedIcon: PhosphorIcon(PhosphorIconsFill.pawPrint, size: 22),
            label: 'Pets',
          ),
          NavigationDestination(
            icon: PhosphorIcon(PhosphorIconsRegular.calendarCheck, size: 22),
            selectedIcon:
                PhosphorIcon(PhosphorIconsFill.calendarCheck, size: 22),
            label: 'Today',
          ),
          NavigationDestination(
            icon: PhosphorIcon(PhosphorIconsRegular.chartBar, size: 22),
            selectedIcon: PhosphorIcon(PhosphorIconsFill.chartBar, size: 22),
            label: 'History',
          ),
          NavigationDestination(
            icon: PhosphorIcon(PhosphorIconsRegular.gear, size: 22),
            selectedIcon: PhosphorIcon(PhosphorIconsFill.gear, size: 22),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
