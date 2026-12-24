import 'package:material_ui/material_ui.dart';

import '../../../core/models/safety_content.dart';
import '../../../core/safety/safety_copy.dart';
import '../../../core/services/dialer_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../state/safety_content_controller.dart';
import '../../emergency/screens/emergency_screen.dart';
import '../../emergency/screens/safety_guide_screen.dart';
import '../../emergency/widgets/emergency_help_panel.dart';
import '../../shared/widgets/availability_notice.dart';
import '../../shared/widgets/emergency_call_button.dart';
import '../../shared/widgets/offline_badge.dart';
import '../../shared/widgets/safety_banner.dart';
import '../../shared/widgets/source_footer.dart';

/// Home dashboard: emergency help is always the first thing on screen, with
/// the four primary actions underneath.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.dialer,
    required this.onOpenIdentify,
    required this.onOpenRescuers,
  });

  final SafetyContentController controller;
  final DialerService dialer;
  final VoidCallback onOpenIdentify;
  final VoidCallback onOpenRescuers;

  void _openFirstAid(BuildContext context) {
    final bundle = controller.bundle;
    if (bundle == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EmergencyScreen(bundle: bundle, dialer: dialer),
      ),
    );
  }

  void _openSafetyGuide(BuildContext context) {
    final bundle = controller.bundle;
    if (bundle == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SafetyGuideScreen(bundle: bundle, dialer: dialer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SnakeSafe')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                return switch (controller.state) {
                  SafetyContentLoading() => const _HomeLoading(),
                  SafetyContentUnavailable(:final reason) => _HomeUnavailable(
                      reason: reason,
                      dialer: dialer,
                    ),
                  SafetyContentReady(:final bundle) => _ReadyHome(
                      bundle: bundle,
                      dialer: dialer,
                      onOpenIdentify: onOpenIdentify,
                      onOpenRescuers: onOpenRescuers,
                      onOpenFirstAid: () => _openFirstAid(context),
                      onOpenSafetyGuide: () => _openSafetyGuide(context),
                    ),
                };
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Loading bundled safety guidance…',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeUnavailable extends StatelessWidget {
  const _HomeUnavailable({required this.reason, required this.dialer});

  final String reason;
  final DialerService dialer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.snakeColors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Container(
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
                      'Get emergency help now',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.onEmergencyContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                SafetyCopy.contentUnavailable,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onEmergencyContainer,
                ),
              ),
              const SizedBox(height: 16),
              EmergencyCallButton(
                number: SafetyCopy.defaultEmergencyNumber,
                dialer: dialer,
              ),
              const SizedBox(height: 8),
              Text(
                'Emergency number: ${SafetyCopy.defaultEmergencyNumber}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onEmergencyContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AvailabilityNotice(
          title: 'Safety content unavailable',
          message: 'First-aid guidance could not be loaded ($reason). '
              'Keep away from the snake and call emergency services.',
          icon: Icons.cloud_off_outlined,
          tone: AvailabilityTone.caution,
        ),
      ],
    );
  }
}

class _ReadyHome extends StatelessWidget {
  const _ReadyHome({
    required this.bundle,
    required this.dialer,
    required this.onOpenIdentify,
    required this.onOpenRescuers,
    required this.onOpenFirstAid,
    required this.onOpenSafetyGuide,
  });

  final SafetyContentBundle bundle;
  final DialerService dialer;
  final VoidCallback onOpenIdentify;
  final VoidCallback onOpenRescuers;
  final VoidCallback onOpenFirstAid;
  final VoidCallback onOpenSafetyGuide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: OfflineBadge(),
        ),
        const SizedBox(height: 12),
        EmergencyHelpPanel(
          bundle: bundle,
          dialer: dialer,
          onOpenFirstAid: onOpenFirstAid,
        ),
        const SizedBox(height: 20),
        Text('Choose an action', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        _ActionGrid(
          actions: [
            _ActionSpec(
              title: 'Identify Photo',
              subtitle: 'Compare a photo — demo guess only',
              icon: Icons.photo_camera_outlined,
              onTap: onOpenIdentify,
            ),
            _ActionSpec(
              title: 'Find Rescuer',
              subtitle: 'Authorised contacts by region',
              icon: Icons.phone_in_talk_outlined,
              onTap: onOpenRescuers,
            ),
            _ActionSpec(
              title: 'Snakebite Emergency',
              subtitle: 'First aid and call for help',
              icon: Icons.medical_services_outlined,
              onTap: onOpenFirstAid,
              emphasis: true,
            ),
            _ActionSpec(
              title: 'Safety Guide',
              subtitle: 'Prevent bites, handle encounters',
              icon: Icons.menu_book_outlined,
              onTap: onOpenSafetyGuide,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SafetyBanner(
          caution: true,
          icon: Icons.info_outline,
          message: 'Photo identification is only a demo guess. NEVER treat it '
              'as a reason to go near or touch a snake. Keep a safe distance.',
        ),
        const SizedBox(height: 16),
        SourceFooter(bundle: bundle),
      ],
    );
  }
}

class _ActionSpec {
  const _ActionSpec({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.emphasis = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool emphasis;
}

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({required this.actions});

  final List<_ActionSpec> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final singleColumn = constraints.maxWidth < 340 || scale > 1.45;
        if (singleColumn) {
          return Column(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _ActionCard(spec: actions[i]),
              ],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < actions.length; i += 2) {
          final hasSecond = i + 1 < actions.length;
          if (i > 0) rows.add(const SizedBox(height: 12));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _ActionCard(spec: actions[i])),
                  if (hasSecond) const SizedBox(width: 12),
                  if (hasSecond) Expanded(child: _ActionCard(spec: actions[i + 1])),
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.spec});

  final _ActionSpec spec;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.snakeColors;
    final background = spec.emphasis
        ? colors.emergencyContainer
        : scheme.surfaceContainer;
    final foreground = spec.emphasis ? colors.onEmergencyContainer : scheme.onSurface;
    final secondary =
        spec.emphasis ? colors.onEmergencyContainer : scheme.onSurfaceVariant;
    final iconColor = spec.emphasis ? colors.onEmergencyContainer : scheme.primary;

    return Material(
      color: background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: spec.emphasis ? colors.emergency : scheme.outline.withValues(alpha: 0.6),
          width: spec.emphasis ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: spec.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 112),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(spec.icon, size: 32, color: iconColor),
                const SizedBox(height: 10),
                Text(
                  spec.title,
                  style: theme.textTheme.titleMedium?.copyWith(color: foreground),
                ),
                const SizedBox(height: 4),
                Text(
                  spec.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: secondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
