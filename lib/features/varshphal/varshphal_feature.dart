import 'package:go_router/go_router.dart';

import '../../app/feature_registry.dart';
import '../../core/astro/settings.dart';
import 'varshphal_tab.dart';

/// Routes, More-screen entries and chart tabs contributed by this feature.
final List<GoRoute> routes = [];

final List<MoreEntry> moreEntries = [];

final List<ChartTabBuilder> chartTabs = [
  // Vedic only; the Muntha and the year's houses need the birth ascendant.
  (context, l, profile, chart) => chart.settings.system == AstroSystem.vedic && profile.canCastFullChart
      ? (l.varshTab, VarshphalTab(chart: chart, profile: profile))
      : null,
];
