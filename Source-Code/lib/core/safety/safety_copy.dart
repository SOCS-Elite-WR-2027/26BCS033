/// Single source of safety-critical UI copy. Versioned with the safety content
/// bundle so a recorded prediction or sighting can name the wording shown.
class SafetyCopy {
  const SafetyCopy._();

  static const String version = '2026.12-draft';

  /// Default emergency number bundled with the starter content. Must stay in
  /// sync with assets/data/safety_content.json (verified by a test).
  static const String defaultEmergencyNumber = '112';

  static const String snakeWarning =
      'Never approach, touch or try to catch a snake. Photo identification is a '
      'guess, not a safety guarantee — keep a safe distance and call a professional.';

  static const String emergencyIntro =
      'Call emergency services or get to hospital now. Do not wait for identification.';

  static const String demoClassifierBadge = 'Demo classifier — not a trained model';

  static const String firstAidUnavailable =
      'First-aid guidance could not be loaded. Call emergency services now and '
      'keep away from the snake.';

  static const String contentUnavailable =
      'Safety content could not be loaded. Call emergency services now for '
      'snakebite help and keep away from the snake.';

  static const String photoIdUnavailable =
      'Photo identification is not available in this build. It will only ever '
      'be an advisory demo guess. First aid and emergency calling work without it.';

  static const String directoryUnavailable =
      'No verified rescuer contacts are loaded yet. Keep away from the snake '
      'and call emergency services.';

  static const String speciesUnavailable =
      'The species reference library is not loaded yet. Treat every snake as '
      'venomous and keep a safe distance.';

  static const String neverApproachShort = 'Never approach, touch or handle any snake.';

  /// Phrases that must never appear in user-facing copy. Used by tests.
  static const List<String> forbiddenPhrases = <String>[
    'safe to approach',
    'safe to touch',
    'safe to handle',
    'harmless',
    'ok to touch',
    'okay to touch',
    'good to touch',
    'you can move it',
    'pick it up safely',
    'no risk',
    'non-venomous so',
  ];
}
