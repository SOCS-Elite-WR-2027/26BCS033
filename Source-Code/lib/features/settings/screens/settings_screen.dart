import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/availability_notice.dart';

/// Placeholder for settings until region search, theme and content details
/// milestones land.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: const [
                AvailabilityNotice(
                  title: 'Settings coming soon',
                  message: 'Region selection, theme choice and content details '
                      'will appear here in a later milestone. Emergency help '
                      'does not depend on any of them.',
                  icon: Icons.settings_outlined,
                  tone: AvailabilityTone.neutral,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
