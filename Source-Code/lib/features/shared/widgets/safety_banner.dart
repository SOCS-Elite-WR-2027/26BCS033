import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Non-dismissible warning banner. Colour is always paired with an icon and
/// text; there is no green/success variant.
class SafetyBanner extends StatelessWidget {
  const SafetyBanner({
    super.key,
    required this.message,
    this.icon = Icons.warning_amber_rounded,
    this.caution = false,
  });

  final String message;
  final IconData icon;

  /// When true uses the amber caution container instead of the emergency one.
  final bool caution;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.snakeColors;
    final background = caution ? colors.caution : colors.emergencyContainer;
    final foreground = caution ? colors.onCaution : colors.onEmergencyContainer;
    final border = caution ? colors.cautionText : colors.emergency;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28, color: foreground),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
