import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snakesafe/app.dart';
import 'package:snakesafe/core/models/safety_content.dart';
import 'package:snakesafe/core/services/dialer_service.dart';
import 'package:snakesafe/core/services/safety_content_repository.dart';
import 'package:snakesafe/state/safety_content_controller.dart';

class _FakeDialer implements DialerService {
  _FakeDialer({this.outcome = DialerOutcome.launched});

  final DialerOutcome outcome;
  final List<String> calls = <String>[];

  @override
  Future<DialerOutcome> dial(String number) async {
    calls.add(number);
    return outcome;
  }
}

/// Reads the real bundled JSON from disk (synchronous future) so widget tests
/// exercise the exact asset in the fake-async test zone without platform I/O.
class _FileSafetyRepository implements SafetyContentRepository {
  @override
  Future<SafetyContentBundle> load() async {
    final raw = File('assets/data/safety_content.json').readAsStringSync();
    return SafetyContentBundle.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }
}

Future<SafetyContentController> _loadedController() async {
  final controller = SafetyContentController(
    repository: _FileSafetyRepository(),
  );
  await controller.load();
  return controller;
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required SafetyContentController controller,
  required DialerService dialer,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(SnakeSafeApp(controller: controller, dialer: dialer));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home shows emergency help before the four actions',
      (tester) async {
    final controller = await _loadedController();
    final dialer = _FakeDialer();
    await _pumpApp(tester, controller: controller, dialer: dialer);

    expect(find.text('SnakeSafe'), findsOneWidget);
    expect(find.text('Snakebite emergency'), findsOneWidget);
    expect(find.text('Call emergency services'), findsOneWidget);
    expect(find.text('Open first aid steps'), findsOneWidget);
    expect(find.text('Emergency number: 112'), findsOneWidget);

    // Four requested home actions.
    expect(find.text('Identify Photo'), findsOneWidget);
    expect(find.text('Find Rescuer'), findsOneWidget);
    expect(find.text('Snakebite Emergency'), findsOneWidget);
    expect(find.text('Safety Guide'), findsOneWidget);

    // Emergency help sits above the action grid.
    final callY = tester.getTopLeft(find.text('Call emergency services')).dy;
    final actionsY = tester.getTopLeft(find.text('Identify Photo')).dy;
    expect(callY, lessThan(actionsY));

    // No login, upload or location wording is requested on Home.
    expect(find.textContaining('Login'), findsNothing);
    expect(find.textContaining('Sign in'), findsNothing);
    expect(find.textContaining('location permission'), findsNothing);
    expect(find.textContaining('Upload'), findsNothing);

    // Emergency call button is at least 64 dp tall.
    final buttonSize = tester.getSize(
      find.ancestor(
        of: find.text('Call emergency services'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(buttonSize.height, greaterThanOrEqualTo(64));
  });

  testWidgets('tapping call dials the bundled emergency number',
      (tester) async {
    final controller = await _loadedController();
    final dialer = _FakeDialer();
    await _pumpApp(tester, controller: controller, dialer: dialer);

    await tester.tap(find.text('Call emergency services'));
    await tester.pumpAndSettle();

    expect(dialer.calls, <String>['112']);
  });

  testWidgets('dialer failure shows the number as selectable fallback text',
      (tester) async {
    final controller = await _loadedController();
    final dialer = _FakeDialer(outcome: DialerOutcome.noHandler);
    await _pumpApp(tester, controller: controller, dialer: dialer);

    await tester.tap(find.text('Call emergency services'));
    await tester.pumpAndSettle();

    expect(dialer.calls, <String>['112']);
    expect(
      find.text('Your device could not open the dialer. Dial this number manually:'),
      findsOneWidget,
    );
    expect(find.byType(SelectableText), findsOneWidget);
  });

  testWidgets('home actions navigate to emergency, guide and tabs',
      (tester) async {
    final controller = await _loadedController();
    final dialer = _FakeDialer();
    await _pumpApp(tester, controller: controller, dialer: dialer);

    // Identify Photo action switches to the Identify tab.
    await tester.tap(find.text('Identify Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Photo identification not built yet'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    // Find Rescuer action switches to the Rescuers tab.
    await tester.tap(find.text('Find Rescuer'));
    await tester.pumpAndSettle();
    expect(find.text('No verified rescuers loaded yet'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    // Snakebite Emergency action opens offline first aid with call action.
    await tester.ensureVisible(find.text('Snakebite Emergency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snakebite Emergency'));
    await tester.pumpAndSettle();
    expect(find.text('First aid steps'), findsOneWidget);
    expect(find.text('Call for emergency help now'), findsOneWidget);
    expect(find.text('Call emergency services'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Safety Guide action opens the bundled guide.
    await tester.ensureVisible(find.text('Safety Guide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Safety Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Staying safe around snakes'), findsOneWidget);
    expect(find.text('Keep a safe distance'), findsOneWidget);
    expect(find.text('Call emergency services'), findsOneWidget);
  });

  testWidgets('home renders at 200% text scale without overflow',
      (tester) async {
    final controller = await _loadedController();
    final dialer = _FakeDialer();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(SnakeSafeApp(controller: controller, dialer: dialer));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Call emergency services'), findsOneWidget);
  });
}
