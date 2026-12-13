import 'package:drishti/core/astro/ephemeris.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

/// Prepares time zones and the astronomy engine for host-side unit tests.
Future<void> setUpEphemeris() async {
  tzdata.initializeTimeZones();
  await Ephemeris.init();
}
