import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Firebase Crashlytics and Analytics, kept to what the privacy policy says:
///
/// * Nothing personal is ever sent: no names, birth details, charts, readings,
///   journal text, photos or profile ids. There is no user id.
/// * Crash reports: on unless the user turns off "Help improve Drishti".
/// * Usage statistics (Analytics): only for adults, only once ads may be
///   requested (Google's consent form answered where the law requires it),
///   and only while "Help improve Drishti" is on. Teens: never.
/// * Both start switched off in the manifest and Info.plist, so nothing is
///   collected before this class decides.
/// * Debug builds send nothing unless built with
///   `--dart-define=TELEMETRY_DEBUG=true` (to check the setup in DebugView).
class Telemetry {
  Telemetry._();
  static final instance = Telemetry._();

  static const _debugOptIn = bool.fromEnvironment('TELEMETRY_DEBUG');
  static const _screenshotMode = bool.fromEnvironment('SCREENSHOT_MODE');

  bool _ready = false;
  bool _analyticsOn = false;
  String? _lastScreen;

  bool get _supported => !_screenshotMode && !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  bool get _buildAllows => !kDebugMode || _debugOptIn;

  /// Called in main() before runApp. A failure here never stops the app.
  Future<void> init() async {
    if (!_supported) return;
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      debugPrint('Firebase init failed: $e');
      return;
    }
    _ready = true;
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Crash reports only, as early as possible in main() (Analytics waits for
  /// the ad consent in [apply]).
  Future<void> setCrashReports(bool allowed) async {
    if (!_ready) return;
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(allowed && _buildAllows);
    } catch (e) {
      debugPrint('Crashlytics setting failed: $e');
    }
  }

  /// Applies the user's choice. [adConsent] is true once ads may be requested.
  Future<void> apply({required bool allowed, required bool teen, required bool adConsent}) async {
    if (!_ready) return;
    final crashes = allowed && _buildAllows;
    final analytics = crashes && !teen && adConsent;
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(crashes);
      // The SDK remembers this across launches, so it is set every time.
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(analytics);
      _analyticsOn = analytics;
    } catch (e) {
      debugPrint('Telemetry settings failed: $e');
    }
  }

  /// Logs a screen by its route template (for example `/chart/:id`), never
  /// with the actual id.
  void screen(String? template) {
    if (!_analyticsOn || template == null || template.isEmpty || template == _lastScreen) return;
    _lastScreen = template;
    FirebaseAnalytics.instance.logScreenView(screenName: template, screenClass: template).ignore();
  }
}
