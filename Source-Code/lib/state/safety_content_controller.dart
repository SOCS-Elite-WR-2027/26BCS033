import 'package:flutter/foundation.dart';

import '../core/models/safety_content.dart';
import '../core/services/safety_content_repository.dart';

sealed class SafetyContentState {
  const SafetyContentState();
}

final class SafetyContentLoading extends SafetyContentState {
  const SafetyContentLoading();
}

final class SafetyContentReady extends SafetyContentState {
  const SafetyContentReady(this.bundle);

  final SafetyContentBundle bundle;
}

final class SafetyContentUnavailable extends SafetyContentState {
  const SafetyContentUnavailable(this.reason);

  final String reason;
}

/// Holds the versioned safety bundle. This is the only controller the Home and
/// First Aid screens depend on besides the dialer service, so photo
/// identification, species, directory, location and network states can never
/// block emergency help.
class SafetyContentController extends ChangeNotifier {
  SafetyContentController({required this.repository});

  final SafetyContentRepository repository;

  SafetyContentState _state = const SafetyContentLoading();
  SafetyContentState get state => _state;

  SafetyContentBundle? get bundle => switch (_state) {
        SafetyContentReady(:final bundle) => bundle,
        _ => null,
      };

  Future<void> load() async {
    _state = const SafetyContentLoading();
    notifyListeners();
    try {
      final bundle = await repository.load();
      _state = SafetyContentReady(bundle);
    } on ContentUnavailableException catch (e) {
      _state = SafetyContentUnavailable(e.message);
    } catch (_) {
      _state = const SafetyContentUnavailable('safety content could not be loaded');
    }
    notifyListeners();
  }
}
