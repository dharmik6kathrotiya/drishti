import 'features/alerts.dart';
import 'features/baby_names.dart';
import 'features/calendar.dart';
import 'features/learn.dart';
import 'features/porutham.dart';
import 'features/reports.dart';
import 'features/sky.dart';
import 'features/varshphal.dart';
import 'tool_guides.dart';

/// Guides contributed by one feature, in its own file under `features/`, so
/// features can be added without editing the big per-language guide files.
/// [texts] maps a language code (all 8 app languages) to the guides by id.
class FeatureGuides {
  const FeatureGuides({required this.ids, required this.texts, required this.references});

  final List<String> ids;
  final Map<String, Map<String, ToolGuideText>> texts;
  final Map<String, List<String>> references;
}

const featureGuides = <FeatureGuides>[
  reportsGuides,
  alertsGuides,
  calendarGuides,
  poruthamGuides,
  varshphalGuides,
  skyGuides,
  babyNamesGuides,
  learnGuides,
];
