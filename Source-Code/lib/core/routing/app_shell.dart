import 'package:material_ui/material_ui.dart';

import '../../core/services/dialer_service.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/identify/screens/identify_screen.dart';
import '../../features/rescuers/screens/rescuer_directory_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/species/screens/species_library_screen.dart';
import '../../state/safety_content_controller.dart';

/// Five-destination Material 3 shell. Home is always the default destination
/// and navigation labels are always visible.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller, required this.dialer});

  final SafetyContentController controller;
  final DialerService dialer;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(
        controller: widget.controller,
        dialer: widget.dialer,
        onOpenIdentify: () => _select(1),
        onOpenRescuers: () => _select(3),
      ),
      const IdentifyScreen(),
      const SpeciesLibraryScreen(),
      const RescuerDirectoryScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_camera_outlined),
            selectedIcon: Icon(Icons.photo_camera),
            label: 'Identify',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Species',
          ),
          NavigationDestination(
            icon: Icon(Icons.phone_in_talk_outlined),
            selectedIcon: Icon(Icons.phone_in_talk),
            label: 'Rescuers',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
