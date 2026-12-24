import 'package:material_ui/material_ui.dart';

import '../../../core/models/safety_content.dart';
import '../../../core/services/dialer_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../shared/widgets/source_footer.dart';
import '../widgets/emergency_help_panel.dart';

/// Offline snakebite first aid: call action first, then bundled steps, the
/// "do not" list and the source/review footer.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key, required this.bundle, required this.dialer});

  final SafetyContentBundle bundle;
  final DialerService dialer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Snakebite emergency')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                EmergencyHelpPanel(bundle: bundle, dialer: dialer),
                const SizedBox(height: 20),
                Text('First aid steps', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  'Follow these steps while help is on the way.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                for (final step in bundle.firstAidSteps) ...[
                  _FirstAidStepCard(step: step),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                _DoNotCard(items: bundle.doNot),
                const SizedBox(height: 16),
                Text(
                  bundle.disclaimer,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                SourceFooter(bundle: bundle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FirstAidStepCard extends StatelessWidget {
  const _FirstAidStepCard({required this.step});

  final FirstAidStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${step.order}',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(step.body, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoNotCard extends StatelessWidget {
  const _DoNotCard({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.snakeColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.emergencyContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.emergency, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.block, size: 28, color: colors.onEmergencyContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Do not',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onEmergencyContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: colors.onEmergencyContainer,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onEmergencyContainer,
                      ),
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
