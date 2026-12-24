import 'package:material_ui/material_ui.dart';

import '../../../core/models/safety_content.dart';

/// Shows which version of the safety content is on screen, its source and its
/// honest review status.
class SourceFooter extends StatelessWidget {
  const SourceFooter({super.key, required this.bundle});

  final SafetyContentBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Text(
      'Safety content v${bundle.contentVersion} · Source: ${bundle.source.name} · '
      'Reviewed: ${bundle.reviewerLabel} (${bundle.reviewDateLabel})',
      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
    );
  }
}
