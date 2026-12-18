import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone or messages app. Works offline: it only hands the
/// number to the phone, and Atode sends nothing anywhere.
abstract final class ContactLauncher {
  /// Replaced in tests.
  @visibleForTesting
  static Future<bool> Function(Uri uri) launch = _launch;

  static Future<bool> call(String number) =>
      launch(Uri(scheme: 'tel', path: number));

  static Future<bool> text(String number, {String? body}) => launch(
    // `sms:85258?body=SHOUT` works on Android and iOS.
    Uri.parse('sms:$number${body == null ? '' : '?body=$body'}'),
  );

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
