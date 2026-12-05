import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/feature_registry.dart';
import 'baby_names_screen.dart';

/// Routes, More-screen entries and chart tabs contributed by this feature.
final List<GoRoute> routes = [GoRoute(path: '/baby-names', builder: (_, _) => const BabyNamesScreen())];

final List<MoreEntry> moreEntries = [
  MoreEntry(
    icon: Icons.badge_outlined,
    title: (l) => l.babyNamesTitle,
    subtitle: (l) => l.babyNamesSubtitle,
    route: '/baby-names',
    adultOnly: true,
  ),
];

final List<ChartTabBuilder> chartTabs = [];
