import 'package:material_ui/material_ui.dart';

import '../../../core/safety/safety_copy.dart';
import '../../shared/widgets/availability_notice.dart';

/// Placeholder for the rescuer directory until its milestone. No contacts are
/// shown because no verified data has been supplied yet.
class RescuerDirectoryScreen extends StatelessWidget {
  const RescuerDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rescuers')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: const [
                AvailabilityNotice(
                  title: 'No verified rescuers loaded yet',
                  message: SafetyCopy.directoryUnavailable,
                  icon: Icons.phone_in_talk_outlined,
                  tone: AvailabilityTone.caution,
                ),
                SizedBox(height: 16),
                AvailabilityNotice(
                  title: 'Never approach a snake',
                  message: SafetyCopy.snakeWarning,
                  icon: Icons.warning_amber_rounded,
                  tone: AvailabilityTone.caution,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
