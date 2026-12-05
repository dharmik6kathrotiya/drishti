import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ads_service.dart';

/// Store helpers: the native rating sheet at a good moment, and Google Play's
/// in-app update (Android only).
class StoreService {
  StoreService._();
  static final instance = StoreService._();

  static const _screenshotMode = bool.fromEnvironment('SCREENSHOT_MODE');

  /// Ask for a rating only after the user finished a chart or reading this many
  /// times, on at least [reviewMinDays] different days, and never more often
  /// than [reviewGap]. The stores also limit how often the sheet really shows.
  static const reviewMinMoments = 5;
  static const reviewMinDays = 3;
  static const reviewGap = Duration(days: 120);

  /// A declined update is offered again after this long.
  static const updateGap = Duration(days: 2);

  /// Lets the update snackbar appear on any screen.
  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  bool _reviewAsked = false;
  bool _updateChecked = false;

  bool get _supported => !_screenshotMode && !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// Called when the user finishes something worthwhile (leaves a chart or a
  /// reading) and no ad was shown at that moment.
  Future<void> goodMoment() async {
    if (!_supported || _reviewAsked) return;
    try {
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final days = {...?p.getStringList('review.days'), _day(now)}.toList();
      final moments = (p.getInt('review.moments') ?? 0) + 1;
      await p.setStringList('review.days', days.length > 10 ? days.sublist(days.length - 10) : days);
      await p.setInt('review.moments', moments);
      final last = p.getInt('review.lastAsked');
      if (days.length < reviewMinDays || moments < reviewMinMoments) return;
      if (last != null && now.difference(DateTime.fromMillisecondsSinceEpoch(last)) < reviewGap) return;
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      _reviewAsked = true;
      await p.setInt('review.lastAsked', now.millisecondsSinceEpoch);
      // Let the screen close first; no app-open ad when the sheet closes.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      AdsService.instance.skipNextAppOpen();
      await review.requestReview();
    } catch (e) {
      debugPrint('In-app review failed: $e');
    }
  }

  /// Once per app start: if Google Play has a newer version, offers it with
  /// Play's own dialog and downloads it in the background, then shows a
  /// "Restart" snackbar. Works only for apps installed from Google Play.
  Future<void> checkForUpdate({required String readyText, required String restartText}) async {
    if (!_supported || !Platform.isAndroid || _updateChecked) return;
    _updateChecked = true;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.installStatus == InstallStatus.downloaded) {
        _offerRestart(readyText, restartText);
        return;
      }
      if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final last = p.getInt('update.lastOffered');
      if (last != null && now.difference(DateTime.fromMillisecondsSinceEpoch(last)) < updateGap) return;
      await p.setInt('update.lastOffered', now.millisecondsSinceEpoch);
      AdsService.instance.skipNextAppOpen();
      // A release marked high priority (4 or 5) in the Play Console is
      // installed right away; others download while the app is in use.
      if (info.updatePriority >= 4 && info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }
      if (!info.flexibleUpdateAllowed) return;
      if (await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success) {
        _offerRestart(readyText, restartText);
      }
    } catch (e) {
      // Not installed from Play (debug builds, sideloads) or Play unavailable.
      debugPrint('In-app update check failed: $e');
    }
  }

  void _offerRestart(String readyText, String restartText) {
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(readyText),
        duration: const Duration(seconds: 12),
        action: SnackBarAction(label: restartText, onPressed: () => InAppUpdate.completeFlexibleUpdate().ignore()),
      ),
    );
  }
}
