import 'package:material_ui/material_ui.dart';

import '../../../core/safety/safety_copy.dart';
import '../../shared/widgets/availability_notice.dart';

/// Placeholder for the species reference library until its milestone.
class SpeciesLibraryScreen extends StatelessWidget {
  const SpeciesLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Species')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: const [
                AvailabilityNotice(
                  title: 'Species library not built yet',
                  message: SafetyCopy.speciesUnavailable,
                  icon: Icons.menu_book_outlined,
                  tone: AvailabilityTone.neutral,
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
