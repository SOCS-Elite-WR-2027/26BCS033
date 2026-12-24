import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/dialer_service.dart';
import 'data/repositories/asset_safety_content_repository.dart';
import 'state/safety_content_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safety content is bundled and loaded before the first frame so emergency
  // help is visible immediately: no login, no photo, no location permission
  // and no network request is involved.
  final controller = SafetyContentController(
    repository: AssetSafetyContentRepository(),
  );
  await controller.load();

  runApp(SnakeSafeApp(controller: controller, dialer: UrlLauncherDialer()));
}
