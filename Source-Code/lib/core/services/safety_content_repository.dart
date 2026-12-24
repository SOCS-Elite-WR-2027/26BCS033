import '../../core/models/safety_content.dart';

/// Thrown when bundled safety content is missing, malformed or has an
/// unsupported schema. Callers surface this as an explicit unavailable state.
class ContentUnavailableException implements Exception {
  const ContentUnavailableException(this.message);

  final String message;

  @override
  String toString() => 'ContentUnavailableException: $message';
}

abstract interface class SafetyContentRepository {
  /// Loads the versioned safety bundle. Throws [ContentUnavailableException]
  /// when the content cannot be provided.
  Future<SafetyContentBundle> load();
}
