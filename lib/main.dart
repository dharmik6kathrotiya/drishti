import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'app/app.dart';
import 'app/providers.dart';
import 'core/astro/ephemeris.dart';
import 'core/services/telemetry_service.dart';
import 'core/storage/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bundled model outside pub packages: shown on the licences page.
  LicenseRegistry.addLicense(
    () => Stream.value(
      const LicenseEntryWithLineBreaks(
        ['MediaPipe Hand Landmarker model'],
        'Copyright Google LLC. Licensed under the Apache License, Version 2.0 '
        '(https://www.apache.org/licenses/LICENSE-2.0). Used on the phone to find the hand in palm photos.',
      ),
    ),
  );
  // Astronomy code ported from Astronomy Engine (MIT licence).
  LicenseRegistry.addLicense(
    () => Stream.value(
      const LicenseEntryWithLineBreaks(
        ['Astronomy Engine'],
        'Copyright (c) 2019-2025 Don Cross <cosinekitty@gmail.com>\n\n'
        'Permission is hereby granted, free of charge, to any person obtaining a copy of this software and '
        'associated documentation files (the "Software"), to deal in the Software without restriction, including '
        'without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell '
        'copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the '
        'following conditions:\n\n'
        'The above copyright notice and this permission notice shall be included in all copies or substantial '
        'portions of the Software.\n\n'
        'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT '
        'LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO '
        'EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER '
        'IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR '
        'THE USE OR OTHER DEALINGS IN THE SOFTWARE.',
      ),
    ),
  );
  LicenseRegistry.addLicense(
    () => Stream.value(
      const LicenseEntryWithLineBreaks(
        ['VSOP87 planetary theory'],
        'P. Bretagnon and G. Francou, "Planetary theories in rectangular and spherical variables: VSOP87 '
        'solutions", Astronomy & Astrophysics 202, 309-315 (1988). Series published by the Institut de '
        'mecanique celeste et de calcul des ephemerides (IMCCE), Paris.',
      ),
    ),
  );
  tzdata.initializeTimeZones();

  // Earlier versions copied ephemeris data files here; they are no longer used.
  getApplicationSupportDirectory()
      .then((dir) async {
        final old = Directory('${dir.path}/ephe_files');
        if (await old.exists()) await old.delete(recursive: true);
      })
      .catchError((_) {});
  final results = await Future.wait([
    Ephemeris.init(),
    LocalStore.open(),
    Telemetry.instance.init(),
  ]);

  final store = results[1] as LocalStore;
  final settings = store.loadSettings();
  await Telemetry.instance.setCrashReports(settings.diagnostics);

  var deviceTz = 'Asia/Kolkata';
  try {
    deviceTz = (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {}

  runApp(
    ProviderScope(
      overrides: [localStoreProvider.overrideWithValue(store), deviceTimezoneProvider.overrideWithValue(deviceTz)],
      child: const DrishtiApp(),
    ),
  );
}
