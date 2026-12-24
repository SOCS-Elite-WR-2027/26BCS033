import 'package:material_ui/material_ui.dart';

import '../../../core/safety/safety_copy.dart';
import '../../shared/widgets/availability_notice.dart';

/// Placeholder for the photo identification tab until its milestone.
/// It states honestly that photo ID is not built yet and is only ever a guess.
class IdentifyScreen extends StatelessWidget {
  const IdentifyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Identify photo')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: const [
                AvailabilityNotice(
                  title: 'Photo identification not built yet',
                  message: SafetyCopy.photoIdUnavailable,
                  icon: Icons.photo_camera_outlined,
                  tone: AvailabilityTone.neutral,
                ),
                SizedBox(height: 16),
                AvailabilityNotice(
                  title: 'Photo ID will never be a safety guarantee',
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
