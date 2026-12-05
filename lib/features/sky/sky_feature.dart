import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/feature_registry.dart';
import 'sky_now_screen.dart';

/// Routes, More-screen entries and chart tabs contributed by this feature.
final List<GoRoute> routes = [GoRoute(path: '/sky', builder: (_, _) => const SkyNowScreen())];

final List<MoreEntry> moreEntries = [
  MoreEntry(
    icon: Icons.nightlight_outlined,
    title: (l) => l.skyNowTitle,
    subtitle: (l) => l.skyNowSubtitle,
    route: '/sky',
  ),
];

final List<ChartTabBuilder> chartTabs = [];
