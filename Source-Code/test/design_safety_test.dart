import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snakesafe/core/models/safety_content.dart';
import 'package:snakesafe/core/models/value_state.dart';
import 'package:snakesafe/core/safety/safety_copy.dart';
import 'package:snakesafe/core/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('contrast', () {
    for (final entry in <String, ThemeData>{
      'light': AppTheme.light(),
      'dark': AppTheme.dark(),
    }.entries) {
      test('${entry.key} theme tokens meet WCAG AA for text', () {
        final theme = entry.value;
        final scheme = theme.colorScheme;
        final semantic = theme.extension<SnakeSemanticColors>()!;
        final pairs = <String, List<Color>>{
          'onSurface/surface': [scheme.onSurface, scheme.surface],
          'onSurfaceVariant/surface': [scheme.onSurfaceVariant, scheme.surface],
          'onPrimary/primary': [scheme.onPrimary, scheme.primary],
          'primary/surface': [scheme.primary, scheme.surface],
          'onEmergency/emergency': [semantic.onEmergency, semantic.emergency],
          'onEmergencyContainer/emergencyContainer': [
            semantic.onEmergencyContainer,
            semantic.emergencyContainer,
          ],
          'emergencyText/surface': [semantic.emergencyText, scheme.surface],
          'onCaution/caution': [semantic.onCaution, semantic.caution],
          'cautionText/surface': [semantic.cautionText, scheme.surface],
          'onInfoContainer/infoContainer': [
            semantic.onInfoContainer,
            semantic.infoContainer,
          ],
        };
        for (final pair in pairs.entries) {
          final ratio = _contrast(pair.value[0], pair.value[1]);
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason: '${entry.key} ${pair.key} contrast was '
                '${ratio.toStringAsFixed(2)}',
          );
        }
      });
    }
  });

  test('safety copy contains no forbidden reassuring phrases', () {
    final strings = <String>[
      SafetyCopy.snakeWarning,
      SafetyCopy.emergencyIntro,
      SafetyCopy.demoClassifierBadge,
      SafetyCopy.firstAidUnavailable,
      SafetyCopy.contentUnavailable,
      SafetyCopy.photoIdUnavailable,
      SafetyCopy.directoryUnavailable,
      SafetyCopy.speciesUnavailable,
      SafetyCopy.neverApproachShort,
    ].join(' ').toLowerCase();
    for (final phrase in SafetyCopy.forbiddenPhrases) {
      expect(strings.contains(phrase.toLowerCase()), isFalse,
          reason: 'Safety copy contains forbidden phrase: $phrase');
    }
  });

  test('app source and bundled content avoid green and forbidden phrases', () {
    final libFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(libFiles, isNotEmpty);

    // No green success palette anywhere in the app source.
    final greenPattern = RegExp(r'Colors\.(green|lightGreen|teal)|0xFF[0-9A-F]{2}(8B|8C|8D|9A|9B|9C|CD|DC|4C|5C|6C)[0-9A-F]{4}', caseSensitive: false);
    for (final file in libFiles) {
      final source = file.readAsStringSync();
      expect(greenPattern.hasMatch(source), isFalse,
          reason: 'Possible green colour token in ${file.path}');
    }

    // Forbidden phrases must not appear in UI copy, aside from the guard list
    // that defines them and this test.
    final copyFiles = <File>[
      ...libFiles.where((f) => !f.path.endsWith('safety_copy.dart')),
      File('assets/data/safety_content.json'),
    ];
    for (final file in copyFiles) {
      final text = file.readAsStringSync().toLowerCase();
      for (final phrase in SafetyCopy.forbiddenPhrases) {
        expect(text.contains(phrase.toLowerCase()), isFalse,
            reason: 'Forbidden phrase "$phrase" in ${file.path}');
      }
    }
  });

  test('bundled safety content is valid, versioned and uses the default number',
      () {
    final raw = File('assets/data/safety_content.json').readAsStringSync();
    final bundle = SafetyContentBundle.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(bundle.schemaVersion, '1');
    expect(bundle.contentVersion, isNotEmpty);
    expect(bundle.firstAidSteps, isNotEmpty);
    expect(bundle.doNot, isNotEmpty);
    expect(bundle.safetyGuide, isNotEmpty);
    expect(bundle.emergencyNumber.number, SafetyCopy.defaultEmergencyNumber);
    expect(bundle.reviewer, isA<Unknown<String>>());
    expect(bundle.emergencyIntro, contains('Do not wait for identification'));
  });
}
