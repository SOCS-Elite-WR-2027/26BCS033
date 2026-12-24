import 'package:material_ui/material_ui.dart';

import '../../../core/models/safety_content.dart';
import '../../../core/services/dialer_service.dart';
import '../../shared/widgets/safety_banner.dart';
import '../../shared/widgets/source_footer.dart';
import '../widgets/emergency_help_panel.dart';

/// Safety guide: emergency help stays at the top, followed by offline
/// prevention and encounter guidance from the versioned bundle.
class SafetyGuideScreen extends StatelessWidget {
  const SafetyGuideScreen({
    super.key,
    required this.bundle,
    required this.dialer,
  });

  final SafetyContentBundle bundle;
  final DialerService dialer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Safety guide')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                EmergencyHelpPanel(
                  bundle: bundle,
                  dialer: dialer,
                  heading: 'Snakebite? Get help now',
                ),
                const SizedBox(height: 20),
                Text('Staying safe around snakes',
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                for (final item in bundle.safetyGuide) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                size: 24,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(item.body, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                const SafetyBanner(
                  caution: true,
                  icon: Icons.info_outline,
                  message: 'Treat every snake as venomous. Never move closer '
                      'to take a photo or to identify it.',
                ),
                const SizedBox(height: 16),
                SourceFooter(bundle: bundle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
