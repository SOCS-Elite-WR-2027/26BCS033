import 'package:material_ui/material_ui.dart';

import '../../../core/models/safety_content.dart';
import '../../../core/services/dialer_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../shared/widgets/emergency_call_button.dart';

/// Emergency help panel shown at the very top of Home, First Aid and the
/// Safety Guide. It depends only on bundled safety content and the dialer:
/// no login, no photo, no network and no permissions are involved.
class EmergencyHelpPanel extends StatelessWidget {
  const EmergencyHelpPanel({
    super.key,
    required this.bundle,
    required this.dialer,
    this.onOpenFirstAid,
    this.heading = 'Snakebite emergency',
  });

  final SafetyContentBundle bundle;
  final DialerService dialer;
  final VoidCallback? onOpenFirstAid;
  final String heading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.snakeColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
              Icon(
                Icons.warning_amber_rounded,
                size: 28,
                color: colors.onEmergencyContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  heading,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colors.onEmergencyContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            bundle.emergencyIntro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onEmergencyContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          EmergencyCallButton(
            number: bundle.emergencyNumber.number,
            dialer: dialer,
          ),
          const SizedBox(height: 8),
          Text(
            'Emergency number: ${bundle.emergencyNumber.number}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onEmergencyContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onOpenFirstAid != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpenFirstAid,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.onEmergencyContainer,
                  side: BorderSide(
                    color: colors.onEmergencyContainer,
                    width: 1.5,
                  ),
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.medical_services_outlined),
                label: const Text('Open first aid steps'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
