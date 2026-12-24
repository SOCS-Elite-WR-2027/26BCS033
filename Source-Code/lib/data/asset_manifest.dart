/// Bundled asset paths and expected schema versions.
///
/// Top-level `Common-Template/assets/` is documentation only; runtime content
/// ships from `Source-Code/assets/` as declared in `pubspec.yaml`.
class AppAssets {
  const AppAssets._();

  static const String safetyContent = 'assets/data/safety_content.json';
  static const String safetyContentSchemaVersion = '1';
}
