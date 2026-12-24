import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

enum AvailabilityTone { caution, neutral, emergency }

/// Explicit unavailable / empty / unknown / info panel with icon, text and an
/// optional safe fallback action.
class AvailabilityNotice extends StatelessWidget {
  const AvailabilityNotice({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline,
    this.tone = AvailabilityTone.caution,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final AvailabilityTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.snakeColors;
    final scheme = theme.colorScheme;

    final Color background;
    final Color foreground;
    final Color border;
    switch (tone) {
      case AvailabilityTone.caution:
        background = colors.caution;
        foreground = colors.onCaution;
        border = colors.cautionText;
      case AvailabilityTone.emergency:
        background = colors.emergencyContainer;
        foreground = colors.onEmergencyContainer;
        border = colors.emergency;
      case AvailabilityTone.neutral:
        background = scheme.surfaceContainer;
        foreground = scheme.onSurface;
        border = scheme.outline;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(color: foreground),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                foregroundColor: foreground,
                side: BorderSide(color: foreground, width: 1.5),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
