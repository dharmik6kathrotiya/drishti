import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/feature_registry.dart';
import 'learn_screen.dart';

/// Routes, More-screen entries and chart tabs contributed by this feature.
final List<GoRoute> routes = [
  GoRoute(path: '/learn', builder: (_, _) => const LearnScreen()),
  GoRoute(
    path: '/learn/lesson/:id',
    builder: (_, s) => LessonScreen(id: s.pathParameters['id']!),
  ),
];

final List<MoreEntry> moreEntries = [
  MoreEntry(icon: Icons.school_outlined, title: (l) => l.learnTitle, subtitle: (l) => l.learnSubtitle, route: '/learn'),
];

final List<ChartTabBuilder> chartTabs = [];
