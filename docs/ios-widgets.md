# iOS home-screen widgets (Mac step, not done yet)

The Android widgets ("Today" and "Timings") are finished. iOS widgets need a
WidgetKit **widget extension** target, which only Xcode on a Mac can create
and build. Nothing below can be done or tested on Windows.

## What the Flutter side already provides

`lib/core/services/widget_service.dart` writes two JSON strings with
`home_widget` (`HomeWidget.saveWidgetData`):

- `days`: one entry per local date (`yyyy-MM-dd`) with `title`, `line1`,
  `line2`, `line3` for the "Today" widget.
- `timings`: `slots` (every choghadiya span: `s`/`e` start and end in epoch
  milliseconds, `n` localised name, `g` good or not, `u` "until" label, `x`
  "next" label), `rahu` (Rahu Kaal spans), the labels `title`, `good`,
  `avoid`, `rahuStarts`, `rahuEnds`, and the theme `colors` (ARGB ints).

All text is already in the app's language, and all times are absolute, so the
widget needs no astronomy or timezone code.

## Steps on the Mac

1. Open `ios/Runner.xcworkspace`. File > New > Target > **Widget Extension**,
   name it `DrishtiWidgets` (Swift, SwiftUI, no Live Activity, no
   configuration intent). Deployment target iOS 17 if possible (for
   `containerBackground`), otherwise 14.
2. Add an **App Group** (for example `group.com.kaal.drishti`) under Signing &
   Capabilities to *both* the Runner and the extension targets, and register it
   in the Apple developer account.
3. In Dart, call `HomeWidget.setAppGroupId('group.com.kaal.drishti')` once at
   start-up (before the first `saveWidgetData`), and pass
   `iOSName: 'TodayWidget'` / `'TimingsWidget'` to `HomeWidget.updateWidget`
   (it calls `WidgetCenter.reloadTimelines(ofKind:)`).
4. In the extension, read `UserDefaults(suiteName: "group.com.kaal.drishti")`
   for the `days` and `timings` strings and decode them with `Codable`.
5. **Timings widget:** iOS widgets cannot run code every second, but they do
   not need to: build a `TimelineProvider` whose entries are the slot
   boundaries (one entry at each `s` and each Rahu Kaal start and end, for the
   next day or two) with `.atEnd` reload policy. Show countdowns with
   `Text(target, style: .timer)`, which the system animates without waking the
   app (the iOS equivalent of Android's Chronometer).
6. **Today widget:** one timeline entry per local midnight, picking the
   `days` entry by date.
7. Tapping: add `.widgetURL(URL(string: "drishti://widget/panchang"))` and
   register the `drishti` URL scheme in `Runner/Info.plist`; Flutter's deep
   linking (on by default) passes the path to go_router, which opens the
   Panchang tab, as on Android.
8. Colours: map `colors` to SwiftUI `Color` and use them in the views; follow
   the system's light/dark mode only if no colours were pushed yet.
9. Sizes: support `.systemSmall` (current choghadiya and countdown) and
   `.systemMedium` (adds the place and Rahu Kaal), plus the lock-screen
   `.accessoryRectangular` if wanted.
10. Add the extension's strings (widget name and description in the gallery)
    to a `Localizable.xcstrings` with the 8 app languages, archive, and test on
    a device; check that the App Group data appears after the app's first
    background refresh.
