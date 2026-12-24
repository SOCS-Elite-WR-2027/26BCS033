import 'package:url_launcher/url_launcher.dart';

enum DialerOutcome { launched, noHandler, failed }

/// Hands a phone number to the platform dialer. Never performs network I/O.
abstract interface class DialerService {
  Future<DialerOutcome> dial(String number);
}

typedef UrlLaunchFunction = Future<bool> Function(Uri uri);

class UrlLauncherDialer implements DialerService {
  UrlLauncherDialer([this._launch]);

  final UrlLaunchFunction? _launch;

  @override
  Future<DialerOutcome> dial(String number) async {
    final digits = number.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) return DialerOutcome.failed;
    final uri = Uri(scheme: 'tel', path: digits);
    try {
      final launch = _launch ?? (Uri u) => launchUrl(u);
      final opened = await launch(uri);
      return opened ? DialerOutcome.launched : DialerOutcome.noHandler;
    } catch (_) {
      return DialerOutcome.failed;
    }
  }
}
