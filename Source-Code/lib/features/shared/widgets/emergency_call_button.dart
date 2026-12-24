import 'package:material_ui/material_ui.dart';

import '../../../core/services/dialer_service.dart';
import '../../../core/theme/app_theme.dart';

/// Large, high-contrast emergency call action (64 dp, emergency red).
///
/// Never hidden, never disabled by content loading, no confirmation step. If
/// the platform cannot open a dialer (for example on a desktop browser), the
/// number is shown as selectable text so it can be dialled manually.
class EmergencyCallButton extends StatefulWidget {
  const EmergencyCallButton({
    super.key,
    required this.number,
    required this.dialer,
  });

  final String number;
  final DialerService dialer;

  @override
  State<EmergencyCallButton> createState() => _EmergencyCallButtonState();
}

class _EmergencyCallButtonState extends State<EmergencyCallButton> {
  bool _dialling = false;

  Future<void> _handlePressed() async {
    if (_dialling) return;
    setState(() => _dialling = true);
    final outcome = await widget.dialer.dial(widget.number);
    if (!mounted) return;
    setState(() => _dialling = false);
    if (outcome != DialerOutcome.launched && mounted) {
      await _showManualFallback();
    }
  }

  Future<void> _showManualFallback() {
    final theme = Theme.of(context);
    final colors = context.snakeColors;
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Call emergency services'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your device could not open the dialer. Dial this number manually:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            SelectableText(
              widget.number,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.emergencyText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.snakeColors;
    final label = 'Call emergency services, ${widget.number}';
    return Semantics(
      button: true,
      label: label,
      onTap: _handlePressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: colors.emergency,
              foregroundColor: colors.onEmergency,
              minimumSize: const Size.fromHeight(64),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: theme.textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.onEmergency,
              ),
            ),
            onPressed: _handlePressed,
            icon: const Icon(Icons.call, size: 28),
            label: const Text(
              'Call emergency services',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
