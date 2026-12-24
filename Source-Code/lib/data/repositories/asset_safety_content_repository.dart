import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/models/safety_content.dart';
import '../../core/services/safety_content_repository.dart';
import '../asset_manifest.dart';

/// Loads the versioned safety bundle from local bundled assets only.
class AssetSafetyContentRepository implements SafetyContentRepository {
  AssetSafetyContentRepository({AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<SafetyContentBundle> load() async {
    final String raw;
    try {
      raw = await _bundle.loadString(AppAssets.safetyContent);
    } catch (_) {
      throw const ContentUnavailableException(
        'safety_content.json is missing or could not be read',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      throw const ContentUnavailableException(
        'safety_content.json is not valid JSON',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ContentUnavailableException(
        'safety_content.json has an unexpected shape',
      );
    }

    try {
      return SafetyContentBundle.fromJson(decoded);
    } on FormatException catch (e) {
      throw ContentUnavailableException(
        'safety_content.json failed validation: ${e.message}',
      );
    } on TypeError {
      throw const ContentUnavailableException(
        'safety_content.json contains malformed values',
      );
    }
  }
}
