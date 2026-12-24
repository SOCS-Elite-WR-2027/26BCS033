import 'package:material_ui/material_ui.dart';

import 'core/routing/app_shell.dart';
import 'core/services/dialer_service.dart';
import 'core/theme/app_theme.dart';
import 'state/safety_content_controller.dart';

class SnakeSafeApp extends StatelessWidget {
  const SnakeSafeApp({
    super.key,
    required this.controller,
    required this.dialer,
  });

  final SafetyContentController controller;
  final DialerService dialer;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnakeSafe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: AppShell(controller: controller, dialer: dialer),
    );
  }
}
