import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navKundli.
  ///
  /// In en, this message translates to:
  /// **'Kundli'**
  String get navKundli;

  /// No description provided for @navPanchang.
  ///
  /// In en, this message translates to:
  /// **'Panchang'**
  String get navPanchang;

  /// No description provided for @navMatch.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get navMatch;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @whatsThis.
  ///
  /// In en, this message translates to:
  /// **'What\'s this?'**
  String get whatsThis;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @until.
  ///
  /// In en, this message translates to:
  /// **'until'**
  String get until;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @notPresent.
  ///
  /// In en, this message translates to:
  /// **'Not present'**
  String get notPresent;

  /// No description provided for @notRunning.
  ///
  /// In en, this message translates to:
  /// **'Not running'**
  String get notRunning;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Drishti'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Accurate, honest astrology. Free for everyone, and your data stays on your phone.'**
  String get onboardingWelcomeBody;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @ageTitle.
  ///
  /// In en, this message translates to:
  /// **'How old are you?'**
  String get ageTitle;

  /// No description provided for @ageBody.
  ///
  /// In en, this message translates to:
  /// **'This keeps the app suitable for you.'**
  String get ageBody;

  /// No description provided for @age18plus.
  ///
  /// In en, this message translates to:
  /// **'18 or older'**
  String get age18plus;

  /// No description provided for @age13to17.
  ///
  /// In en, this message translates to:
  /// **'13 to 17'**
  String get age13to17;

  /// No description provided for @ageUnder13.
  ///
  /// In en, this message translates to:
  /// **'Under 13'**
  String get ageUnder13;

  /// No description provided for @teenModeInfo.
  ///
  /// In en, this message translates to:
  /// **'Teen mode hides marriage matching and adult topics, and shows only non-personalised ads.'**
  String get teenModeInfo;

  /// No description provided for @under13Message.
  ///
  /// In en, this message translates to:
  /// **'Drishti is made for people aged 13 and above. Please ask a parent or guardian to use it with you.'**
  String get under13Message;

  /// No description provided for @systemTitle.
  ///
  /// In en, this message translates to:
  /// **'Which astrology do you follow?'**
  String get systemTitle;

  /// No description provided for @systemBody.
  ///
  /// In en, this message translates to:
  /// **'You can switch at any time.'**
  String get systemBody;

  /// No description provided for @systemVedic.
  ///
  /// In en, this message translates to:
  /// **'Vedic (Jyotish)'**
  String get systemVedic;

  /// No description provided for @systemVedicInfo.
  ///
  /// In en, this message translates to:
  /// **'Indian sidereal astrology: Kundli, Rashi, Nakshatra, Dasha, Panchang and Guna Milan.'**
  String get systemVedicInfo;

  /// No description provided for @systemWestern.
  ///
  /// In en, this message translates to:
  /// **'Western'**
  String get systemWestern;

  /// No description provided for @systemWesternInfo.
  ///
  /// In en, this message translates to:
  /// **'Tropical zodiac astrology: Sun sign, birth chart wheel, aspects and transits.'**
  String get systemWesternInfo;

  /// No description provided for @changeLaterHint.
  ///
  /// In en, this message translates to:
  /// **'Every setting can be changed later in Settings.'**
  String get changeLaterHint;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a look'**
  String get themeTitle;

  /// No description provided for @themeBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the theme you like. You can change it any time.'**
  String get themeBody;

  /// No description provided for @profileIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get profileIntroTitle;

  /// No description provided for @profileIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Add only what you know. Each detail unlocks more.'**
  String get profileIntroBody;

  /// No description provided for @profileIntroName.
  ///
  /// In en, this message translates to:
  /// **'Name: numerology'**
  String get profileIntroName;

  /// No description provided for @profileIntroDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth: Moon sign, daily horoscope, dashas'**
  String get profileIntroDate;

  /// No description provided for @profileIntroTime.
  ///
  /// In en, this message translates to:
  /// **'Time of birth: Ascendant, houses and the full Kundli'**
  String get profileIntroTime;

  /// No description provided for @profileIntroPlace.
  ///
  /// In en, this message translates to:
  /// **'Place of birth: exact timezone and accurate houses'**
  String get profileIntroPlace;

  /// No description provided for @privacyPromiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data stays with you'**
  String get privacyPromiseTitle;

  /// No description provided for @privacyPromise.
  ///
  /// In en, this message translates to:
  /// **'Names, birth details, charts and readings are stored only on this phone. They are never uploaded unless you choose to share them.'**
  String get privacyPromise;

  /// No description provided for @createMyProfile.
  ///
  /// In en, this message translates to:
  /// **'Create my profile'**
  String get createMyProfile;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @profilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profilesTitle;

  /// No description provided for @addProfile.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get addProfile;

  /// No description provided for @scanProfile.
  ///
  /// In en, this message translates to:
  /// **'Scan a profile'**
  String get scanProfile;

  /// No description provided for @scanProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a friend\'s profile from their QR code'**
  String get scanProfileSubtitle;

  /// No description provided for @noProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'No profiles yet'**
  String get noProfilesTitle;

  /// No description provided for @noProfilesBody.
  ///
  /// In en, this message translates to:
  /// **'Create profiles for yourself, family and friends. Add only the details you have.'**
  String get noProfilesBody;

  /// No description provided for @onlyName.
  ///
  /// In en, this message translates to:
  /// **'Name only'**
  String get onlyName;

  /// No description provided for @showOnToday.
  ///
  /// In en, this message translates to:
  /// **'Show on Today'**
  String get showOnToday;

  /// No description provided for @newProfile.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get newProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @deleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete profile?'**
  String get deleteProfileTitle;

  /// No description provided for @deleteProfileBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from this phone.'**
  String deleteProfileBody(String name);

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found'**
  String get profileNotFound;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get nameRequired;

  /// No description provided for @thisIsMe.
  ///
  /// In en, this message translates to:
  /// **'This is me'**
  String get thisIsMe;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @otherGender.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherGender;

  /// No description provided for @optionalDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'All details below are optional. Add what you have.'**
  String get optionalDetailsHint;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @birthTime.
  ///
  /// In en, this message translates to:
  /// **'Time of birth'**
  String get birthTime;

  /// No description provided for @birthPlace.
  ///
  /// In en, this message translates to:
  /// **'Place of birth'**
  String get birthPlace;

  /// No description provided for @timeExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get timeExact;

  /// No description provided for @timeApprox.
  ///
  /// In en, this message translates to:
  /// **'Approximate'**
  String get timeApprox;

  /// No description provided for @timezoneAtBirth.
  ///
  /// In en, this message translates to:
  /// **'Timezone at birth'**
  String get timezoneAtBirth;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @utcOffsetOverride.
  ///
  /// In en, this message translates to:
  /// **'Time zone correction'**
  String get utcOffsetOverride;

  /// No description provided for @utcOffsetOverrideInfo.
  ///
  /// In en, this message translates to:
  /// **'Only needed for old records that used a local time (for example Bombay or Calcutta time before 1955). Leave it on Automatic otherwise.'**
  String get utcOffsetOverrideInfo;

  /// No description provided for @whatYouGet.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll get'**
  String get whatYouGet;

  /// No description provided for @unlockNameNumerology.
  ///
  /// In en, this message translates to:
  /// **'Name numerology'**
  String get unlockNameNumerology;

  /// No description provided for @unlockDate.
  ///
  /// In en, this message translates to:
  /// **'Moon sign, nakshatra, dashas and daily horoscope'**
  String get unlockDate;

  /// No description provided for @unlockPlace.
  ///
  /// In en, this message translates to:
  /// **'Correct timezone for your birth date'**
  String get unlockPlace;

  /// No description provided for @unlockFullChart.
  ///
  /// In en, this message translates to:
  /// **'Full Kundli: Lagna, houses, divisional charts and KP'**
  String get unlockFullChart;

  /// No description provided for @unknownTimeNote.
  ///
  /// In en, this message translates to:
  /// **'Without a birth time we use a Moon-based chart at noon. The Ascendant and houses are not shown, and the Moon\'s position may be off by a few degrees.'**
  String get unknownTimeNote;

  /// No description provided for @noPlaceNote.
  ///
  /// In en, this message translates to:
  /// **'Without a birthplace we cannot calculate the Ascendant and houses.'**
  String get noPlaceNote;

  /// No description provided for @searchPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Search city, town or village'**
  String get searchPlaceHint;

  /// No description provided for @searchPlaceHelp.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters. Add a comma to narrow it down, e.g. \"Aurangabad, Maharashtra\". Works offline.'**
  String get searchPlaceHelp;

  /// No description provided for @noPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No places found. Try another spelling, or enter coordinates.'**
  String get noPlacesFound;

  /// No description provided for @enterCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Enter coordinates'**
  String get enterCoordinates;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @tabChart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get tabChart;

  /// No description provided for @tabPlanets.
  ///
  /// In en, this message translates to:
  /// **'Planets'**
  String get tabPlanets;

  /// No description provided for @tabDasha.
  ///
  /// In en, this message translates to:
  /// **'Dasha'**
  String get tabDasha;

  /// No description provided for @tabYogas.
  ///
  /// In en, this message translates to:
  /// **'Yogas'**
  String get tabYogas;

  /// No description provided for @tabDoshas.
  ///
  /// In en, this message translates to:
  /// **'Doshas'**
  String get tabDoshas;

  /// No description provided for @tabKp.
  ///
  /// In en, this message translates to:
  /// **'KP'**
  String get tabKp;

  /// No description provided for @needBirthDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a birth date'**
  String get needBirthDateTitle;

  /// No description provided for @needBirthDateBody.
  ///
  /// In en, this message translates to:
  /// **'A birth date is needed to calculate a chart. Add a time and place for the full Kundli.'**
  String get needBirthDateBody;

  /// No description provided for @addBirthDetails.
  ///
  /// In en, this message translates to:
  /// **'Add birth details'**
  String get addBirthDetails;

  /// No description provided for @partialChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Partial chart'**
  String get partialChartTitle;

  /// No description provided for @chartStyle.
  ///
  /// In en, this message translates to:
  /// **'Chart style'**
  String get chartStyle;

  /// No description provided for @keyFacts.
  ///
  /// In en, this message translates to:
  /// **'Key facts'**
  String get keyFacts;

  /// No description provided for @lagna.
  ///
  /// In en, this message translates to:
  /// **'Lagna (Ascendant)'**
  String get lagna;

  /// No description provided for @ascendant.
  ///
  /// In en, this message translates to:
  /// **'Ascendant'**
  String get ascendant;

  /// No description provided for @rashi.
  ///
  /// In en, this message translates to:
  /// **'Rashi (Moon sign)'**
  String get rashi;

  /// No description provided for @sunSign.
  ///
  /// In en, this message translates to:
  /// **'Sun sign'**
  String get sunSign;

  /// No description provided for @moonSign.
  ///
  /// In en, this message translates to:
  /// **'Moon sign'**
  String get moonSign;

  /// No description provided for @sunSignSidereal.
  ///
  /// In en, this message translates to:
  /// **'Sun sign (sidereal)'**
  String get sunSignSidereal;

  /// No description provided for @nakshatra.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra'**
  String get nakshatra;

  /// No description provided for @nakshatraLord.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra lord'**
  String get nakshatraLord;

  /// No description provided for @pada.
  ///
  /// In en, this message translates to:
  /// **'Pada'**
  String get pada;

  /// No description provided for @ayanamsaLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayanamsa'**
  String get ayanamsaLabel;

  /// No description provided for @ayanamsaInfo.
  ///
  /// In en, this message translates to:
  /// **'The ayanamsa is the offset between the tropical and sidereal zodiac. Different traditions use slightly different values.'**
  String get ayanamsaInfo;

  /// No description provided for @houseSystem.
  ///
  /// In en, this message translates to:
  /// **'House system'**
  String get houseSystem;

  /// No description provided for @nodeType.
  ///
  /// In en, this message translates to:
  /// **'Rahu/Ketu calculation'**
  String get nodeType;

  /// No description provided for @birthDetails.
  ///
  /// In en, this message translates to:
  /// **'Birth details'**
  String get birthDetails;

  /// No description provided for @house.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get house;

  /// No description provided for @planet.
  ///
  /// In en, this message translates to:
  /// **'Planet'**
  String get planet;

  /// No description provided for @exalted.
  ///
  /// In en, this message translates to:
  /// **'Exalted'**
  String get exalted;

  /// No description provided for @debilitated.
  ///
  /// In en, this message translates to:
  /// **'Debilitated'**
  String get debilitated;

  /// No description provided for @ownSign.
  ///
  /// In en, this message translates to:
  /// **'Own sign'**
  String get ownSign;

  /// No description provided for @retrograde.
  ///
  /// In en, this message translates to:
  /// **'retrograde'**
  String get retrograde;

  /// No description provided for @planetsFootnote.
  ///
  /// In en, this message translates to:
  /// **'Positions from Drishti\'s built-in astronomy engine (VSOP87 planetary theory, within a few arcseconds of NASA JPL ephemerides). Speed is in degrees per day; negative speed means retrograde.'**
  String get planetsFootnote;

  /// No description provided for @runningNow.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get runningNow;

  /// No description provided for @mahadasha.
  ///
  /// In en, this message translates to:
  /// **'Mahadasha'**
  String get mahadasha;

  /// No description provided for @antardasha.
  ///
  /// In en, this message translates to:
  /// **'Antardasha'**
  String get antardasha;

  /// No description provided for @pratyantardasha.
  ///
  /// In en, this message translates to:
  /// **'Pratyantardasha'**
  String get pratyantardasha;

  /// No description provided for @dashaApproxNote.
  ///
  /// In en, this message translates to:
  /// **'Birth time unknown: dasha dates may be off by several months, because the Moon moves about 13° a day.'**
  String get dashaApproxNote;

  /// No description provided for @doshaIntro.
  ///
  /// In en, this message translates to:
  /// **'Doshas are traditional indicators, not verdicts. Different schools judge them differently, and most texts also list many cancelling factors.'**
  String get doshaIntro;

  /// No description provided for @mitigatingFactors.
  ///
  /// In en, this message translates to:
  /// **'Softening factors found'**
  String get mitigatingFactors;

  /// No description provided for @sadeSati.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati'**
  String get sadeSati;

  /// No description provided for @sadeSatiRunning.
  ///
  /// In en, this message translates to:
  /// **'Running now: phase {phase} of 3, with Saturn in {sign}.'**
  String sadeSatiRunning(int phase, String sign);

  /// No description provided for @sadeSatiNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Not running. Saturn is in {sign}, the {house}th sign from your Moon.'**
  String sadeSatiNotRunning(String sign, int house);

  /// No description provided for @sadeSatiPhase.
  ///
  /// In en, this message translates to:
  /// **'Phase {phase} of 3'**
  String sadeSatiPhase(int phase);

  /// No description provided for @dhaiyaNote.
  ///
  /// In en, this message translates to:
  /// **'Saturn is transiting the {house}th from your Moon (Dhaiya, or small panoti), which tradition associates with extra responsibility.'**
  String dhaiyaNote(int house);

  /// No description provided for @sadeSatiPeriods.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati periods'**
  String get sadeSatiPeriods;

  /// No description provided for @sadeSatiSource.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati is Saturn\'s transit through the 12th, 1st and 2nd signs from the natal Moon (about 7½ years). Tradition associates it with effort and maturity, not only difficulty.'**
  String get sadeSatiSource;

  /// No description provided for @yogasIntro.
  ///
  /// In en, this message translates to:
  /// **'Yogas are planetary combinations described in classical texts. Their effects depend on the strength of the planets involved and on the whole chart.'**
  String get yogasIntro;

  /// No description provided for @noYogasFound.
  ///
  /// In en, this message translates to:
  /// **'None of the yogas we check were found in this chart.'**
  String get noYogasFound;

  /// No description provided for @kpIntro.
  ///
  /// In en, this message translates to:
  /// **'Krishnamurti Paddhati (KP) uses the KP ayanamsa and Placidus cusps, and focuses on sub lords.'**
  String get kpIntro;

  /// No description provided for @kpNeedsTime.
  ///
  /// In en, this message translates to:
  /// **'KP needs an exact birth time and place.'**
  String get kpNeedsTime;

  /// No description provided for @kpCusps.
  ///
  /// In en, this message translates to:
  /// **'Cusps'**
  String get kpCusps;

  /// No description provided for @kpPlanets.
  ///
  /// In en, this message translates to:
  /// **'Planets'**
  String get kpPlanets;

  /// No description provided for @kpSignStarSubSub.
  ///
  /// In en, this message translates to:
  /// **'Sign · Star · Sub · Sub-sub'**
  String get kpSignStarSubSub;

  /// No description provided for @kpSignificators.
  ///
  /// In en, this message translates to:
  /// **'House significators'**
  String get kpSignificators;

  /// No description provided for @kpRulingPlanets.
  ///
  /// In en, this message translates to:
  /// **'Ruling planets now'**
  String get kpRulingPlanets;

  /// No description provided for @kpRulingNote.
  ///
  /// In en, this message translates to:
  /// **'For this moment at {place}. Used in KP horary and to confirm birth time.'**
  String kpRulingNote(String place);

  /// No description provided for @tithi.
  ///
  /// In en, this message translates to:
  /// **'Tithi'**
  String get tithi;

  /// No description provided for @yoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get yoga;

  /// No description provided for @karana.
  ///
  /// In en, this message translates to:
  /// **'Karana'**
  String get karana;

  /// No description provided for @lunarMonth.
  ///
  /// In en, this message translates to:
  /// **'Lunar month'**
  String get lunarMonth;

  /// No description provided for @amanta.
  ///
  /// In en, this message translates to:
  /// **'Amanta'**
  String get amanta;

  /// No description provided for @purnimanta.
  ///
  /// In en, this message translates to:
  /// **'Purnimanta'**
  String get purnimanta;

  /// No description provided for @samvat.
  ///
  /// In en, this message translates to:
  /// **'Samvat'**
  String get samvat;

  /// No description provided for @sunMoon.
  ///
  /// In en, this message translates to:
  /// **'Sun and Moon'**
  String get sunMoon;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get sunset;

  /// No description provided for @moonrise.
  ///
  /// In en, this message translates to:
  /// **'Moonrise'**
  String get moonrise;

  /// No description provided for @moonset.
  ///
  /// In en, this message translates to:
  /// **'Moonset'**
  String get moonset;

  /// No description provided for @sunriseSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunrise / Sunset'**
  String get sunriseSunset;

  /// No description provided for @timings.
  ///
  /// In en, this message translates to:
  /// **'Auspicious and inauspicious times'**
  String get timings;

  /// No description provided for @abhijit.
  ///
  /// In en, this message translates to:
  /// **'Abhijit Muhurta'**
  String get abhijit;

  /// No description provided for @rahuKaal.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal'**
  String get rahuKaal;

  /// No description provided for @yamaganda.
  ///
  /// In en, this message translates to:
  /// **'Yamaganda'**
  String get yamaganda;

  /// No description provided for @gulika.
  ///
  /// In en, this message translates to:
  /// **'Gulika Kaal'**
  String get gulika;

  /// No description provided for @dayChoghadiya.
  ///
  /// In en, this message translates to:
  /// **'Day Choghadiya'**
  String get dayChoghadiya;

  /// No description provided for @nightChoghadiya.
  ///
  /// In en, this message translates to:
  /// **'Night Choghadiya'**
  String get nightChoghadiya;

  /// No description provided for @hora.
  ///
  /// In en, this message translates to:
  /// **'Hora'**
  String get hora;

  /// No description provided for @changePlace.
  ///
  /// In en, this message translates to:
  /// **'Change place'**
  String get changePlace;

  /// No description provided for @todaysPanchang.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Panchang'**
  String get todaysPanchang;

  /// No description provided for @panchangNote.
  ///
  /// In en, this message translates to:
  /// **'Calculated on your phone for the chosen place using Drishti\'s built-in astronomy engine and the Lahiri ayanamsa (or your chosen one). Sunrise is taken when the Sun\'s upper edge appears, with standard refraction.'**
  String get panchangNote;

  /// No description provided for @matchTitle.
  ///
  /// In en, this message translates to:
  /// **'Kundli Matching'**
  String get matchTitle;

  /// No description provided for @matchIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose two profiles. Matching uses the Moon positions of both people.'**
  String get matchIntro;

  /// No description provided for @groom.
  ///
  /// In en, this message translates to:
  /// **'Groom'**
  String get groom;

  /// No description provided for @bride.
  ///
  /// In en, this message translates to:
  /// **'Bride'**
  String get bride;

  /// No description provided for @matchNeedProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Add two profiles'**
  String get matchNeedProfilesTitle;

  /// No description provided for @matchNeedProfilesBody.
  ///
  /// In en, this message translates to:
  /// **'Matching needs at least two profiles with birth dates.'**
  String get matchNeedProfilesBody;

  /// No description provided for @matchTeenTitle.
  ///
  /// In en, this message translates to:
  /// **'Available at 18+'**
  String get matchTeenTitle;

  /// No description provided for @matchTeenBody.
  ///
  /// In en, this message translates to:
  /// **'Marriage matching is shown only to adults. You can still explore your own chart.'**
  String get matchTeenBody;

  /// No description provided for @kootaDetails.
  ///
  /// In en, this message translates to:
  /// **'Ashtakoot (8 kootas)'**
  String get kootaDetails;

  /// No description provided for @traditionalExceptions.
  ///
  /// In en, this message translates to:
  /// **'Traditional exceptions'**
  String get traditionalExceptions;

  /// No description provided for @manglikComparison.
  ///
  /// In en, this message translates to:
  /// **'Mangal dosha'**
  String get manglikComparison;

  /// No description provided for @manglikBalanced.
  ///
  /// In en, this message translates to:
  /// **'Both charts have the same Mangal dosha status, which is traditionally considered balanced.'**
  String get manglikBalanced;

  /// No description provided for @manglikUnbalanced.
  ///
  /// In en, this message translates to:
  /// **'Only one chart has Mangal dosha. Many astrologers check further cancelling factors before drawing conclusions.'**
  String get manglikUnbalanced;

  /// No description provided for @matchDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Guna Milan is one traditional tool, and point tables vary slightly between almanacs. It cannot predict the success of a relationship. Mutual respect, values and communication matter most.'**
  String get matchDisclaimer;

  /// No description provided for @matchApproxNote.
  ///
  /// In en, this message translates to:
  /// **'One or both birth times are unknown, so the result is approximate.'**
  String get matchApproxNote;

  /// No description provided for @synastry.
  ///
  /// In en, this message translates to:
  /// **'Synastry'**
  String get synastry;

  /// No description provided for @harmoniousAspects.
  ///
  /// In en, this message translates to:
  /// **'Harmonious aspects'**
  String get harmoniousAspects;

  /// No description provided for @challengingAspects.
  ///
  /// In en, this message translates to:
  /// **'Challenging aspects'**
  String get challengingAspects;

  /// No description provided for @conjunctions.
  ///
  /// In en, this message translates to:
  /// **'Conjunctions'**
  String get conjunctions;

  /// No description provided for @aspectList.
  ///
  /// In en, this message translates to:
  /// **'Aspects between the charts'**
  String get aspectList;

  /// No description provided for @numerology.
  ///
  /// In en, this message translates to:
  /// **'Numerology'**
  String get numerology;

  /// No description provided for @numerologySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Life path, destiny, Mulank and Bhagyank'**
  String get numerologySubtitle;

  /// No description provided for @numerologyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name or birth date.'**
  String get numerologyEmpty;

  /// No description provided for @numerologyNote.
  ///
  /// In en, this message translates to:
  /// **'Numerology is a traditional system of symbolic meanings for numbers. Read it as reflection, not prediction.'**
  String get numerologyNote;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, theme, calculation options and privacy'**
  String get settingsSubtitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @astrology.
  ///
  /// In en, this message translates to:
  /// **'Astrology'**
  String get astrology;

  /// No description provided for @astrologySystem.
  ///
  /// In en, this message translates to:
  /// **'Astrology system'**
  String get astrologySystem;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsInfo.
  ///
  /// In en, this message translates to:
  /// **'All notifications are off by default. Turn on only what you want.'**
  String get notificationsInfo;

  /// No description provided for @privacyData.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyData;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportData;

  /// No description provided for @exportDataInfo.
  ///
  /// In en, this message translates to:
  /// **'Share a backup of all profiles and settings as text'**
  String get exportDataInfo;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import from clipboard'**
  String get importData;

  /// No description provided for @importedProfiles.
  ///
  /// In en, this message translates to:
  /// **'{count} profiles imported'**
  String importedProfiles(int count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read a backup from the clipboard.'**
  String get importFailed;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAllData;

  /// No description provided for @deleteAllDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes all profiles and settings from this phone.'**
  String get deleteAllDataConfirm;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About Drishti'**
  String get about;

  /// No description provided for @aboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences and credits'**
  String get aboutSubtitle;

  /// No description provided for @aboutLegal.
  ///
  /// In en, this message translates to:
  /// **'Free and open source (AGPL-3.0). Astronomy engine {version}: VSOP87 planetary theory (Bretagnon & Francou) and code from Astronomy Engine © Don Cross (MIT licence). Places from GeoNames (CC BY 4.0).'**
  String aboutLegal(String version);

  /// No description provided for @shareProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get shareProfileTitle;

  /// No description provided for @shareProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Let a friend scan this code to add {name}\'s birth details. The code goes directly from phone to phone; no server is involved.'**
  String shareProfileBody(String name);

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as a text code'**
  String get shareAsText;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Birth details of {name} for the Drishti app:\n{code}'**
  String shareText(String name, String code);

  /// No description provided for @sharePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only the name and birth details are shared. Notes and life events are never included.'**
  String get sharePrivacyNote;

  /// No description provided for @pasteCode.
  ///
  /// In en, this message translates to:
  /// **'Paste code'**
  String get pasteCode;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'That is not a valid Drishti profile code.'**
  String get invalidCode;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @homeNoProfile.
  ///
  /// In en, this message translates to:
  /// **'Create your profile to see your personal horoscope, chart and dashas.'**
  String get homeNoProfile;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String hello(String name);

  /// No description provided for @switchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get switchProfile;

  /// No description provided for @yourChart.
  ///
  /// In en, this message translates to:
  /// **'Your chart'**
  String get yourChart;

  /// No description provided for @currentDasha.
  ///
  /// In en, this message translates to:
  /// **'Current dasha'**
  String get currentDasha;

  /// No description provided for @horoscopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your horoscope'**
  String get horoscopeTitle;

  /// No description provided for @pickSignForHoroscope.
  ///
  /// In en, this message translates to:
  /// **'Add a birth date for a personal reading, or pick a sign for a general one:'**
  String get pickSignForHoroscope;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @horoscopeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A horoscope cannot be made with the available details.'**
  String get horoscopeUnavailable;

  /// No description provided for @keyEvents.
  ///
  /// In en, this message translates to:
  /// **'Key sky events'**
  String get keyEvents;

  /// No description provided for @whyThisReading.
  ///
  /// In en, this message translates to:
  /// **'Why this reading?'**
  String get whyThisReading;

  /// No description provided for @horoscopeApproxNote.
  ///
  /// In en, this message translates to:
  /// **'Some birth details are approximate, so parts of this reading are approximate too.'**
  String get horoscopeApproxNote;

  /// No description provided for @changeSign.
  ///
  /// In en, this message translates to:
  /// **'Change sign'**
  String get changeSign;

  /// No description provided for @notifPanchangTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Panchang · {vara}'**
  String notifPanchangTitle(String vara);

  /// No description provided for @notifRahuKaalTitle.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal begins soon'**
  String get notifRahuKaalTitle;

  /// No description provided for @notifRahuKaalBody.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal today: {start} – {end}. Traditionally avoided for starting new work.'**
  String notifRahuKaalBody(String start, String end);

  /// No description provided for @notifHoroscopeTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}, your day'**
  String notifHoroscopeTitle(String name);

  /// No description provided for @notifTransitTitle.
  ///
  /// In en, this message translates to:
  /// **'Sky update'**
  String get notifTransitTitle;

  /// No description provided for @notifIngress.
  ///
  /// In en, this message translates to:
  /// **'{planet} enters {sign} today.'**
  String notifIngress(String planet, String sign);

  /// No description provided for @notifRetro.
  ///
  /// In en, this message translates to:
  /// **'{planet} turns retrograde in {sign}.'**
  String notifRetro(String planet, String sign);

  /// No description provided for @notifDirect.
  ///
  /// In en, this message translates to:
  /// **'{planet} turns direct in {sign}.'**
  String notifDirect(String planet, String sign);

  /// No description provided for @notifFestivalTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get notifFestivalTitle;

  /// No description provided for @notifFestivalBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is tomorrow.'**
  String notifFestivalBody(String name);

  /// No description provided for @widgetOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open Drishti to refresh'**
  String get widgetOpenApp;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for Drishti. You can allow them in your phone\'s settings.'**
  String get notificationsDenied;

  /// No description provided for @skyNewsTitle.
  ///
  /// In en, this message translates to:
  /// **'From the Drishti team'**
  String get skyNewsTitle;

  /// No description provided for @feedUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String feedUpdated(String date);

  /// No description provided for @remedyTitle.
  ///
  /// In en, this message translates to:
  /// **'Remedies'**
  String get remedyTitle;

  /// No description provided for @remedySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mantras, charity, fasting and other traditional practices'**
  String get remedySubtitle;

  /// No description provided for @remedyTabForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get remedyTabForYou;

  /// No description provided for @remedyTabPlanets.
  ///
  /// In en, this message translates to:
  /// **'Planets'**
  String get remedyTabPlanets;

  /// No description provided for @remedyTabDoshas.
  ///
  /// In en, this message translates to:
  /// **'Doshas'**
  String get remedyTabDoshas;

  /// No description provided for @remedyTabBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get remedyTabBooks;

  /// No description provided for @remedyDeity.
  ///
  /// In en, this message translates to:
  /// **'Deity'**
  String get remedyDeity;

  /// No description provided for @remedyDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get remedyDay;

  /// No description provided for @remedyColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get remedyColour;

  /// No description provided for @remedyDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get remedyDirection;

  /// No description provided for @remedyBeejMantra.
  ///
  /// In en, this message translates to:
  /// **'Beej mantra'**
  String get remedyBeejMantra;

  /// No description provided for @remedyStotra.
  ///
  /// In en, this message translates to:
  /// **'Navagraha Stotra verse'**
  String get remedyStotra;

  /// No description provided for @remedyJapa.
  ///
  /// In en, this message translates to:
  /// **'Japa count'**
  String get remedyJapa;

  /// No description provided for @remedyCharity.
  ///
  /// In en, this message translates to:
  /// **'Charity (daan)'**
  String get remedyCharity;

  /// No description provided for @remedyFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get remedyFasting;

  /// No description provided for @remedyGemstone.
  ///
  /// In en, this message translates to:
  /// **'Gemstone (traditional association)'**
  String get remedyGemstone;

  /// No description provided for @remedyUpratna.
  ///
  /// In en, this message translates to:
  /// **'Substitute stones (upratna)'**
  String get remedyUpratna;

  /// No description provided for @remedyRudraksha.
  ///
  /// In en, this message translates to:
  /// **'Rudraksha'**
  String get remedyRudraksha;

  /// No description provided for @remedyYantra.
  ///
  /// In en, this message translates to:
  /// **'Yantra'**
  String get remedyYantra;

  /// No description provided for @remedyLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Conduct and lifestyle'**
  String get remedyLifestyle;

  /// No description provided for @remedySignifies.
  ///
  /// In en, this message translates to:
  /// **'Signifies'**
  String get remedySignifies;

  /// No description provided for @remedyMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get remedyMeaning;

  /// No description provided for @remedyNeedProfile.
  ///
  /// In en, this message translates to:
  /// **'Add a profile with a birth date to see remedies traditionally linked with your chart.'**
  String get remedyNeedProfile;

  /// No description provided for @remedyReasonDasha.
  ///
  /// In en, this message translates to:
  /// **'You are running the {planet} mahadasha.'**
  String remedyReasonDasha(String planet);

  /// No description provided for @remedyReasonAntardasha.
  ///
  /// In en, this message translates to:
  /// **'You are running the {planet} antardasha.'**
  String remedyReasonAntardasha(String planet);

  /// No description provided for @remedyReasonDebilitated.
  ///
  /// In en, this message translates to:
  /// **'{planet} is debilitated in your chart.'**
  String remedyReasonDebilitated(String planet);

  /// No description provided for @remedyReasonSadeSati.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati is running (phase {phase} of 3).'**
  String remedyReasonSadeSati(int phase);

  /// No description provided for @remedyReasonManglik.
  ///
  /// In en, this message translates to:
  /// **'Mangal dosha is present by the traditional rule.'**
  String get remedyReasonManglik;

  /// No description provided for @remedyNoSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No specific traditional remedies stand out for your chart right now. General practices such as kindness, discipline and prayer are always considered beneficial.'**
  String get remedyNoSuggestions;

  /// No description provided for @remedyOpenDetails.
  ///
  /// In en, this message translates to:
  /// **'Open details'**
  String get remedyOpenDetails;

  /// No description provided for @remedySource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get remedySource;

  /// No description provided for @tarotTitle.
  ///
  /// In en, this message translates to:
  /// **'Tarot'**
  String get tarotTitle;

  /// No description provided for @tarotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Card of the day and reflective spreads'**
  String get tarotSubtitle;

  /// No description provided for @tarotDailyCard.
  ///
  /// In en, this message translates to:
  /// **'Card of the day'**
  String get tarotDailyCard;

  /// No description provided for @tarotTapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal'**
  String get tarotTapToReveal;

  /// No description provided for @tarotUpright.
  ///
  /// In en, this message translates to:
  /// **'Upright'**
  String get tarotUpright;

  /// No description provided for @tarotReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get tarotReversed;

  /// No description provided for @tarotSpreads.
  ///
  /// In en, this message translates to:
  /// **'Spreads'**
  String get tarotSpreads;

  /// No description provided for @tarotSpreadThree.
  ///
  /// In en, this message translates to:
  /// **'Past, present, future'**
  String get tarotSpreadThree;

  /// No description provided for @tarotSpreadThreeInfo.
  ///
  /// In en, this message translates to:
  /// **'Three cards for reflecting on how a situation has developed.'**
  String get tarotSpreadThreeInfo;

  /// No description provided for @tarotSpreadCeltic.
  ///
  /// In en, this message translates to:
  /// **'Celtic Cross'**
  String get tarotSpreadCeltic;

  /// No description provided for @tarotSpreadCelticInfo.
  ///
  /// In en, this message translates to:
  /// **'A ten-card spread for looking at a question in depth.'**
  String get tarotSpreadCelticInfo;

  /// No description provided for @tarotSpreadRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get tarotSpreadRelationship;

  /// No description provided for @tarotSpreadRelationshipInfo.
  ///
  /// In en, this message translates to:
  /// **'Five cards about you, the other person and the connection between you.'**
  String get tarotSpreadRelationshipInfo;

  /// No description provided for @tarotQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Your question (optional)'**
  String get tarotQuestionHint;

  /// No description provided for @tarotDraw.
  ///
  /// In en, this message translates to:
  /// **'Shuffle and draw'**
  String get tarotDraw;

  /// No description provided for @tarotHistory.
  ///
  /// In en, this message translates to:
  /// **'Past readings'**
  String get tarotHistory;

  /// No description provided for @tarotNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Your readings will be saved here, only on this phone.'**
  String get tarotNoHistory;

  /// No description provided for @tarotClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get tarotClearHistory;

  /// No description provided for @tarotAstrology.
  ///
  /// In en, this message translates to:
  /// **'Astrological attribution'**
  String get tarotAstrology;

  /// No description provided for @tarotPositionPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tarotPositionPast;

  /// No description provided for @tarotPositionPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get tarotPositionPresent;

  /// No description provided for @tarotPositionFuture.
  ///
  /// In en, this message translates to:
  /// **'Future'**
  String get tarotPositionFuture;

  /// No description provided for @tarotPositionSituation.
  ///
  /// In en, this message translates to:
  /// **'The situation'**
  String get tarotPositionSituation;

  /// No description provided for @tarotPositionChallenge.
  ///
  /// In en, this message translates to:
  /// **'The challenge'**
  String get tarotPositionChallenge;

  /// No description provided for @tarotPositionFoundation.
  ///
  /// In en, this message translates to:
  /// **'Foundation'**
  String get tarotPositionFoundation;

  /// No description provided for @tarotPositionRecentPast.
  ///
  /// In en, this message translates to:
  /// **'Recent past'**
  String get tarotPositionRecentPast;

  /// No description provided for @tarotPositionPossibility.
  ///
  /// In en, this message translates to:
  /// **'What could be'**
  String get tarotPositionPossibility;

  /// No description provided for @tarotPositionNearFuture.
  ///
  /// In en, this message translates to:
  /// **'Near future'**
  String get tarotPositionNearFuture;

  /// No description provided for @tarotPositionSelf.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tarotPositionSelf;

  /// No description provided for @tarotPositionEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Surroundings'**
  String get tarotPositionEnvironment;

  /// No description provided for @tarotPositionHopesFears.
  ///
  /// In en, this message translates to:
  /// **'Hopes and fears'**
  String get tarotPositionHopesFears;

  /// No description provided for @tarotPositionOutcome.
  ///
  /// In en, this message translates to:
  /// **'Likely direction'**
  String get tarotPositionOutcome;

  /// No description provided for @tarotPositionYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tarotPositionYou;

  /// No description provided for @tarotPositionThem.
  ///
  /// In en, this message translates to:
  /// **'The other person'**
  String get tarotPositionThem;

  /// No description provided for @tarotPositionConnection.
  ///
  /// In en, this message translates to:
  /// **'The connection'**
  String get tarotPositionConnection;

  /// No description provided for @tarotPositionStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength to build on'**
  String get tarotPositionStrength;

  /// No description provided for @tarotPositionAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get tarotPositionAdvice;

  /// No description provided for @journalTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal and mood'**
  String get journalTitle;

  /// No description provided for @journalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track your mood alongside the Moon\'s cycle'**
  String get journalSubtitle;

  /// No description provided for @journalToday.
  ///
  /// In en, this message translates to:
  /// **'How are you today?'**
  String get journalToday;

  /// No description provided for @journalMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get journalMood;

  /// No description provided for @journalEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get journalEnergy;

  /// No description provided for @journalTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get journalTags;

  /// No description provided for @journalNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get journalNote;

  /// No description provided for @journalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything on your mind?'**
  String get journalNoteHint;

  /// No description provided for @journalSave.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get journalSave;

  /// No description provided for @journalSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get journalSaved;

  /// No description provided for @journalEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet. Add one a day to see patterns over time.'**
  String get journalEmpty;

  /// No description provided for @journalHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get journalHistory;

  /// No description provided for @journalChart.
  ///
  /// In en, this message translates to:
  /// **'Mood over time'**
  String get journalChart;

  /// No description provided for @journalInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get journalInsights;

  /// No description provided for @journalInsightsNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Insights appear after {count} entries. You have {have}.'**
  String journalInsightsNeedMore(int count, int have);

  /// No description provided for @journalInsightsNote.
  ///
  /// In en, this message translates to:
  /// **'These are simple averages from your own entries. A pattern here is a correlation, not proof that the Moon or anything else caused it.'**
  String get journalInsightsNote;

  /// No description provided for @journalAvgShukla.
  ///
  /// In en, this message translates to:
  /// **'Average mood in Shukla paksha (waxing Moon)'**
  String get journalAvgShukla;

  /// No description provided for @journalAvgKrishna.
  ///
  /// In en, this message translates to:
  /// **'Average mood in Krishna paksha (waning Moon)'**
  String get journalAvgKrishna;

  /// No description provided for @journalAvgByElement.
  ///
  /// In en, this message translates to:
  /// **'Average mood by the Moon\'s element'**
  String get journalAvgByElement;

  /// No description provided for @journalAvgByWeekday.
  ///
  /// In en, this message translates to:
  /// **'Average mood by weekday'**
  String get journalAvgByWeekday;

  /// No description provided for @journalExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get journalExport;

  /// No description provided for @journalDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all entries'**
  String get journalDeleteAll;

  /// No description provided for @journalDeleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes all journal entries from this phone.'**
  String get journalDeleteAllConfirm;

  /// No description provided for @journalDeleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get journalDeleteEntry;

  /// No description provided for @journalSky.
  ///
  /// In en, this message translates to:
  /// **'Sky that day'**
  String get journalSky;

  /// No description provided for @journalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your journal never leaves this phone unless you export it.'**
  String get journalPrivacy;

  /// No description provided for @wellnessMeditationTitle.
  ///
  /// In en, this message translates to:
  /// **'Meditation and breathing'**
  String get wellnessMeditationTitle;

  /// No description provided for @wellnessMeditationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guided breathing, nadi shodhana and Om chanting'**
  String get wellnessMeditationSubtitle;

  /// No description provided for @wellnessBreathIn.
  ///
  /// In en, this message translates to:
  /// **'Breathe in'**
  String get wellnessBreathIn;

  /// No description provided for @wellnessBreathOut.
  ///
  /// In en, this message translates to:
  /// **'Breathe out'**
  String get wellnessBreathOut;

  /// No description provided for @wellnessHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get wellnessHold;

  /// No description provided for @wellnessInLeft.
  ///
  /// In en, this message translates to:
  /// **'In through the left nostril'**
  String get wellnessInLeft;

  /// No description provided for @wellnessInRight.
  ///
  /// In en, this message translates to:
  /// **'In through the right nostril'**
  String get wellnessInRight;

  /// No description provided for @wellnessOutLeft.
  ///
  /// In en, this message translates to:
  /// **'Out through the left nostril'**
  String get wellnessOutLeft;

  /// No description provided for @wellnessOutRight.
  ///
  /// In en, this message translates to:
  /// **'Out through the right nostril'**
  String get wellnessOutRight;

  /// No description provided for @wellnessChant.
  ///
  /// In en, this message translates to:
  /// **'Chant Om'**
  String get wellnessChant;

  /// No description provided for @wellnessStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get wellnessStart;

  /// No description provided for @wellnessStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get wellnessStop;

  /// No description provided for @wellnessMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String wellnessMinutes(int minutes);

  /// No description provided for @wellnessSessionDone.
  ///
  /// In en, this message translates to:
  /// **'Session complete. Notice how you feel.'**
  String get wellnessSessionDone;

  /// No description provided for @wellnessPatternBox.
  ///
  /// In en, this message translates to:
  /// **'Box breathing (4-4-4-4)'**
  String get wellnessPatternBox;

  /// No description provided for @wellnessPatternBoxInfo.
  ///
  /// In en, this message translates to:
  /// **'Equal counts of inhaling, holding, exhaling and holding. Steadies the mind.'**
  String get wellnessPatternBoxInfo;

  /// No description provided for @wellnessPattern478.
  ///
  /// In en, this message translates to:
  /// **'4-7-8 breathing'**
  String get wellnessPattern478;

  /// No description provided for @wellnessPattern478Info.
  ///
  /// In en, this message translates to:
  /// **'Inhale for 4, hold for 7, exhale for 8. Often used to relax before sleep.'**
  String get wellnessPattern478Info;

  /// No description provided for @wellnessPatternNadi.
  ///
  /// In en, this message translates to:
  /// **'Nadi shodhana'**
  String get wellnessPatternNadi;

  /// No description provided for @wellnessPatternNadiInfo.
  ///
  /// In en, this message translates to:
  /// **'Alternate-nostril breathing from yoga. Close the right nostril with the right thumb to inhale on the left; close the left with the ring finger to exhale on the right; then reverse.'**
  String get wellnessPatternNadiInfo;

  /// No description provided for @wellnessPatternOm.
  ///
  /// In en, this message translates to:
  /// **'Om chanting'**
  String get wellnessPatternOm;

  /// No description provided for @wellnessPatternOmInfo.
  ///
  /// In en, this message translates to:
  /// **'Inhale deeply, then chant a long \"Ommm\" on the exhale, feeling the vibration.'**
  String get wellnessPatternOmInfo;

  /// No description provided for @wellnessDayTheme.
  ///
  /// In en, this message translates to:
  /// **'Today is ruled by {planet}: {theme}'**
  String wellnessDayTheme(String planet, String theme);

  /// No description provided for @wellnessHealthNote.
  ///
  /// In en, this message translates to:
  /// **'Stop if you feel dizzy or uncomfortable. If you have a medical condition, check with a doctor before breath-holding practices.'**
  String get wellnessHealthNote;

  /// No description provided for @palmTitle.
  ///
  /// In en, this message translates to:
  /// **'Palm reading guide'**
  String get palmTitle;

  /// No description provided for @palmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A guided, honest self-reading of your hand'**
  String get palmSubtitle;

  /// No description provided for @palmAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo of your palm (optional)'**
  String get palmAddPhoto;

  /// No description provided for @palmTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get palmTakePhoto;

  /// No description provided for @palmChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get palmChoosePhoto;

  /// No description provided for @palmNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get palmNext;

  /// No description provided for @palmBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get palmBack;

  /// No description provided for @palmSeeReading.
  ///
  /// In en, this message translates to:
  /// **'See my reading'**
  String get palmSeeReading;

  /// No description provided for @palmReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your palm reading'**
  String get palmReadingTitle;

  /// No description provided for @palmStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get palmStartOver;

  /// No description provided for @palmStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String palmStepOf(int step, int total);

  /// No description provided for @advTabStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get advTabStrength;

  /// No description provided for @advTabJaimini.
  ///
  /// In en, this message translates to:
  /// **'Jaimini'**
  String get advTabJaimini;

  /// No description provided for @advTabLalKitab.
  ///
  /// In en, this message translates to:
  /// **'Lal Kitab'**
  String get advTabLalKitab;

  /// No description provided for @advTabForecast.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get advTabForecast;

  /// No description provided for @advNeedsTime.
  ///
  /// In en, this message translates to:
  /// **'This needs an exact birth time and place.'**
  String get advNeedsTime;

  /// No description provided for @advNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get advNone;

  /// No description provided for @advTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get advTotal;

  /// No description provided for @advShadbala.
  ///
  /// In en, this message translates to:
  /// **'Shadbala (six-fold strength)'**
  String get advShadbala;

  /// No description provided for @advShadbalaIntro.
  ///
  /// In en, this message translates to:
  /// **'Shadbala measures how able each planet is to deliver its results (BPHS ch. 27). The marker shows the classical minimum; a bar beyond it means the planet is considered strong.'**
  String get advShadbalaIntro;

  /// No description provided for @advRupas.
  ///
  /// In en, this message translates to:
  /// **'{value} rupas'**
  String advRupas(String value);

  /// No description provided for @advRequired.
  ///
  /// In en, this message translates to:
  /// **'minimum {value}'**
  String advRequired(String value);

  /// No description provided for @advShadbalaParts.
  ///
  /// In en, this message translates to:
  /// **'Sthana {sthana} · Dig {dig} · Kala {kala} · Chesta {chesta} · Naisargika {nai} · Drik {drik}'**
  String advShadbalaParts(
    String sthana,
    String dig,
    String kala,
    String chesta,
    String nai,
    String drik,
  );

  /// No description provided for @advShadbalaNote.
  ///
  /// In en, this message translates to:
  /// **'Calculated in virupas (60 = 1 rupa). Software differs in a few sub-parts (Chesta, Abda/Masa lords, Yuddha); our method choices are listed in the open-source code, so numbers may differ slightly from other programs.'**
  String get advShadbalaNote;

  /// No description provided for @advAshtakavarga.
  ///
  /// In en, this message translates to:
  /// **'Ashtakavarga'**
  String get advAshtakavarga;

  /// No description provided for @advAshtakavargaIntro.
  ///
  /// In en, this message translates to:
  /// **'Benefic points (bindus) each sign receives from the seven planets and the Lagna. Signs with 28 or more points in the Sarvashtakavarga are traditionally considered supportive for transits.'**
  String get advAshtakavargaIntro;

  /// No description provided for @advSav.
  ///
  /// In en, this message translates to:
  /// **'Sarvashtakavarga'**
  String get advSav;

  /// No description provided for @advBav.
  ///
  /// In en, this message translates to:
  /// **'Bhinnashtakavarga'**
  String get advBav;

  /// No description provided for @advJaiminiIntro.
  ///
  /// In en, this message translates to:
  /// **'Jaimini astrology uses movable significators (chara karakas), arudha padas and sign-based dashas.'**
  String get advJaiminiIntro;

  /// No description provided for @advKarakas.
  ///
  /// In en, this message translates to:
  /// **'Chara karakas'**
  String get advKarakas;

  /// No description provided for @advKarakaScheme8.
  ///
  /// In en, this message translates to:
  /// **'8-karaka scheme (include Rahu)'**
  String get advKarakaScheme8;

  /// No description provided for @advKarakamsa.
  ///
  /// In en, this message translates to:
  /// **'Karakamsa (navamsa of the Atmakaraka)'**
  String get advKarakamsa;

  /// No description provided for @advArudhas.
  ///
  /// In en, this message translates to:
  /// **'Arudha padas'**
  String get advArudhas;

  /// No description provided for @advArudhaLagna.
  ///
  /// In en, this message translates to:
  /// **'Arudha Lagna (AL)'**
  String get advArudhaLagna;

  /// No description provided for @advUpapada.
  ///
  /// In en, this message translates to:
  /// **'Upapada (UL)'**
  String get advUpapada;

  /// No description provided for @advCharaDasha.
  ///
  /// In en, this message translates to:
  /// **'Chara dasha'**
  String get advCharaDasha;

  /// No description provided for @advCharaDashaNote.
  ///
  /// In en, this message translates to:
  /// **'Method of K.N. Rao: the direction follows the 9th sign from the Lagna; years are counted from each sign to its lord. Other Chara dasha variants exist.'**
  String get advCharaDashaNote;

  /// No description provided for @advYears.
  ///
  /// In en, this message translates to:
  /// **'{count} years'**
  String advYears(int count);

  /// No description provided for @advLalKitabIntro.
  ///
  /// In en, this message translates to:
  /// **'In Lal Kitab the signs are fixed to the houses (Aries = 1st house) and each planet sits in the house of its sign. Meanings below are short summaries of the Lal Kitab tradition.'**
  String get advLalKitabIntro;

  /// No description provided for @advPakkaGhar.
  ///
  /// In en, this message translates to:
  /// **'In pakka ghar (permanent house)'**
  String get advPakkaGhar;

  /// No description provided for @advSleepingHouses.
  ///
  /// In en, this message translates to:
  /// **'Sleeping houses'**
  String get advSleepingHouses;

  /// No description provided for @advSleepingNote.
  ///
  /// In en, this message translates to:
  /// **'Simplified rule: an empty house that is not aspected from the opposite house. Lal Kitab commentators use further aspect rules.'**
  String get advSleepingNote;

  /// No description provided for @advVarshphalNote.
  ///
  /// In en, this message translates to:
  /// **'Lal Kitab Varshphal (annual chart) is not included yet: we only publish tables we have verified against a primary source.'**
  String get advVarshphalNote;

  /// No description provided for @advHouseN.
  ///
  /// In en, this message translates to:
  /// **'House {house}'**
  String advHouseN(int house);

  /// No description provided for @advProgressions.
  ///
  /// In en, this message translates to:
  /// **'Secondary progressions'**
  String get advProgressions;

  /// No description provided for @advProgressionsNote.
  ///
  /// In en, this message translates to:
  /// **'A day after birth stands for a year of life. The MC is moved by the solar arc and the Ascendant derived from it.'**
  String get advProgressionsNote;

  /// No description provided for @advForDate.
  ///
  /// In en, this message translates to:
  /// **'For date'**
  String get advForDate;

  /// No description provided for @advSolarReturn.
  ///
  /// In en, this message translates to:
  /// **'Solar return'**
  String get advSolarReturn;

  /// No description provided for @advSolarReturnNote.
  ///
  /// In en, this message translates to:
  /// **'The chart for the moment the Sun returns to its birth position each year, cast for the birthplace.'**
  String get advSolarReturnNote;

  /// No description provided for @advYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get advYear;

  /// No description provided for @advReturnMoment.
  ///
  /// In en, this message translates to:
  /// **'Exact return: {time}'**
  String advReturnMoment(String time);

  /// No description provided for @advLunarReturn.
  ///
  /// In en, this message translates to:
  /// **'Next lunar return'**
  String get advLunarReturn;

  /// No description provided for @advComposite.
  ///
  /// In en, this message translates to:
  /// **'Composite chart'**
  String get advComposite;

  /// No description provided for @advCompositeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Midpoint chart of a relationship'**
  String get advCompositeSubtitle;

  /// No description provided for @advCompositeIntro.
  ///
  /// In en, this message translates to:
  /// **'A composite chart places every planet at the midpoint between two people\'s positions. Western astrologers read it as the chart of the relationship itself.'**
  String get advCompositeIntro;

  /// No description provided for @advPersonA.
  ///
  /// In en, this message translates to:
  /// **'First person'**
  String get advPersonA;

  /// No description provided for @advPersonB.
  ///
  /// In en, this message translates to:
  /// **'Second person'**
  String get advPersonB;

  /// No description provided for @advCompositeNeedProfiles.
  ///
  /// In en, this message translates to:
  /// **'Add at least two profiles with birth dates to make a composite chart.'**
  String get advCompositeNeedProfiles;

  /// No description provided for @advPositions.
  ///
  /// In en, this message translates to:
  /// **'Positions'**
  String get advPositions;

  /// No description provided for @aiAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Drishti'**
  String get aiAskTitle;

  /// No description provided for @aiAskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Questions about your chart, answered from its calculations'**
  String get aiAskSubtitle;

  /// No description provided for @aiAskHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about career, studies, relationships…'**
  String get aiAskHint;

  /// No description provided for @aiSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiSend;

  /// No description provided for @aiStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get aiStop;

  /// No description provided for @aiBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on'**
  String get aiBasedOn;

  /// No description provided for @aiNotes.
  ///
  /// In en, this message translates to:
  /// **'Please note'**
  String get aiNotes;

  /// No description provided for @aiImproveWith.
  ///
  /// In en, this message translates to:
  /// **'Make this more accurate'**
  String get aiImproveWith;

  /// No description provided for @aiNoProfile.
  ///
  /// In en, this message translates to:
  /// **'Create a profile with a birth date to ask questions about a chart.'**
  String get aiNoProfile;

  /// No description provided for @aiProfileFor.
  ///
  /// In en, this message translates to:
  /// **'Answers for {name}'**
  String aiProfileFor(String name);

  /// No description provided for @aiRuleMode.
  ///
  /// In en, this message translates to:
  /// **'Answers come from Drishti\'s built-in rules, which work offline on every phone. Download the on-phone AI model for conversational answers.'**
  String get aiRuleMode;

  /// No description provided for @aiModelMode.
  ///
  /// In en, this message translates to:
  /// **'Using the on-phone AI model. Every answer is checked against your calculated chart.'**
  String get aiModelMode;

  /// No description provided for @aiReplaced.
  ///
  /// In en, this message translates to:
  /// **'The AI\'s draft did not pass Drishti\'s safety and accuracy check, so the rule-based answer is shown instead.'**
  String get aiReplaced;

  /// No description provided for @aiLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The AI model could not be loaded on this phone, so rule-based answers are used.'**
  String get aiLoadFailed;

  /// No description provided for @aiExplain.
  ///
  /// In en, this message translates to:
  /// **'Explain'**
  String get aiExplain;

  /// No description provided for @aiAskMore.
  ///
  /// In en, this message translates to:
  /// **'Ask more'**
  String get aiAskMore;

  /// No description provided for @aiSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get aiSource;

  /// No description provided for @aiTryAsking.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get aiTryAsking;

  /// No description provided for @aiSuggestCareer.
  ///
  /// In en, this message translates to:
  /// **'How does my chart look for career?'**
  String get aiSuggestCareer;

  /// No description provided for @aiSuggestPersonality.
  ///
  /// In en, this message translates to:
  /// **'What does my chart say about my nature?'**
  String get aiSuggestPersonality;

  /// No description provided for @aiSuggestPeriod.
  ///
  /// In en, this message translates to:
  /// **'What does my current dasha mean?'**
  String get aiSuggestPeriod;

  /// No description provided for @aiSuggestStudies.
  ///
  /// In en, this message translates to:
  /// **'When is a good period for studies?'**
  String get aiSuggestStudies;

  /// No description provided for @aiHistory.
  ///
  /// In en, this message translates to:
  /// **'Previous questions'**
  String get aiHistory;

  /// No description provided for @aiModelTitle.
  ///
  /// In en, this message translates to:
  /// **'On-phone AI model'**
  String get aiModelTitle;

  /// No description provided for @aiModelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download, use or remove the AI model'**
  String get aiModelSubtitle;

  /// No description provided for @aiModelIntro.
  ///
  /// In en, this message translates to:
  /// **'The AI model runs entirely on your phone. Nothing you ask is sent anywhere. Without it, Drishti still answers using its built-in rules.'**
  String get aiModelIntro;

  /// No description provided for @aiNotReleased.
  ///
  /// In en, this message translates to:
  /// **'Not released yet'**
  String get aiNotReleased;

  /// No description provided for @aiDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get aiDownload;

  /// No description provided for @aiDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String aiDownloading(String percent);

  /// No description provided for @aiPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get aiPause;

  /// No description provided for @aiResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get aiResume;

  /// No description provided for @aiDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get aiDelete;

  /// No description provided for @aiInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get aiInstalled;

  /// No description provided for @aiUse.
  ///
  /// In en, this message translates to:
  /// **'Use this model'**
  String get aiUse;

  /// No description provided for @aiInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get aiInUse;

  /// No description provided for @aiStopUsing.
  ///
  /// In en, this message translates to:
  /// **'Stop using'**
  String get aiStopUsing;

  /// No description provided for @aiWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download only on Wi‑Fi'**
  String get aiWifiOnly;

  /// No description provided for @aiMinRam.
  ///
  /// In en, this message translates to:
  /// **'Needs about {gb} GB of RAM'**
  String aiMinRam(int gb);

  /// No description provided for @aiLicense.
  ///
  /// In en, this message translates to:
  /// **'Licence: {license}'**
  String aiLicense(String license);

  /// No description provided for @aiMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'AI memory'**
  String get aiMemoryTitle;

  /// No description provided for @aiMemorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'See or delete what Drishti remembers'**
  String get aiMemorySubtitle;

  /// No description provided for @aiMemoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing remembered yet.'**
  String get aiMemoryEmpty;

  /// No description provided for @aiLifeFacts.
  ///
  /// In en, this message translates to:
  /// **'Things you told Drishti'**
  String get aiLifeFacts;

  /// No description provided for @aiLifeFactsInfo.
  ///
  /// In en, this message translates to:
  /// **'Optional notes (e.g. \"I work in teaching\") that help answers. Stored only on this phone.'**
  String get aiLifeFactsInfo;

  /// No description provided for @aiAddLifeFact.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get aiAddLifeFact;

  /// No description provided for @aiLifeFactHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. I am studying engineering'**
  String get aiLifeFactHint;

  /// No description provided for @aiClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear this profile\'s memory'**
  String get aiClearHistory;

  /// No description provided for @aiClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all AI memory'**
  String get aiClearAll;

  /// No description provided for @aiClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'This deletes the remembered questions and notes from this phone.'**
  String get aiClearConfirm;

  /// No description provided for @aiCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiCancel;

  /// No description provided for @aiConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aiConfirm;

  /// No description provided for @aiAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get aiAdd;

  /// No description provided for @rectTitle.
  ///
  /// In en, this message translates to:
  /// **'Birth time rectification'**
  String get rectTitle;

  /// No description provided for @rectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Estimate an uncertain birth time from life events'**
  String get rectSubtitle;

  /// No description provided for @rectIntro.
  ///
  /// In en, this message translates to:
  /// **'If you know your birth time only roughly, Drishti can check which times in a range fit your major life events best, using traditional dasha and transit rules.'**
  String get rectIntro;

  /// No description provided for @rectNeedsDatePlace.
  ///
  /// In en, this message translates to:
  /// **'Rectification needs a birth date and birthplace in this profile.'**
  String get rectNeedsDatePlace;

  /// No description provided for @rectChooseProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get rectChooseProfile;

  /// No description provided for @rectWindow.
  ///
  /// In en, this message translates to:
  /// **'Possible birth time range'**
  String get rectWindow;

  /// No description provided for @rectFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get rectFrom;

  /// No description provided for @rectTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get rectTo;

  /// No description provided for @rectEvents.
  ///
  /// In en, this message translates to:
  /// **'Life events'**
  String get rectEvents;

  /// No description provided for @rectEventsInfo.
  ///
  /// In en, this message translates to:
  /// **'Add dated events you are sure about. Three or more give more meaningful results.'**
  String get rectEventsInfo;

  /// No description provided for @rectAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get rectAddEvent;

  /// No description provided for @rectNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events added yet.'**
  String get rectNoEvents;

  /// No description provided for @rectEventType.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get rectEventType;

  /// No description provided for @rectEventDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get rectEventDate;

  /// No description provided for @rectEventNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get rectEventNote;

  /// No description provided for @rectSaveEvent.
  ///
  /// In en, this message translates to:
  /// **'Save event'**
  String get rectSaveEvent;

  /// No description provided for @rectRun.
  ///
  /// In en, this message translates to:
  /// **'Find consistent times'**
  String get rectRun;

  /// No description provided for @rectRunning.
  ///
  /// In en, this message translates to:
  /// **'Checking possible birth times…'**
  String get rectRunning;

  /// No description provided for @rectResults.
  ///
  /// In en, this message translates to:
  /// **'Time ranges that fit best'**
  String get rectResults;

  /// No description provided for @rectScore.
  ///
  /// In en, this message translates to:
  /// **'Fit score {score}'**
  String rectScore(String score);

  /// No description provided for @rectLagnas.
  ///
  /// In en, this message translates to:
  /// **'Lagna {d1} · Navamsa {d9} · Dasamsa {d10}'**
  String rectLagnas(String d1, String d9, String d10);

  /// No description provided for @rectApply.
  ///
  /// In en, this message translates to:
  /// **'Use {time}'**
  String rectApply(String time);

  /// No description provided for @rectApplied.
  ///
  /// In en, this message translates to:
  /// **'Birth time set to {time} and marked approximate.'**
  String rectApplied(String time);

  /// No description provided for @rectCaveat.
  ///
  /// In en, this message translates to:
  /// **'Rectification is an estimate based on traditional rules, not a measurement. Different astrologers use different methods and may reach different times. Prefer a recorded birth time (hospital or family records) whenever you have one.'**
  String get rectCaveat;

  /// No description provided for @rectNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No reasons found for this event at this time.'**
  String get rectNoMatch;

  /// No description provided for @rectEventMarriage.
  ///
  /// In en, this message translates to:
  /// **'Marriage'**
  String get rectEventMarriage;

  /// No description provided for @rectEventChildBirth.
  ///
  /// In en, this message translates to:
  /// **'Birth of a child'**
  String get rectEventChildBirth;

  /// No description provided for @rectEventJobStart.
  ///
  /// In en, this message translates to:
  /// **'Started a job'**
  String get rectEventJobStart;

  /// No description provided for @rectEventJobLoss.
  ///
  /// In en, this message translates to:
  /// **'Left or lost a job'**
  String get rectEventJobLoss;

  /// No description provided for @rectEventRelocation.
  ///
  /// In en, this message translates to:
  /// **'Moved home or city'**
  String get rectEventRelocation;

  /// No description provided for @rectEventAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get rectEventAccident;

  /// No description provided for @rectEventIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get rectEventIllness;

  /// No description provided for @rectEventParentDeath.
  ///
  /// In en, this message translates to:
  /// **'Loss of a parent'**
  String get rectEventParentDeath;

  /// No description provided for @rectEventEducation.
  ///
  /// In en, this message translates to:
  /// **'Education milestone'**
  String get rectEventEducation;

  /// No description provided for @rectEventOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get rectEventOther;

  /// No description provided for @festTitle.
  ///
  /// In en, this message translates to:
  /// **'Festivals & Vrats'**
  String get festTitle;

  /// No description provided for @festSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Festivals, Ekadashis, sankrantis and eclipses for your place'**
  String get festSubtitle;

  /// No description provided for @festAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get festAll;

  /// No description provided for @festFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get festFestivals;

  /// No description provided for @festVrats.
  ///
  /// In en, this message translates to:
  /// **'Vrats'**
  String get festVrats;

  /// No description provided for @festSankrantis.
  ///
  /// In en, this message translates to:
  /// **'Sankrantis'**
  String get festSankrantis;

  /// No description provided for @festEclipses.
  ///
  /// In en, this message translates to:
  /// **'Eclipses'**
  String get festEclipses;

  /// No description provided for @festNoEventsDay.
  ///
  /// In en, this message translates to:
  /// **'No festivals or vrats on this day.'**
  String get festNoEventsDay;

  /// No description provided for @festNoEventsMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this filter in this month.'**
  String get festNoEventsMonth;

  /// No description provided for @festHowDecided.
  ///
  /// In en, this message translates to:
  /// **'How this date was decided'**
  String get festHowDecided;

  /// No description provided for @festRegionalNote.
  ///
  /// In en, this message translates to:
  /// **'Regional and family traditions'**
  String get festRegionalNote;

  /// No description provided for @festTimings.
  ///
  /// In en, this message translates to:
  /// **'Timings'**
  String get festTimings;

  /// No description provided for @festTithiSpan.
  ///
  /// In en, this message translates to:
  /// **'Tithi: {start} to {end}'**
  String festTithiSpan(String start, String end);

  /// No description provided for @festWindow.
  ///
  /// In en, this message translates to:
  /// **'Observance window: {start} to {end}'**
  String festWindow(String start, String end);

  /// No description provided for @festMoment.
  ///
  /// In en, this message translates to:
  /// **'Exact moment: {time}'**
  String festMoment(String time);

  /// No description provided for @festCalculatedFor.
  ///
  /// In en, this message translates to:
  /// **'Calculated for {place}'**
  String festCalculatedFor(String place);

  /// No description provided for @festDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Dates follow the common North Indian (Smarta) panchang rules for the chosen place. Your family, temple or regional tradition may observe some days differently; both are valid.'**
  String get festDisclaimer;

  /// No description provided for @festToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get festToday;

  /// No description provided for @festLoading.
  ///
  /// In en, this message translates to:
  /// **'Calculating the calendar on your phone…'**
  String get festLoading;

  /// No description provided for @festOpenMuhurat.
  ///
  /// In en, this message translates to:
  /// **'Muhurat finder'**
  String get festOpenMuhurat;

  /// No description provided for @muhuratTitle.
  ///
  /// In en, this message translates to:
  /// **'Muhurat Finder'**
  String get muhuratTitle;

  /// No description provided for @muhuratSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auspicious times for important beginnings'**
  String get muhuratSubtitle;

  /// No description provided for @muhuratActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get muhuratActivity;

  /// No description provided for @muhuratFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get muhuratFrom;

  /// No description provided for @muhuratTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get muhuratTo;

  /// No description provided for @muhuratPersonalise.
  ///
  /// In en, this message translates to:
  /// **'Personalise for'**
  String get muhuratPersonalise;

  /// No description provided for @muhuratGeneral.
  ///
  /// In en, this message translates to:
  /// **'General (no profile)'**
  String get muhuratGeneral;

  /// No description provided for @muhuratPersonaliseInfo.
  ///
  /// In en, this message translates to:
  /// **'With a profile, Tara Bala and Chandra Bala (how the day\'s Moon relates to the birth Moon) are added to the checks.'**
  String get muhuratPersonaliseInfo;

  /// No description provided for @muhuratFind.
  ///
  /// In en, this message translates to:
  /// **'Find muhurats'**
  String get muhuratFind;

  /// No description provided for @muhuratSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching day by day…'**
  String get muhuratSearching;

  /// No description provided for @muhuratNoResults.
  ///
  /// In en, this message translates to:
  /// **'No window met all the rules in this range. Try a longer range or relax the seasonal rules.'**
  String get muhuratNoResults;

  /// No description provided for @muhuratResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 window found} other{{count} windows found}}'**
  String muhuratResults(int count);

  /// No description provided for @muhuratScore.
  ///
  /// In en, this message translates to:
  /// **'Score {score}/100'**
  String muhuratScore(int score);

  /// No description provided for @muhuratRangeTooLong.
  ///
  /// In en, this message translates to:
  /// **'Please choose a range of up to 180 days.'**
  String get muhuratRangeTooLong;

  /// No description provided for @muhuratRulesMet.
  ///
  /// In en, this message translates to:
  /// **'Rules met'**
  String get muhuratRulesMet;

  /// No description provided for @muhuratRulesMissed.
  ///
  /// In en, this message translates to:
  /// **'Rules not met'**
  String get muhuratRulesMissed;

  /// No description provided for @muhuratDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This follows general Panchang-shuddhi rules found in muhurta texts and popular panchangs. Lists of favourable days differ between traditions, and important ceremonies are often fixed together with a family priest or astrologer.'**
  String get muhuratDisclaimer;

  /// No description provided for @muhuratAvoidKharmas.
  ///
  /// In en, this message translates to:
  /// **'Avoid Kharmas'**
  String get muhuratAvoidKharmas;

  /// No description provided for @muhuratAvoidKharmasInfo.
  ///
  /// In en, this message translates to:
  /// **'When the Sun is in sidereal Sagittarius or Pisces (about mid-December to mid-January and mid-March to mid-April), many traditions pause weddings and similar ceremonies.'**
  String get muhuratAvoidKharmasInfo;

  /// No description provided for @muhuratAvoidCombust.
  ///
  /// In en, this message translates to:
  /// **'Avoid Guru/Shukra asta'**
  String get muhuratAvoidCombust;

  /// No description provided for @muhuratAvoidCombustInfo.
  ///
  /// In en, this message translates to:
  /// **'When Jupiter or Venus is too close to the Sun (combust), they are traditionally considered too weak for weddings and house-warming.'**
  String get muhuratAvoidCombustInfo;

  /// No description provided for @muhuratAvoidChaturmas.
  ///
  /// In en, this message translates to:
  /// **'Avoid Chaturmas'**
  String get muhuratAvoidChaturmas;

  /// No description provided for @muhuratAvoidChaturmasInfo.
  ///
  /// In en, this message translates to:
  /// **'From Devshayani to Prabodhini Ekadashi, North Indian practice usually avoids weddings and house-warming. Many South Indian traditions do not follow this.'**
  String get muhuratAvoidChaturmasInfo;

  /// No description provided for @muhuratActMarriage.
  ///
  /// In en, this message translates to:
  /// **'Marriage'**
  String get muhuratActMarriage;

  /// No description provided for @muhuratActGrihaPravesh.
  ///
  /// In en, this message translates to:
  /// **'Griha Pravesh (house-warming)'**
  String get muhuratActGrihaPravesh;

  /// No description provided for @muhuratActVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle purchase'**
  String get muhuratActVehicle;

  /// No description provided for @muhuratActProperty.
  ///
  /// In en, this message translates to:
  /// **'Property purchase'**
  String get muhuratActProperty;

  /// No description provided for @muhuratActBusiness.
  ///
  /// In en, this message translates to:
  /// **'Starting a business'**
  String get muhuratActBusiness;

  /// No description provided for @muhuratActTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get muhuratActTravel;

  /// No description provided for @muhuratActNaming.
  ///
  /// In en, this message translates to:
  /// **'Naming ceremony (Namakarana)'**
  String get muhuratActNaming;

  /// No description provided for @muhuratActMundan.
  ///
  /// In en, this message translates to:
  /// **'Mundan (first haircut)'**
  String get muhuratActMundan;

  /// No description provided for @muhuratActEducation.
  ///
  /// In en, this message translates to:
  /// **'Starting education (Vidyarambha)'**
  String get muhuratActEducation;

  /// No description provided for @muhuratChkNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Favourable nakshatra: {value}'**
  String muhuratChkNakshatra(String value);

  /// No description provided for @muhuratChkTithi.
  ///
  /// In en, this message translates to:
  /// **'Favourable tithi: {value}'**
  String muhuratChkTithi(String value);

  /// No description provided for @muhuratChkVara.
  ///
  /// In en, this message translates to:
  /// **'Favourable weekday: {value}'**
  String muhuratChkVara(String value);

  /// No description provided for @muhuratChkYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga not on the avoid list: {value}'**
  String muhuratChkYoga(String value);

  /// No description provided for @muhuratChkVyatipata.
  ///
  /// In en, this message translates to:
  /// **'Not Vyatipata or Vaidhriti yoga'**
  String get muhuratChkVyatipata;

  /// No description provided for @muhuratChkVishti.
  ///
  /// In en, this message translates to:
  /// **'Not Vishti (Bhadra) karana'**
  String get muhuratChkVishti;

  /// No description provided for @muhuratChkRahuKaal.
  ///
  /// In en, this message translates to:
  /// **'Outside Rahu Kaal'**
  String get muhuratChkRahuKaal;

  /// No description provided for @muhuratChkYamaganda.
  ///
  /// In en, this message translates to:
  /// **'Outside Yamaganda'**
  String get muhuratChkYamaganda;

  /// No description provided for @muhuratChkGulika.
  ///
  /// In en, this message translates to:
  /// **'Outside Gulika Kaal'**
  String get muhuratChkGulika;

  /// No description provided for @muhuratChkEclipse.
  ///
  /// In en, this message translates to:
  /// **'Not an eclipse day'**
  String get muhuratChkEclipse;

  /// No description provided for @muhuratChkKharmas.
  ///
  /// In en, this message translates to:
  /// **'Not in Kharmas'**
  String get muhuratChkKharmas;

  /// No description provided for @muhuratChkCombustJupiter.
  ///
  /// In en, this message translates to:
  /// **'Jupiter not combust'**
  String get muhuratChkCombustJupiter;

  /// No description provided for @muhuratChkCombustVenus.
  ///
  /// In en, this message translates to:
  /// **'Venus not combust'**
  String get muhuratChkCombustVenus;

  /// No description provided for @muhuratChkChaturmas.
  ///
  /// In en, this message translates to:
  /// **'Not in Chaturmas'**
  String get muhuratChkChaturmas;

  /// No description provided for @muhuratChkTara.
  ///
  /// In en, this message translates to:
  /// **'Tara Bala: {value}'**
  String muhuratChkTara(String value);

  /// No description provided for @muhuratChkChandra.
  ///
  /// In en, this message translates to:
  /// **'Chandra Bala: Moon in house {value} from the birth Moon'**
  String muhuratChkChandra(String value);

  /// No description provided for @wellnessThemeSun.
  ///
  /// In en, this message translates to:
  /// **'steady confidence; try a sunrise practice'**
  String get wellnessThemeSun;

  /// No description provided for @wellnessThemeMoon.
  ///
  /// In en, this message translates to:
  /// **'calm and soothing; try 4-7-8 breathing'**
  String get wellnessThemeMoon;

  /// No description provided for @wellnessThemeMars.
  ///
  /// In en, this message translates to:
  /// **'energy and courage; try box breathing'**
  String get wellnessThemeMars;

  /// No description provided for @wellnessThemeMercury.
  ///
  /// In en, this message translates to:
  /// **'clarity and focus; try nadi shodhana'**
  String get wellnessThemeMercury;

  /// No description provided for @wellnessThemeJupiter.
  ///
  /// In en, this message translates to:
  /// **'gratitude and wisdom; try Om chanting'**
  String get wellnessThemeJupiter;

  /// No description provided for @wellnessThemeVenus.
  ///
  /// In en, this message translates to:
  /// **'gentleness and harmony; try 4-7-8 breathing'**
  String get wellnessThemeVenus;

  /// No description provided for @wellnessThemeSaturn.
  ///
  /// In en, this message translates to:
  /// **'patience and grounding; try a longer box breathing session'**
  String get wellnessThemeSaturn;

  /// A time or date something lasts until; word order differs by language.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String untilDate(String date);

  /// No description provided for @advKarakaAK.
  ///
  /// In en, this message translates to:
  /// **'Atmakaraka'**
  String get advKarakaAK;

  /// No description provided for @advKarakaAmK.
  ///
  /// In en, this message translates to:
  /// **'Amatyakaraka'**
  String get advKarakaAmK;

  /// No description provided for @advKarakaBK.
  ///
  /// In en, this message translates to:
  /// **'Bhratrikaraka'**
  String get advKarakaBK;

  /// No description provided for @advKarakaMK.
  ///
  /// In en, this message translates to:
  /// **'Matrikaraka'**
  String get advKarakaMK;

  /// No description provided for @advKarakaPiK.
  ///
  /// In en, this message translates to:
  /// **'Pitrikaraka'**
  String get advKarakaPiK;

  /// No description provided for @advKarakaPK.
  ///
  /// In en, this message translates to:
  /// **'Putrakaraka'**
  String get advKarakaPK;

  /// No description provided for @advKarakaGK.
  ///
  /// In en, this message translates to:
  /// **'Gnatikaraka'**
  String get advKarakaGK;

  /// No description provided for @advKarakaDK.
  ///
  /// In en, this message translates to:
  /// **'Darakaraka'**
  String get advKarakaDK;

  /// Start of a time range.
  ///
  /// In en, this message translates to:
  /// **'From {time}'**
  String fromTime(String time);

  /// End of a time range.
  ///
  /// In en, this message translates to:
  /// **'To {time}'**
  String toTime(String time);

  /// No description provided for @aiModelLanguages.
  ///
  /// In en, this message translates to:
  /// **'AI answers in: {languages}. In other languages Drishti uses its built-in explanations.'**
  String aiModelLanguages(String languages);

  /// No description provided for @aiWifiOnlyInfo.
  ///
  /// In en, this message translates to:
  /// **'Large downloads start only on Wi‑Fi. On mobile data, Drishti asks you first.'**
  String get aiWifiOnlyInfo;

  /// No description provided for @aiNotOnWifiTitle.
  ///
  /// In en, this message translates to:
  /// **'Not on Wi‑Fi'**
  String get aiNotOnWifiTitle;

  /// No description provided for @aiNotOnWifiBody.
  ///
  /// In en, this message translates to:
  /// **'“Download only on Wi‑Fi” is on and this phone is not on Wi‑Fi. About {size} would use your mobile data. Download anyway?'**
  String aiNotOnWifiBody(String size);

  /// No description provided for @aiDownloadAnyway.
  ///
  /// In en, this message translates to:
  /// **'Download anyway'**
  String get aiDownloadAnyway;

  /// No description provided for @rewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad?'**
  String get rewardTitle;

  /// No description provided for @rewardBody.
  ///
  /// In en, this message translates to:
  /// **'Drishti is free for everyone because of ads. Watch a short ad to continue. After that, there are no more of these for 5 minutes.'**
  String get rewardBody;

  /// No description provided for @rewardWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get rewardWatch;

  /// No description provided for @rewardNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get rewardNotNow;

  /// No description provided for @rewardShowResult.
  ///
  /// In en, this message translates to:
  /// **'Show match result'**
  String get rewardShowResult;

  /// No description provided for @aiMoreDetail.
  ///
  /// In en, this message translates to:
  /// **'More detail'**
  String get aiMoreDetail;

  /// No description provided for @aiWhy.
  ///
  /// In en, this message translates to:
  /// **'Why? (chart reasons)'**
  String get aiWhy;

  /// No description provided for @dashaComingNext.
  ///
  /// In en, this message translates to:
  /// **'Coming next'**
  String get dashaComingNext;

  /// No description provided for @dashaMonthByMonth.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get dashaMonthByMonth;

  /// Start date of a coming period; word order differs by language.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String dashaFromDate(String date);

  /// No description provided for @dashaMonthNote.
  ///
  /// In en, this message translates to:
  /// **'Each line is a period running in that month: Mahadasha / Antardasha / Pratyantardasha. Tap 💡 for what it traditionally means.'**
  String get dashaMonthNote;

  /// No description provided for @matchWhatItMeans.
  ///
  /// In en, this message translates to:
  /// **'What it means for you'**
  String get matchWhatItMeans;

  /// No description provided for @matchAreaVarna.
  ///
  /// In en, this message translates to:
  /// **'Values and outlook'**
  String get matchAreaVarna;

  /// No description provided for @matchAreaVashya.
  ///
  /// In en, this message translates to:
  /// **'Mutual attraction and influence'**
  String get matchAreaVashya;

  /// No description provided for @matchAreaTara.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing and fortune together'**
  String get matchAreaTara;

  /// No description provided for @matchAreaYoni.
  ///
  /// In en, this message translates to:
  /// **'Physical and intimate compatibility'**
  String get matchAreaYoni;

  /// No description provided for @matchAreaMaitri.
  ///
  /// In en, this message translates to:
  /// **'Friendship and understanding'**
  String get matchAreaMaitri;

  /// No description provided for @matchAreaGana.
  ///
  /// In en, this message translates to:
  /// **'Temperament'**
  String get matchAreaGana;

  /// No description provided for @matchAreaBhakoot.
  ///
  /// In en, this message translates to:
  /// **'Family welfare and growth'**
  String get matchAreaBhakoot;

  /// No description provided for @matchAreaNadi.
  ///
  /// In en, this message translates to:
  /// **'Health and children (traditional view)'**
  String get matchAreaNadi;

  /// One life area of a kundli match and how well it matches.
  ///
  /// In en, this message translates to:
  /// **'{area}: matches well by tradition.'**
  String matchLevelGood(String area);

  /// One life area of a kundli match and how well it matches.
  ///
  /// In en, this message translates to:
  /// **'{area}: partly matches.'**
  String matchLevelPart(String area);

  /// One life area of a kundli match and how well it matches.
  ///
  /// In en, this message translates to:
  /// **'{area}: tradition sees a gap here, so it asks for more understanding and effort.'**
  String matchLevelLow(String area);

  /// No description provided for @numeroTapForDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap to see how it is calculated and what it means'**
  String get numeroTapForDetails;

  /// No description provided for @numeroHowCalculated.
  ///
  /// In en, this message translates to:
  /// **'How it is calculated'**
  String get numeroHowCalculated;

  /// No description provided for @numeroWhatItMeans.
  ///
  /// In en, this message translates to:
  /// **'What it means'**
  String get numeroWhatItMeans;

  /// No description provided for @numeroRepresents.
  ///
  /// In en, this message translates to:
  /// **'What this number represents'**
  String get numeroRepresents;

  /// No description provided for @numeroStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get numeroStrengths;

  /// No description provided for @numeroChallenges.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get numeroChallenges;

  /// No description provided for @numeroGuidance.
  ///
  /// In en, this message translates to:
  /// **'Guidance'**
  String get numeroGuidance;

  /// No description provided for @numeroPlanetLine.
  ///
  /// In en, this message translates to:
  /// **'Traditional planet: {planet}'**
  String numeroPlanetLine(String planet);

  /// No description provided for @numeroPartMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get numeroPartMonth;

  /// No description provided for @numeroPartDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get numeroPartDay;

  /// No description provided for @numeroPartYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get numeroPartYear;

  /// No description provided for @numeroPartCurrentYear.
  ///
  /// In en, this message translates to:
  /// **'Current year'**
  String get numeroPartCurrentYear;

  /// No description provided for @numeroPartSum.
  ///
  /// In en, this message translates to:
  /// **'Add them'**
  String get numeroPartSum;

  /// No description provided for @numeroPartDateDigits.
  ///
  /// In en, this message translates to:
  /// **'All digits of the date'**
  String get numeroPartDateDigits;

  /// No description provided for @numeroPartLetters.
  ///
  /// In en, this message translates to:
  /// **'All letters'**
  String get numeroPartLetters;

  /// No description provided for @numeroPartVowels.
  ///
  /// In en, this message translates to:
  /// **'Vowels (A, E, I, O, U)'**
  String get numeroPartVowels;

  /// No description provided for @numeroPartConsonants.
  ///
  /// In en, this message translates to:
  /// **'Consonants (Y is counted as a consonant)'**
  String get numeroPartConsonants;

  /// No description provided for @numeroLetterTablePy.
  ///
  /// In en, this message translates to:
  /// **'Pythagorean letter values'**
  String get numeroLetterTablePy;

  /// No description provided for @numeroLetterTableCh.
  ///
  /// In en, this message translates to:
  /// **'Chaldean letter values'**
  String get numeroLetterTableCh;

  /// No description provided for @numeroMasterKept.
  ///
  /// In en, this message translates to:
  /// **'{number} is a master number, so it is kept as it is.'**
  String numeroMasterKept(int number);

  /// No description provided for @numeroAlwaysReduced.
  ///
  /// In en, this message translates to:
  /// **'This number is always reduced to a single digit; master numbers are not kept.'**
  String get numeroAlwaysReduced;

  /// No description provided for @numeroResult.
  ///
  /// In en, this message translates to:
  /// **'Result: {number}'**
  String numeroResult(int number);

  /// No description provided for @numeroCombinations.
  ///
  /// In en, this message translates to:
  /// **'Combinations'**
  String get numeroCombinations;

  /// No description provided for @numeroPairTitle.
  ///
  /// In en, this message translates to:
  /// **'Mulank and Bhagyank pair'**
  String get numeroPairTitle;

  /// No description provided for @numeroPairNumbers.
  ///
  /// In en, this message translates to:
  /// **'Mulank {mulank} ({mulankPlanet}) and Bhagyank {bhagyank} ({bhagyankPlanet})'**
  String numeroPairNumbers(
    int mulank,
    String mulankPlanet,
    int bhagyank,
    String bhagyankPlanet,
  );

  /// No description provided for @numeroViewLine.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}: {relation}'**
  String numeroViewLine(String from, String to, String relation);

  /// No description provided for @numeroRelFriend.
  ///
  /// In en, this message translates to:
  /// **'friend'**
  String get numeroRelFriend;

  /// No description provided for @numeroRelNeutral.
  ///
  /// In en, this message translates to:
  /// **'neutral'**
  String get numeroRelNeutral;

  /// No description provided for @numeroRelEnemy.
  ///
  /// In en, this message translates to:
  /// **'enemy'**
  String get numeroRelEnemy;

  /// No description provided for @numeroPairSame.
  ///
  /// In en, this message translates to:
  /// **'Same number'**
  String get numeroPairSame;

  /// No description provided for @numeroPairFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get numeroPairFriendly;

  /// No description provided for @numeroPairNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get numeroPairNeutral;

  /// No description provided for @numeroPairChallenging.
  ///
  /// In en, this message translates to:
  /// **'Challenging'**
  String get numeroPairChallenging;

  /// No description provided for @numeroLoShuTitle.
  ///
  /// In en, this message translates to:
  /// **'Lo Shu grid'**
  String get numeroLoShuTitle;

  /// No description provided for @numeroLoShuAddMB.
  ///
  /// In en, this message translates to:
  /// **'Add Mulank and Bhagyank (usual Indian practice)'**
  String get numeroLoShuAddMB;

  /// No description provided for @numeroLoShuDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits placed: {digits}'**
  String numeroLoShuDigits(String digits);

  /// No description provided for @numeroLoShuRepeated.
  ///
  /// In en, this message translates to:
  /// **'Repeated numbers'**
  String get numeroLoShuRepeated;

  /// No description provided for @numeroLoShuMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing numbers'**
  String get numeroLoShuMissing;

  /// No description provided for @numeroLoShuPlanes.
  ///
  /// In en, this message translates to:
  /// **'Complete planes'**
  String get numeroLoShuPlanes;

  /// No description provided for @numeroLoShuNoRepeated.
  ///
  /// In en, this message translates to:
  /// **'No number repeats.'**
  String get numeroLoShuNoRepeated;

  /// No description provided for @numeroLoShuNoMissing.
  ///
  /// In en, this message translates to:
  /// **'Every number from 1 to 9 is present.'**
  String get numeroLoShuNoMissing;

  /// No description provided for @numeroLoShuNoPlanes.
  ///
  /// In en, this message translates to:
  /// **'No row, column or diagonal is complete.'**
  String get numeroLoShuNoPlanes;

  /// No description provided for @numeroCompoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Chaldean compound number'**
  String get numeroCompoundTitle;

  /// No description provided for @numeroCompoundReduced.
  ///
  /// In en, this message translates to:
  /// **'Your total {total} is above 52, so its digits are added: {compound}.'**
  String numeroCompoundReduced(int total, int compound);

  /// No description provided for @numeroPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal year, month and day'**
  String get numeroPersonalTitle;

  /// No description provided for @numeroPersonalFor.
  ///
  /// In en, this message translates to:
  /// **'For {date}'**
  String numeroPersonalFor(String date);

  /// No description provided for @numeroPersonalYear.
  ///
  /// In en, this message translates to:
  /// **'Personal year'**
  String get numeroPersonalYear;

  /// No description provided for @numeroPersonalMonth.
  ///
  /// In en, this message translates to:
  /// **'Personal month'**
  String get numeroPersonalMonth;

  /// No description provided for @numeroPersonalDay.
  ///
  /// In en, this message translates to:
  /// **'Personal day'**
  String get numeroPersonalDay;

  /// No description provided for @numeroAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About these methods'**
  String get numeroAboutTitle;

  /// No description provided for @numeroNeedDate.
  ///
  /// In en, this message translates to:
  /// **'Enter a birth date to see the Lo Shu grid, the Mulank and Bhagyank pair and your personal cycles.'**
  String get numeroNeedDate;

  /// No description provided for @numeroNameLatinOnly.
  ///
  /// In en, this message translates to:
  /// **'Name numbers use the letters A to Z. Type the name in English letters to see them.'**
  String get numeroNameLatinOnly;

  /// No description provided for @numeroCompoundNone.
  ///
  /// In en, this message translates to:
  /// **'This total does not give a compound number between 10 and 52, so only the single digit is read.'**
  String get numeroCompoundNone;

  /// No description provided for @toolInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'About this tool'**
  String get toolInfoTooltip;

  /// No description provided for @toolInfoWhat.
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get toolInfoWhat;

  /// No description provided for @toolInfoWhy.
  ///
  /// In en, this message translates to:
  /// **'Why it is used'**
  String get toolInfoWhy;

  /// No description provided for @toolInfoHow.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get toolInfoHow;

  /// No description provided for @toolInfoScience.
  ///
  /// In en, this message translates to:
  /// **'Math and science'**
  String get toolInfoScience;

  /// No description provided for @toolInfoReferences.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get toolInfoReferences;

  /// No description provided for @kootaWhatItIs.
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get kootaWhatItIs;

  /// No description provided for @kootaYourResult.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get kootaYourResult;

  /// No description provided for @kootaExceptionsChecked.
  ///
  /// In en, this message translates to:
  /// **'Classical exceptions checked'**
  String get kootaExceptionsChecked;

  /// No description provided for @kootaApplies.
  ///
  /// In en, this message translates to:
  /// **'applies'**
  String get kootaApplies;

  /// No description provided for @kootaNotApplies.
  ///
  /// In en, this message translates to:
  /// **'does not apply'**
  String get kootaNotApplies;

  /// No description provided for @kootaTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any line to see what it is, your result and why.'**
  String get kootaTapHint;

  /// No description provided for @compConclusion.
  ///
  /// In en, this message translates to:
  /// **'What it means for you'**
  String get compConclusion;

  /// No description provided for @compAspectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Aspects in the composite chart'**
  String get compAspectsTitle;

  /// No description provided for @compSupportive.
  ///
  /// In en, this message translates to:
  /// **'supportive'**
  String get compSupportive;

  /// No description provided for @compChallenging.
  ///
  /// In en, this message translates to:
  /// **'challenging'**
  String get compChallenging;

  /// No description provided for @compNotCounted.
  ///
  /// In en, this message translates to:
  /// **'not counted'**
  String get compNotCounted;

  /// No description provided for @yogaWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What it is for'**
  String get yogaWhatFor;

  /// No description provided for @palmTraceButton.
  ///
  /// In en, this message translates to:
  /// **'Trace the lines on my photo'**
  String get palmTraceButton;

  /// No description provided for @palmTraceTitle.
  ///
  /// In en, this message translates to:
  /// **'Trace your palm lines'**
  String get palmTraceTitle;

  /// No description provided for @palmTapIndex.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 3: tap the base of your index finger (where it joins the palm).'**
  String get palmTapIndex;

  /// No description provided for @palmTapLittle.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 3: tap the base of your little finger.'**
  String get palmTapLittle;

  /// No description provided for @palmTapWrist.
  ///
  /// In en, this message translates to:
  /// **'Step 3 of 3: tap the middle of your wrist.'**
  String get palmTapWrist;

  /// Instruction to trace one palm line; {line} is the line's name.
  ///
  /// In en, this message translates to:
  /// **'Trace your {line} with one finger over the photo. The dotted line shows where it usually runs; follow your own line. Lift your finger where the line breaks.'**
  String palmTraceLine(String line);

  /// No description provided for @palmUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get palmUndo;

  /// No description provided for @palmCantSee.
  ///
  /// In en, this message translates to:
  /// **'I can\'t see this line'**
  String get palmCantSee;

  /// No description provided for @palmUseTracing.
  ///
  /// In en, this message translates to:
  /// **'Use my tracing'**
  String get palmUseTracing;

  /// No description provided for @palmTraceNote.
  ///
  /// In en, this message translates to:
  /// **'Drishti suggests the hand points and lines it finds in your photo. They can be wrong, so check each one and redraw any that does not match. The photo stays on your phone. Palmistry is a symbolic tradition, not a prediction.'**
  String get palmTraceNote;

  /// No description provided for @palmSuggested.
  ///
  /// In en, this message translates to:
  /// **'Drishti thinks it is this, from your photo. If you think it is wrong, please choose another option.'**
  String get palmSuggested;

  /// No description provided for @palmDetecting.
  ///
  /// In en, this message translates to:
  /// **'Looking for your hand and palm lines in the photo…'**
  String get palmDetecting;

  /// No description provided for @palmHandNotFound.
  ///
  /// In en, this message translates to:
  /// **'Could not find a hand in this photo. Tap the three points yourself, or use a clear photo of an open palm in good light.'**
  String get palmHandNotFound;

  /// A palm line found automatically; {line} is its name.
  ///
  /// In en, this message translates to:
  /// **'Drishti found your {line} (shown in colour). Check that it follows the crease in your photo. If it does not, tap Undo or simply draw over it.'**
  String palmAutoLine(String line);

  /// A palm line not found automatically; {line} is its name.
  ///
  /// In en, this message translates to:
  /// **'Drishti could not find your {line} clearly. Trace it with one finger, or tap “I can\'t see this line”.'**
  String palmAutoMissing(String line);

  /// No description provided for @childrenTitle.
  ///
  /// In en, this message translates to:
  /// **'Children (Santana)'**
  String get childrenTitle;

  /// No description provided for @childrenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signs and timing for children, for one person or a couple'**
  String get childrenSubtitle;

  /// No description provided for @childrenIntro.
  ///
  /// In en, this message translates to:
  /// **'A traditional Vedic reading of children: the 5th house, Jupiter, the Saptamsha (D7) and the dasha periods. For a couple it adds the classical Beeja and Kshetra Sphuta.'**
  String get childrenIntro;

  /// No description provided for @childrenOne.
  ///
  /// In en, this message translates to:
  /// **'One person'**
  String get childrenOne;

  /// No description provided for @childrenCouple.
  ///
  /// In en, this message translates to:
  /// **'Couple'**
  String get childrenCouple;

  /// No description provided for @childrenPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get childrenPerson;

  /// No description provided for @childrenFather.
  ///
  /// In en, this message translates to:
  /// **'Father-to-be'**
  String get childrenFather;

  /// No description provided for @childrenMother.
  ///
  /// In en, this message translates to:
  /// **'Mother-to-be'**
  String get childrenMother;

  /// No description provided for @childrenNeedProfiles.
  ///
  /// In en, this message translates to:
  /// **'Add a profile with a birth date first.'**
  String get childrenNeedProfiles;

  /// No description provided for @childrenNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Add a second profile to read a couple.'**
  String get childrenNeedTwo;

  /// No description provided for @childrenAdultsOnly.
  ///
  /// In en, this message translates to:
  /// **'This reading is available for adults only.'**
  String get childrenAdultsOnly;

  /// No description provided for @childrenWindows.
  ///
  /// In en, this message translates to:
  /// **'Periods the method marks for children'**
  String get childrenWindows;

  /// No description provided for @childrenSharedWindows.
  ///
  /// In en, this message translates to:
  /// **'Periods marked for both of you'**
  String get childrenSharedWindows;

  /// No description provided for @childrenApproxNote.
  ///
  /// In en, this message translates to:
  /// **'Without a birth time, houses are counted from the Moon sign and the Moon\'s position is approximate.'**
  String get childrenApproxNote;

  /// No description provided for @childrenTradTitle.
  ///
  /// In en, this message translates to:
  /// **'Boy or girl? What the old texts say'**
  String get childrenTradTitle;

  /// No description provided for @childrenTradSubtitle.
  ///
  /// In en, this message translates to:
  /// **'History and science, with no prediction'**
  String get childrenTradSubtitle;

  /// No description provided for @matchAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Overall advice'**
  String get matchAdviceTitle;

  /// No description provided for @matchAdviceStrengths.
  ///
  /// In en, this message translates to:
  /// **'What is strong'**
  String get matchAdviceStrengths;

  /// No description provided for @matchAdviceCautions.
  ///
  /// In en, this message translates to:
  /// **'What needs care'**
  String get matchAdviceCautions;

  /// No description provided for @matchAdviceSteps.
  ///
  /// In en, this message translates to:
  /// **'What you can do'**
  String get matchAdviceSteps;

  /// No description provided for @matchAdviceRemedies.
  ///
  /// In en, this message translates to:
  /// **'Traditional remedies (optional)'**
  String get matchAdviceRemedies;

  /// No description provided for @exitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit the app?'**
  String get exitTitle;

  /// No description provided for @exitBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close the app?'**
  String get exitBody;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitConfirm;

  /// No description provided for @palmReviewFound.
  ///
  /// In en, this message translates to:
  /// **'Drishti found these lines in your photo, each in its own colour. Check that each one follows a crease on your palm. If one is wrong, tap Fix a line and draw it.'**
  String get palmReviewFound;

  /// No description provided for @palmReviewMissing.
  ///
  /// In en, this message translates to:
  /// **'Not found: {lines}. You can draw them with Fix a line, or answer those questions yourself next.'**
  String palmReviewMissing(String lines);

  /// No description provided for @palmLooksRight.
  ///
  /// In en, this message translates to:
  /// **'Looks right'**
  String get palmLooksRight;

  /// No description provided for @palmFixLine.
  ///
  /// In en, this message translates to:
  /// **'Fix a line'**
  String get palmFixLine;

  /// No description provided for @palmDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get palmDone;

  /// No description provided for @palmFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'From your photo'**
  String get palmFromPhoto;

  /// No description provided for @palmChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get palmChange;

  /// No description provided for @palmEnhance.
  ///
  /// In en, this message translates to:
  /// **'Make lines clearer'**
  String get palmEnhance;

  /// No description provided for @palmZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch with two fingers to zoom. Tap the contrast button at the top to make fine lines easier to see.'**
  String get palmZoomHint;

  /// No description provided for @palmResetZoom.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get palmResetZoom;

  /// No description provided for @adPrivacyChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacyChoices;

  /// No description provided for @adPrivacyChoicesInfo.
  ///
  /// In en, this message translates to:
  /// **'Review or change your consent for personalised ads.'**
  String get adPrivacyChoicesInfo;

  /// No description provided for @selectProfile.
  ///
  /// In en, this message translates to:
  /// **'Select profile'**
  String get selectProfile;

  /// No description provided for @selectProfileInfo.
  ///
  /// In en, this message translates to:
  /// **'Today, numerology, remedies, tarot and the AI guide all follow the selected profile.'**
  String get selectProfileInfo;

  /// No description provided for @selectedProfile.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedProfile;

  /// No description provided for @manageProfiles.
  ///
  /// In en, this message translates to:
  /// **'Manage profiles'**
  String get manageProfiles;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'A new version of Drishti is ready.'**
  String get updateReady;

  /// No description provided for @updateRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get updateRestart;

  /// No description provided for @helpImprove.
  ///
  /// In en, this message translates to:
  /// **'Help improve Drishti'**
  String get helpImprove;

  /// No description provided for @helpImproveInfo.
  ///
  /// In en, this message translates to:
  /// **'Send anonymous crash reports and, for adults, usage statistics. Names, birth details, charts and readings are never sent.'**
  String get helpImproveInfo;

  /// Settings entry and page title for optional alerts about eclipses, vrats, planets and dasha
  ///
  /// In en, this message translates to:
  /// **'Sky alerts'**
  String get skyAlerts;

  /// Subtitle of the Sky alerts settings entry: how many alerts are on
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All off} =1{1 on} other{{count} on}}'**
  String skyAlertsCount(int count);

  /// No description provided for @skyAlertsIntro.
  ///
  /// In en, this message translates to:
  /// **'Each alert is off until you turn it on. Times are calculated on this phone for your Panchang place, {place}.'**
  String skyAlertsIntro(String place);

  /// Section header: eclipses and planet movements
  ///
  /// In en, this message translates to:
  /// **'In the sky'**
  String get skyAlertsSky;

  /// Section header: fasting days
  ///
  /// In en, this message translates to:
  /// **'Vrats'**
  String get skyAlertsVrats;

  /// Section header: alerts for the selected profile
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String skyAlertsFor(String name);

  /// No description provided for @skyAlertsNoProfile.
  ///
  /// In en, this message translates to:
  /// **'Add a profile with a birth date to use these alerts.'**
  String get skyAlertsNoProfile;

  /// No description provided for @skyAlertsNoBirthDate.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s profile has no birth date, so these alerts cannot be worked out.'**
  String skyAlertsNoBirthDate(String name);

  /// No description provided for @alertEclipses.
  ///
  /// In en, this message translates to:
  /// **'Eclipses'**
  String get alertEclipses;

  /// No description provided for @alertEclipsesDesc.
  ///
  /// In en, this message translates to:
  /// **'Solar and lunar eclipses, the evening before, and whether you can see them from your Panchang place.'**
  String get alertEclipsesDesc;

  /// No description provided for @alertTransits.
  ///
  /// In en, this message translates to:
  /// **'Sign changes and retrogrades'**
  String get alertTransits;

  /// No description provided for @alertTransitsDesc.
  ///
  /// In en, this message translates to:
  /// **'On the day a chosen planet changes sign or turns retrograde or direct.'**
  String get alertTransitsDesc;

  /// No description provided for @alertPlanets.
  ///
  /// In en, this message translates to:
  /// **'Planets'**
  String get alertPlanets;

  /// No description provided for @alertPlanetsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended: Mars and the slow planets'**
  String get alertPlanetsRecommended;

  /// No description provided for @alertPlanetsReset.
  ///
  /// In en, this message translates to:
  /// **'Use recommended'**
  String get alertPlanetsReset;

  /// No description provided for @alertEkadashi.
  ///
  /// In en, this message translates to:
  /// **'Ekadashi'**
  String get alertEkadashi;

  /// No description provided for @alertEkadashiDesc.
  ///
  /// In en, this message translates to:
  /// **'The evening before each Ekadashi.'**
  String get alertEkadashiDesc;

  /// No description provided for @alertPradosh.
  ///
  /// In en, this message translates to:
  /// **'Pradosh vrat'**
  String get alertPradosh;

  /// No description provided for @alertPradoshDesc.
  ///
  /// In en, this message translates to:
  /// **'The evening before each Pradosh vrat.'**
  String get alertPradoshDesc;

  /// No description provided for @alertDasha.
  ///
  /// In en, this message translates to:
  /// **'Dasha changes'**
  String get alertDasha;

  /// No description provided for @alertDashaDesc.
  ///
  /// In en, this message translates to:
  /// **'When a new Vimshottari mahadasha or antardasha begins.'**
  String get alertDashaDesc;

  /// No description provided for @alertSadeSati.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati'**
  String get alertSadeSati;

  /// No description provided for @alertSadeSatiDesc.
  ///
  /// In en, this message translates to:
  /// **'When Sade Sati begins, changes phase or ends.'**
  String get alertSadeSatiDesc;

  /// No description provided for @alertZodiacSidereal.
  ///
  /// In en, this message translates to:
  /// **'sidereal zodiac, {ayanamsa} ayanamsa'**
  String alertZodiacSidereal(String ayanamsa);

  /// No description provided for @alertZodiacTropical.
  ///
  /// In en, this message translates to:
  /// **'tropical zodiac'**
  String get alertZodiacTropical;

  /// No description provided for @alertTransitSource.
  ///
  /// In en, this message translates to:
  /// **'Exact time {time}, calculated on this phone with Drishti\'s built-in astronomy engine ({zodiac}).'**
  String alertTransitSource(String time, String zodiac);

  /// No description provided for @alertSolarEclipse.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, total{Total solar eclipse} annular{Annular solar eclipse} hybrid{Hybrid solar eclipse} other{Partial solar eclipse}}'**
  String alertSolarEclipse(String kind);

  /// No description provided for @alertLunarEclipse.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, total{Total lunar eclipse} penumbral{Penumbral lunar eclipse} other{Partial lunar eclipse}}'**
  String alertLunarEclipse(String kind);

  /// No description provided for @alertEclipseTitle.
  ///
  /// In en, this message translates to:
  /// **'{eclipse} tomorrow'**
  String alertEclipseTitle(String eclipse);

  /// No description provided for @alertEclipseSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen from {place} as {kind, select, total{a total eclipse} annular{an annular eclipse} penumbral{a penumbral eclipse} other{a partial eclipse}}: {start} to {end}, greatest at {max}.'**
  String alertEclipseSeen(
    String place,
    String kind,
    String start,
    String end,
    String max,
  );

  /// No description provided for @alertEclipseNotSeen.
  ///
  /// In en, this message translates to:
  /// **'Not visible from {place}. Greatest eclipse worldwide at {time}.'**
  String alertEclipseNotSeen(String place, String time);

  /// No description provided for @alertPenumbralNote.
  ///
  /// In en, this message translates to:
  /// **'In a penumbral eclipse the Moon dims only slightly, which can be hard to notice.'**
  String get alertPenumbralNote;

  /// No description provided for @alertEclipseSource.
  ///
  /// In en, this message translates to:
  /// **'Times are in your time zone, calculated on this phone with Drishti\'s built-in astronomy engine.'**
  String get alertEclipseSource;

  /// No description provided for @alertVratTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}'**
  String alertVratTitle(String name);

  /// No description provided for @alertEkadashiBody.
  ///
  /// In en, this message translates to:
  /// **'Date from this app\'s Panchang for {place}: Ekadashi tithi at sunrise (Smarta rule). Some Vaishnava calendars keep it a day later.'**
  String alertEkadashiBody(String place);

  /// No description provided for @alertPradoshBody.
  ///
  /// In en, this message translates to:
  /// **'Date from this app\'s Panchang for {place}: the day Trayodashi tithi falls in the evening twilight (pradosh kaal).'**
  String alertPradoshBody(String place);

  /// No description provided for @alertDashaTitle.
  ///
  /// In en, this message translates to:
  /// **'New dasha period'**
  String get alertDashaTitle;

  /// No description provided for @alertMahadashaBody.
  ///
  /// In en, this message translates to:
  /// **'{name}: {planet} mahadasha begins today.'**
  String alertMahadashaBody(String name, String planet);

  /// No description provided for @alertAntardashaBody.
  ///
  /// In en, this message translates to:
  /// **'{name}: {antar} antardasha begins today, within the {maha} mahadasha.'**
  String alertAntardashaBody(String name, String maha, String antar);

  /// No description provided for @alertDashaSource.
  ///
  /// In en, this message translates to:
  /// **'Vimshottari dasha from the Moon at birth, calculated on this phone. If the birth time is off, this date moves too.'**
  String get alertDashaSource;

  /// No description provided for @alertSadeSatiTitle.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati'**
  String get alertSadeSatiTitle;

  /// No description provided for @alertSadeSatiPhase.
  ///
  /// In en, this message translates to:
  /// **'{name}: Saturn enters {sign}. By this calculation, phase {phase} of 3 of Sade Sati begins today.'**
  String alertSadeSatiPhase(String name, String sign, int phase);

  /// No description provided for @alertSadeSatiEnd.
  ///
  /// In en, this message translates to:
  /// **'{name}: Saturn enters {sign} and leaves the three Sade Sati signs. By this calculation, Sade Sati is not running from today.'**
  String alertSadeSatiEnd(String name, String sign);

  /// No description provided for @alertSadeSatiSource.
  ///
  /// In en, this message translates to:
  /// **'Saturn\'s sign (sidereal, {ayanamsa}) counted from the birth Moon\'s sign, calculated on this phone.'**
  String alertSadeSatiSource(String ayanamsa);

  /// Month-grid Hindu calendar screen title
  ///
  /// In en, this message translates to:
  /// **'Hindu calendar'**
  String get calTitle;

  /// More screen entry subtitle for the Hindu calendar
  ///
  /// In en, this message translates to:
  /// **'Month view with tithi, nakshatra, festivals and vrats'**
  String get calSubtitle;

  /// Choice between Amanta and Purnimanta months
  ///
  /// In en, this message translates to:
  /// **'Lunar month system'**
  String get calMonthSystem;

  /// Subtitle of the month system picker
  ///
  /// In en, this message translates to:
  /// **'Festival dates are the same in both systems. Only the month name of the dark fortnight (Krishna paksha) differs.'**
  String get calMonthSystemNote;

  /// Explanation of the Amanta month system
  ///
  /// In en, this message translates to:
  /// **'The month ends on the new moon (Amavasya). Usual in Gujarat, Maharashtra, Goa, Karnataka, Andhra Pradesh, Telangana, and for the lunar months in Tamil Nadu, Kerala, Bengal and Assam.'**
  String get calAmantaInfo;

  /// Explanation of the Purnimanta month system
  ///
  /// In en, this message translates to:
  /// **'The month ends on the full moon (Purnima). Usual in North India (Uttar Pradesh, Bihar, Madhya Pradesh, Rajasthan, Delhi, Punjab, Haryana, Himachal, Uttarakhand, Jharkhand, Chhattisgarh), Odisha and Nepal.'**
  String get calPurnimantaInfo;

  /// One- or two-letter abbreviation of Shukla paksha, shown before the tithi in a small calendar cell
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get calShuklaShort;

  /// One- or two-letter abbreviation of Krishna paksha, shown before the tithi in a small calendar cell
  ///
  /// In en, this message translates to:
  /// **'K'**
  String get calKrishnaShort;

  /// Shown while a calendar month is computed
  ///
  /// In en, this message translates to:
  /// **'Calculating the month…'**
  String get calLoading;

  /// Button that jumps to the current month
  ///
  /// In en, this message translates to:
  /// **'Go to today'**
  String get calToday;

  /// Calendar legend
  ///
  /// In en, this message translates to:
  /// **'Festival'**
  String get calMarkFestival;

  /// Calendar legend
  ///
  /// In en, this message translates to:
  /// **'Ekadashi'**
  String get calMarkEkadashi;

  /// Calendar legend
  ///
  /// In en, this message translates to:
  /// **'Pradosh'**
  String get calMarkPradosh;

  /// Calendar legend: full moon
  ///
  /// In en, this message translates to:
  /// **'Purnima'**
  String get calMarkPurnima;

  /// Calendar legend: new moon
  ///
  /// In en, this message translates to:
  /// **'Amavasya'**
  String get calMarkAmavasya;

  /// Calendar legend
  ///
  /// In en, this message translates to:
  /// **'Sankranti'**
  String get calMarkSankranti;

  /// Calendar legend
  ///
  /// In en, this message translates to:
  /// **'Eclipse'**
  String get calMarkEclipse;

  /// Calendar legend: other fasting days such as Sankashti Chaturthi
  ///
  /// In en, this message translates to:
  /// **'Other vrat'**
  String get calMarkVrat;

  /// Heading of the list under the calendar grid
  ///
  /// In en, this message translates to:
  /// **'Festivals and vrats this month'**
  String get calThisMonth;

  /// Heading of the festival list on the day view opened from the calendar
  ///
  /// In en, this message translates to:
  /// **'Festivals and vrats'**
  String get calThisDay;

  /// Hint under the calendar grid
  ///
  /// In en, this message translates to:
  /// **'Each day shows the tithi and nakshatra at local sunrise. Tap a day for its full Panchang.'**
  String get calCellHint;

  /// Panchang screen: section with Panchaka, Ganda Moola and special yogas such as Sarvartha Siddhi
  ///
  /// In en, this message translates to:
  /// **'Special yogas and cautions'**
  String get peSectionTitle;

  /// Shown in the special yogas section when nothing applies on this day
  ///
  /// In en, this message translates to:
  /// **'None today.'**
  String get peNone;

  /// A time range
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String peFromTo(String start, String end);

  /// A yoga lasting the whole Hindu day
  ///
  /// In en, this message translates to:
  /// **'Whole day (sunrise to sunrise)'**
  String get peWholeDay;

  /// Panchaka (Panchak): Moon in Dhanishta 3rd pada to Revati
  ///
  /// In en, this message translates to:
  /// **'Panchaka'**
  String get pePanchaka;

  /// Panchaka starting on a Sunday
  ///
  /// In en, this message translates to:
  /// **'Roga Panchaka'**
  String get pePanchakaRoga;

  /// Panchaka starting on a Monday
  ///
  /// In en, this message translates to:
  /// **'Raja Panchaka'**
  String get pePanchakaRaja;

  /// Panchaka starting on a Tuesday
  ///
  /// In en, this message translates to:
  /// **'Agni Panchaka'**
  String get pePanchakaAgni;

  /// Panchaka starting on a Friday
  ///
  /// In en, this message translates to:
  /// **'Chora Panchaka'**
  String get pePanchakaChora;

  /// Panchaka starting on a Saturday
  ///
  /// In en, this message translates to:
  /// **'Mrityu Panchaka'**
  String get pePanchakaMrityu;

  /// Explanation of Panchaka
  ///
  /// In en, this message translates to:
  /// **'Panchaka (Panchak) is the time, about five days each month, when the Moon passes through the last half of Dhanishta, Shatabhisha, Purva Bhadrapada, Uttara Bhadrapada and Revati. Tradition avoids a few tasks then, such as gathering firewood, building a roof, buying a bed or travelling south. It is named by the weekday it starts on: Sunday Roga, Monday Raja, Tuesday Agni, Friday Chora, Saturday Mrityu; one that starts on Wednesday or Thursday has no special name and is treated as milder. The times shown are for the whole period.'**
  String get pePanchakaInfo;

  /// Ganda Moola nakshatras
  ///
  /// In en, this message translates to:
  /// **'Ganda Moola'**
  String get peGandaMoola;

  /// Explanation of Ganda Moola
  ///
  /// In en, this message translates to:
  /// **'Ganda Moola are the six nakshatras at the junctions of water and fire signs: Ashwini, Ashlesha, Magha, Jyeshtha, Mula and Revati. Tradition mainly uses it for births: a child born then is often given a simple shanti puja, usually on the 27th day when the Moon returns to the same nakshatra. It says nothing about the child\'s character or future; it is a ritual custom.'**
  String get peGandaMoolaInfo;

  /// A weekday + nakshatra yoga
  ///
  /// In en, this message translates to:
  /// **'Sarvartha Siddhi Yoga'**
  String get peSarvarthaSiddhi;

  /// Explanation of Sarvartha Siddhi yoga
  ///
  /// In en, this message translates to:
  /// **'Sarvartha Siddhi (\'success in all aims\') is formed when certain nakshatras fall on certain weekdays, for example Pushya or Hasta on Sunday, Rohini or Shravana on Monday. Panchangs list it as a good time to start things. Table: Muhurta Chintamani.'**
  String get peSarvarthaInfo;

  /// A weekday + nakshatra yoga
  ///
  /// In en, this message translates to:
  /// **'Amrita Siddhi Yoga'**
  String get peAmritaSiddhi;

  /// Explanation of Amrita Siddhi yoga
  ///
  /// In en, this message translates to:
  /// **'Amrita Siddhi is one nakshatra per weekday: Hasta on Sunday, Mrigashira on Monday, Ashwini on Tuesday, Anuradha on Wednesday, Pushya on Thursday, Revati on Friday and Rohini on Saturday. Muhurta Chintamani adds that on one tithi for each weekday it becomes a Visha (poison) yoga instead; the app notes that when it happens, while popular panchangs often still list the yoga.'**
  String get peAmritaInfo;

  /// Amrita Siddhi overlapping its cancelling tithi
  ///
  /// In en, this message translates to:
  /// **'Overlaps {tithi}: Muhurta Chintamani calls this combination a Visha yoga.'**
  String peVishaNote(String tithi);

  /// Sunday + Pushya nakshatra
  ///
  /// In en, this message translates to:
  /// **'Ravi Pushya Yoga'**
  String get peRaviPushya;

  /// Thursday + Pushya nakshatra
  ///
  /// In en, this message translates to:
  /// **'Guru Pushya Yoga'**
  String get peGuruPushya;

  /// Explanation of Ravi/Guru Pushya
  ///
  /// In en, this message translates to:
  /// **'When the Moon is in Pushya on a Sunday (Ravi Pushya) or a Thursday (Guru Pushya). Pushya is called the most favourable nakshatra, and these days are popular for buying gold, starting studies or new work.'**
  String get pePushyaInfo;

  /// Weekday + tithi + nakshatra yoga, 'doubling'
  ///
  /// In en, this message translates to:
  /// **'Dwipushkara Yoga'**
  String get peDwipushkara;

  /// Weekday + tithi + nakshatra yoga, 'tripling'
  ///
  /// In en, this message translates to:
  /// **'Tripushkara Yoga'**
  String get peTripushkara;

  /// Explanation of Dwipushkara and Tripushkara
  ///
  /// In en, this message translates to:
  /// **'Dwipushkara and Tripushkara need three things together: Sunday, Tuesday or Saturday; a Bhadra tithi (Dwitiya, Saptami or Dwadashi); and a particular nakshatra (Mrigashira, Chitra or Dhanishta for Dwipushkara; Krittika, Punarvasu, Uttara Phalguni, Vishakha, Uttara Ashadha or Purva Bhadrapada for Tripushkara). Tradition says what is done then repeats two or three times, so it is favoured for buying and investing and avoided for losses, loans or funerals.'**
  String get pePushkaraInfo;

  /// Table of ascendant signs through the day
  ///
  /// In en, this message translates to:
  /// **'Udaya Lagna (rising sign)'**
  String get peUdayaLagna;

  /// Explanation of the Udaya Lagna table
  ///
  /// In en, this message translates to:
  /// **'The sidereal zodiac sign rising on the eastern horizon at your Panchang place, from sunrise to the next sunrise. Each sign rises for roughly one and a half to three hours, depending on the sign and your latitude. Muhurtas are often chosen in a fixed (sthira) or favourable lagna. The current one is shown in bold.'**
  String get peLagnaInfo;

  /// Label of the choice between Ashtakoot and 10 Porutham on the Match tab
  ///
  /// In en, this message translates to:
  /// **'Matching method'**
  String get poruMethod;

  /// No description provided for @poruMethodAshtakoot.
  ///
  /// In en, this message translates to:
  /// **'Ashtakoot (Guna Milan)'**
  String get poruMethodAshtakoot;

  /// No description provided for @poruMethodAshtakootDesc.
  ///
  /// In en, this message translates to:
  /// **'The 36-point method popular in North India: eight kootas from both Moon signs and birth stars.'**
  String get poruMethodAshtakootDesc;

  /// No description provided for @poruMethodPorutham.
  ///
  /// In en, this message translates to:
  /// **'10 Porutham'**
  String get poruMethodPorutham;

  /// No description provided for @poruMethodPoruthamDesc.
  ///
  /// In en, this message translates to:
  /// **'The South Indian method: ten agreements (poruthams), counted from the bride\'s birth star to the groom\'s.'**
  String get poruMethodPoruthamDesc;

  /// No description provided for @poruScore.
  ///
  /// In en, this message translates to:
  /// **'{score} of 10 poruthams agree'**
  String poruScore(String score);

  /// No description provided for @poruPartialNote.
  ///
  /// In en, this message translates to:
  /// **'A partial agreement counts as half.'**
  String get poruPartialNote;

  /// No description provided for @poruKeyOk.
  ///
  /// In en, this message translates to:
  /// **'Rajju and Vedha both agree. Tradition treats these two as the important ones.'**
  String get poruKeyOk;

  /// No description provided for @poruKeyFail.
  ///
  /// In en, this message translates to:
  /// **'Tradition treats Rajju and Vedha as the important ones, and here {which, select, rajju{Rajju does not agree} vedha{Vedha does not agree} other{neither of them agrees}}. Families often look at the classical exceptions and the whole chart; it is one traditional factor, not a verdict on the relationship.'**
  String poruKeyFail(String which);

  /// No description provided for @poruTen.
  ///
  /// In en, this message translates to:
  /// **'The ten poruthams'**
  String get poruTen;

  /// No description provided for @poruTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a porutham to see what it is about and the exceptions the texts allow.'**
  String get poruTapHint;

  /// No description provided for @poruLevelMatch.
  ///
  /// In en, this message translates to:
  /// **'Agrees'**
  String get poruLevelMatch;

  /// No description provided for @poruLevelPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly'**
  String get poruLevelPartial;

  /// No description provided for @poruLevelNone.
  ///
  /// In en, this message translates to:
  /// **'Does not agree'**
  String get poruLevelNone;

  /// Small tag on Rajju and Vedha, the two poruthams tradition weighs most
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get poruKeyTag;

  /// No description provided for @poruNameDina.
  ///
  /// In en, this message translates to:
  /// **'Dina'**
  String get poruNameDina;

  /// No description provided for @poruNameGana.
  ///
  /// In en, this message translates to:
  /// **'Gana'**
  String get poruNameGana;

  /// No description provided for @poruNameMahendra.
  ///
  /// In en, this message translates to:
  /// **'Mahendra'**
  String get poruNameMahendra;

  /// No description provided for @poruNameStree.
  ///
  /// In en, this message translates to:
  /// **'Stree Deergha'**
  String get poruNameStree;

  /// No description provided for @poruNameYoni.
  ///
  /// In en, this message translates to:
  /// **'Yoni'**
  String get poruNameYoni;

  /// No description provided for @poruNameRasi.
  ///
  /// In en, this message translates to:
  /// **'Rasi'**
  String get poruNameRasi;

  /// No description provided for @poruNameRasiAdhipati.
  ///
  /// In en, this message translates to:
  /// **'Rasi Adhipati'**
  String get poruNameRasiAdhipati;

  /// No description provided for @poruNameVasya.
  ///
  /// In en, this message translates to:
  /// **'Vasya'**
  String get poruNameVasya;

  /// No description provided for @poruNameRajju.
  ///
  /// In en, this message translates to:
  /// **'Rajju'**
  String get poruNameRajju;

  /// No description provided for @poruNameVedha.
  ///
  /// In en, this message translates to:
  /// **'Vedha'**
  String get poruNameVedha;

  /// No description provided for @poruAboutDina.
  ///
  /// In en, this message translates to:
  /// **'Health and day-to-day harmony, from the count between the two birth stars.'**
  String get poruAboutDina;

  /// No description provided for @poruAboutGana.
  ///
  /// In en, this message translates to:
  /// **'Temperament: Deva (gentle), Manushya (human) or Rakshasa (fierce) by birth star.'**
  String get poruAboutGana;

  /// No description provided for @poruAboutMahendra.
  ///
  /// In en, this message translates to:
  /// **'Prosperity and children, from the count between the birth stars.'**
  String get poruAboutMahendra;

  /// No description provided for @poruAboutStree.
  ///
  /// In en, this message translates to:
  /// **'The bride\'s wellbeing over a long married life, in the texts.'**
  String get poruAboutStree;

  /// No description provided for @poruAboutYoni.
  ///
  /// In en, this message translates to:
  /// **'Physical compatibility, from the animal (yoni) of each birth star.'**
  String get poruAboutYoni;

  /// No description provided for @poruAboutRasi.
  ///
  /// In en, this message translates to:
  /// **'Growth of the family, from the distance between the two Moon signs.'**
  String get poruAboutRasi;

  /// No description provided for @poruAboutRasiAdhipati.
  ///
  /// In en, this message translates to:
  /// **'Friendship between the planets that rule the two Moon signs.'**
  String get poruAboutRasiAdhipati;

  /// No description provided for @poruAboutVasya.
  ///
  /// In en, this message translates to:
  /// **'Mutual attraction, from a classical table of Moon signs.'**
  String get poruAboutVasya;

  /// No description provided for @poruAboutRajju.
  ///
  /// In en, this message translates to:
  /// **'The texts tie Rajju to a long life together. The 27 stars fall in five groups (feet, waist, navel, neck, head); both stars in one group is Rajju dosha.'**
  String get poruAboutRajju;

  /// No description provided for @poruAboutVedha.
  ///
  /// In en, this message translates to:
  /// **'Some pairs of stars \'pierce\' (afflict) each other. Having such a pair is Vedha dosha.'**
  String get poruAboutVedha;

  /// No description provided for @poruDinaGood.
  ///
  /// In en, this message translates to:
  /// **'The groom\'s star is number {n} counted from the bride\'s, a count that agrees.'**
  String poruDinaGood(String n);

  /// No description provided for @poruDinaBad.
  ///
  /// In en, this message translates to:
  /// **'The groom\'s star is number {n} counted from the bride\'s, a count that does not agree.'**
  String poruDinaBad(String n);

  /// No description provided for @poruDinaSameGood.
  ///
  /// In en, this message translates to:
  /// **'Both have the same birth star ({star}); for this star the texts accept it.'**
  String poruDinaSameGood(String star);

  /// No description provided for @poruDinaSamePartial.
  ///
  /// In en, this message translates to:
  /// **'Both have the same birth star ({star}); the texts accept it only as a second choice.'**
  String poruDinaSamePartial(String star);

  /// No description provided for @poruDinaSameBad.
  ///
  /// In en, this message translates to:
  /// **'Both have the same birth star ({star}); for this star the texts do not accept it.'**
  String poruDinaSameBad(String star);

  /// No description provided for @poruGanaSame.
  ///
  /// In en, this message translates to:
  /// **'Both are of {gana} gana.'**
  String poruGanaSame(String gana);

  /// No description provided for @poruGanaBothRakshasa.
  ///
  /// In en, this message translates to:
  /// **'Both are of Rakshasa gana. Texts differ on this pair, so it counts as partial.'**
  String get poruGanaBothRakshasa;

  /// No description provided for @poruGanaDevaManushya.
  ///
  /// In en, this message translates to:
  /// **'Bride {bride}, groom {groom}: Deva with Manushya is accepted as a second choice.'**
  String poruGanaDevaManushya(String bride, String groom);

  /// No description provided for @poruGanaRakshasa.
  ///
  /// In en, this message translates to:
  /// **'Bride {bride}, groom {groom}: Rakshasa with another gana does not agree.'**
  String poruGanaRakshasa(String bride, String groom);

  /// No description provided for @poruMahendraGood.
  ///
  /// In en, this message translates to:
  /// **'Count {n} is one of 4, 7, 10, 13, 16, 19, 22 and 25.'**
  String poruMahendraGood(String n);

  /// No description provided for @poruMahendraBad.
  ///
  /// In en, this message translates to:
  /// **'Count {n} is not one of 4, 7, 10, 13, 16, 19, 22 and 25.'**
  String poruMahendraBad(String n);

  /// No description provided for @poruStreeGood.
  ///
  /// In en, this message translates to:
  /// **'Count {n} is more than 13.'**
  String poruStreeGood(String n);

  /// No description provided for @poruStreePartial.
  ///
  /// In en, this message translates to:
  /// **'Count {n} is between 10 and 13; some accept this as moderate.'**
  String poruStreePartial(String n);

  /// No description provided for @poruStreeBad.
  ///
  /// In en, this message translates to:
  /// **'Count {n} is 9 or less; the texts ask for more than 13.'**
  String poruStreeBad(String n);

  /// No description provided for @poruYoniSame.
  ///
  /// In en, this message translates to:
  /// **'Both have the {animal} yoni.'**
  String poruYoniSame(String animal);

  /// No description provided for @poruYoniOk.
  ///
  /// In en, this message translates to:
  /// **'{bride} (bride) and {groom} (groom) are not an enemy pair.'**
  String poruYoniOk(String bride, String groom);

  /// No description provided for @poruYoniEnemy.
  ///
  /// In en, this message translates to:
  /// **'{bride} (bride) and {groom} (groom) are an enemy pair.'**
  String poruYoniEnemy(String bride, String groom);

  /// No description provided for @poruRasiSame.
  ///
  /// In en, this message translates to:
  /// **'Both Moons are in {sign}.'**
  String poruRasiSame(String sign);

  /// No description provided for @poruRasiSeventh.
  ///
  /// In en, this message translates to:
  /// **'The two Moon signs face each other (7th), which agrees.'**
  String get poruRasiSeventh;

  /// No description provided for @poruRasiSeventhBad.
  ///
  /// In en, this message translates to:
  /// **'The Moon signs face each other (7th), but Cancer–Capricorn and Leo–Aquarius are the pairs where this does not agree.'**
  String get poruRasiSeventhBad;

  /// No description provided for @poruRasiGood.
  ///
  /// In en, this message translates to:
  /// **'Counted from the bride\'s Moon sign, the groom\'s is number {n}, which agrees.'**
  String poruRasiGood(String n);

  /// No description provided for @poruRasiPartial.
  ///
  /// In en, this message translates to:
  /// **'Counted from the bride\'s Moon sign, the groom\'s is number {n}. Counts below 6 are weak in the texts but often accepted.'**
  String poruRasiPartial(String n);

  /// No description provided for @poruRasiSixEight.
  ///
  /// In en, this message translates to:
  /// **'Counted from the bride\'s Moon sign, the groom\'s is number {n}: the 6/8 relation, which does not agree.'**
  String poruRasiSixEight(String n);

  /// No description provided for @poruRasiTwoTwelve.
  ///
  /// In en, this message translates to:
  /// **'Counted from the bride\'s Moon sign, the groom\'s is number {n}: the 2/12 relation, which does not agree.'**
  String poruRasiTwoTwelve(String n);

  /// No description provided for @poruLordSame.
  ///
  /// In en, this message translates to:
  /// **'Both Moon signs are ruled by {planet}.'**
  String poruLordSame(String planet);

  /// No description provided for @poruLordFriends.
  ///
  /// In en, this message translates to:
  /// **'{bride} (bride\'s lord) and {groom} (groom\'s lord) are friends.'**
  String poruLordFriends(String bride, String groom);

  /// No description provided for @poruLordNeutral.
  ///
  /// In en, this message translates to:
  /// **'{bride} (bride\'s lord) and {groom} (groom\'s lord) are not friends both ways, nor enemies.'**
  String poruLordNeutral(String bride, String groom);

  /// No description provided for @poruLordEnemies.
  ///
  /// In en, this message translates to:
  /// **'{bride} (bride\'s lord) and {groom} (groom\'s lord) are enemies.'**
  String poruLordEnemies(String bride, String groom);

  /// No description provided for @poruVasyaGood.
  ///
  /// In en, this message translates to:
  /// **'In the table, {groom} (groom) is vasya to {bride} (bride).'**
  String poruVasyaGood(String bride, String groom);

  /// No description provided for @poruVasyaReverse.
  ///
  /// In en, this message translates to:
  /// **'Only the reverse holds: {bride} (bride) is vasya to {groom} (groom). Some accept this.'**
  String poruVasyaReverse(String bride, String groom);

  /// No description provided for @poruVasyaNone.
  ///
  /// In en, this message translates to:
  /// **'{bride} (bride) and {groom} (groom) are not vasya to each other in the table.'**
  String poruVasyaNone(String bride, String groom);

  /// No description provided for @poruRajjuDifferent.
  ///
  /// In en, this message translates to:
  /// **'Different groups: bride {bride}, groom {groom}.'**
  String poruRajjuDifferent(String bride, String groom);

  /// No description provided for @poruRajjuSame.
  ///
  /// In en, this message translates to:
  /// **'Both stars are in the {rajju} group.'**
  String poruRajjuSame(String rajju);

  /// No description provided for @poruVedhaNone.
  ///
  /// In en, this message translates to:
  /// **'{bride} and {groom} are not a vedha pair.'**
  String poruVedhaNone(String bride, String groom);

  /// No description provided for @poruVedhaPair.
  ///
  /// In en, this message translates to:
  /// **'{bride} and {groom} are a vedha pair.'**
  String poruVedhaPair(String bride, String groom);

  /// No description provided for @poruRajju0.
  ///
  /// In en, this message translates to:
  /// **'Pada (feet)'**
  String get poruRajju0;

  /// No description provided for @poruRajju1.
  ///
  /// In en, this message translates to:
  /// **'Kati (waist)'**
  String get poruRajju1;

  /// No description provided for @poruRajju2.
  ///
  /// In en, this message translates to:
  /// **'Nabhi (navel)'**
  String get poruRajju2;

  /// No description provided for @poruRajju3.
  ///
  /// In en, this message translates to:
  /// **'Kantha (neck)'**
  String get poruRajju3;

  /// No description provided for @poruRajju4.
  ///
  /// In en, this message translates to:
  /// **'Siro (head)'**
  String get poruRajju4;

  /// No description provided for @poruExceptions.
  ///
  /// In en, this message translates to:
  /// **'Exceptions the classical texts allow'**
  String get poruExceptions;

  /// No description provided for @poruExcLordsFriendly.
  ///
  /// In en, this message translates to:
  /// **'The two Moon-sign lords are the same planet or friends'**
  String get poruExcLordsFriendly;

  /// No description provided for @poruExcStarCountOver14.
  ///
  /// In en, this message translates to:
  /// **'A Rakshasa bride and a Manushya groom whose star is more than 14 from hers'**
  String get poruExcStarCountOver14;

  /// No description provided for @poruExcSameSign.
  ///
  /// In en, this message translates to:
  /// **'Both Moons in the same sign, in different stars'**
  String get poruExcSameSign;

  /// No description provided for @poruExcNote.
  ///
  /// In en, this message translates to:
  /// **'Families and astrologers differ on whether an exception is enough, especially for Rajju.'**
  String get poruExcNote;

  /// No description provided for @poruNoExceptions.
  ///
  /// In en, this message translates to:
  /// **'The common tables list no exception for this one.'**
  String get poruNoExceptions;

  /// No description provided for @poruPapaTitle.
  ///
  /// In en, this message translates to:
  /// **'Papasamya (balance of malefics)'**
  String get poruPapaTitle;

  /// No description provided for @poruPapaIntro.
  ///
  /// In en, this message translates to:
  /// **'Counts Mars, Saturn, the Sun, Rahu and Ketu in the 1st, 2nd, 4th, 7th, 8th and 12th houses: 1 point from the Lagna, ½ from the Moon and ¼ from Venus. Almanacs weigh these in slightly different ways.'**
  String get poruPapaIntro;

  /// No description provided for @poruPapaPoints.
  ///
  /// In en, this message translates to:
  /// **'{value} points'**
  String poruPapaPoints(String value);

  /// No description provided for @poruPapaBalanced.
  ///
  /// In en, this message translates to:
  /// **'The groom\'s total is equal to or higher than the bride\'s, which the tradition calls balanced.'**
  String get poruPapaBalanced;

  /// No description provided for @poruPapaUnbalanced.
  ///
  /// In en, this message translates to:
  /// **'The bride\'s total is higher than the groom\'s. Tradition prefers the groom\'s to be equal or higher; astrologers weigh this together with the rest of both charts.'**
  String get poruPapaUnbalanced;

  /// No description provided for @poruPapaNoLagna.
  ///
  /// In en, this message translates to:
  /// **'A birth time is missing, so the Lagna is left out for both and only the Moon and Venus are counted.'**
  String get poruPapaNoLagna;

  /// No description provided for @poruPapaPoint.
  ///
  /// In en, this message translates to:
  /// **'{planet} in house {house} from the {from}'**
  String poruPapaPoint(String planet, String house, String from);

  /// No description provided for @poruFromLagna.
  ///
  /// In en, this message translates to:
  /// **'Lagna'**
  String get poruFromLagna;

  /// No description provided for @poruFromMoon.
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get poruFromMoon;

  /// No description provided for @poruFromVenus.
  ///
  /// In en, this message translates to:
  /// **'Venus'**
  String get poruFromVenus;

  /// No description provided for @poruSandhiTitle.
  ///
  /// In en, this message translates to:
  /// **'Dasha Sandhi'**
  String get poruSandhiTitle;

  /// No description provided for @poruSandhiIntro.
  ///
  /// In en, this message translates to:
  /// **'Checks whether both of you change Vimshottari Mahadasha within about a year of each other in the next 40 years.'**
  String get poruSandhiIntro;

  /// No description provided for @poruSandhiNone.
  ///
  /// In en, this message translates to:
  /// **'None of your Mahadasha changes fall within a year of each other.'**
  String get poruSandhiNone;

  /// No description provided for @poruSandhiFound.
  ///
  /// In en, this message translates to:
  /// **'These changes fall within a year of each other. Tradition notes such a shared junction as a time of change to plan for together; it is not a bar to marriage.'**
  String get poruSandhiFound;

  /// No description provided for @poruSandhiChange.
  ///
  /// In en, this message translates to:
  /// **'{name}: {from} to {to}, {date}'**
  String poruSandhiChange(String name, String from, String to, String date);

  /// No description provided for @poruSandhiNext.
  ///
  /// In en, this message translates to:
  /// **'Next Mahadasha change'**
  String get poruSandhiNext;

  /// No description provided for @poruChecksNote.
  ///
  /// In en, this message translates to:
  /// **'Both checks are shown as the tradition describes them, according to this calculation.'**
  String get poruChecksNote;

  /// No description provided for @poruDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Porutham is a traditional method, shown here as the texts describe it, according to this calculation. Rules differ between families and almanacs. It does not measure love, character or a future together.'**
  String get poruDisclaimer;

  /// Tooltip of the app-bar button that makes a PDF report of the chart and opens the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get reportSharePdf;

  /// Shown with a progress indicator while the PDF report is being made.
  ///
  /// In en, this message translates to:
  /// **'Making the report…'**
  String get reportMaking;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not make the report. Please try again.'**
  String get reportFailed;

  /// Title of the PDF report of a Vedic birth chart.
  ///
  /// In en, this message translates to:
  /// **'Kundli report'**
  String get reportKundliTitle;

  /// Title of the PDF report of a Western birth chart.
  ///
  /// In en, this message translates to:
  /// **'Birth chart report'**
  String get reportChartTitle;

  /// Title of the PDF report of a marriage match (Guna Milan) between two people.
  ///
  /// In en, this message translates to:
  /// **'Match report'**
  String get reportMatchTitle;

  /// Page header: the date the report was made.
  ///
  /// In en, this message translates to:
  /// **'Made on {date}'**
  String reportMadeOn(String date);

  /// Page number in the footer of each PDF page.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String reportPageOf(int page, int total);

  /// Footer line on every PDF page. Drishti is the app name; do not translate it.
  ///
  /// In en, this message translates to:
  /// **'Made with Drishti, free and open source'**
  String get reportTagline;

  /// The two people in a match report, in the footer.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String reportPair(String first, String second);

  /// No description provided for @reportPrivacy.
  ///
  /// In en, this message translates to:
  /// **'This report was made on the phone. The birth details were not sent anywhere.'**
  String get reportPrivacy;

  /// Table column: the zodiac sign of a planet.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get reportColSign;

  /// Table column: the planet's degree within its sign.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get reportColDegree;

  /// No description provided for @reportColNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get reportColNotes;

  /// Table column: start date of a period.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get reportColFrom;

  /// Table column: end date of a period.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get reportColTo;

  /// Table column: one of the eight parts (kootas) of Ashtakoot matching.
  ///
  /// In en, this message translates to:
  /// **'Koota'**
  String get reportColKoota;

  /// No description provided for @reportColPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get reportColPoints;

  /// Last row of the koota table: the total points.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get reportTotal;

  /// Table column: the angle between two planets (conjunction, trine, ...).
  ///
  /// In en, this message translates to:
  /// **'Aspect'**
  String get reportColAspect;

  /// Table column: how far an aspect is from exact, in degrees.
  ///
  /// In en, this message translates to:
  /// **'Orb'**
  String get reportColOrb;

  /// Heading of the table of the current and coming Mahadashas.
  ///
  /// In en, this message translates to:
  /// **'Main periods from now'**
  String get reportMainPeriods;

  /// Heading of the table of sub-periods within the Mahadasha running now.
  ///
  /// In en, this message translates to:
  /// **'Sub-periods (Antardasha) of the {name} Mahadasha'**
  String reportSubPeriodsOf(String name);

  /// No description provided for @reportAspectsHeading.
  ///
  /// In en, this message translates to:
  /// **'Aspects in the chart'**
  String get reportAspectsHeading;

  /// No description provided for @reportAspectsNote.
  ///
  /// In en, this message translates to:
  /// **'Major aspects only. Allowed orbs: 8° for conjunction and opposition, 7° for trine and square, 5° for sextile, and 2° more when the Sun or Moon is involved.'**
  String get reportAspectsNote;

  /// No description provided for @reportAspectConjunction.
  ///
  /// In en, this message translates to:
  /// **'Conjunction'**
  String get reportAspectConjunction;

  /// No description provided for @reportAspectSextile.
  ///
  /// In en, this message translates to:
  /// **'Sextile'**
  String get reportAspectSextile;

  /// No description provided for @reportAspectSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get reportAspectSquare;

  /// No description provided for @reportAspectTrine.
  ///
  /// In en, this message translates to:
  /// **'Trine'**
  String get reportAspectTrine;

  /// No description provided for @reportAspectOpposition.
  ///
  /// In en, this message translates to:
  /// **'Opposition'**
  String get reportAspectOpposition;

  /// No description provided for @reportHonestTitle.
  ///
  /// In en, this message translates to:
  /// **'What astrology can and cannot claim'**
  String get reportHonestTitle;

  /// No description provided for @reportHonestBody.
  ///
  /// In en, this message translates to:
  /// **'The planet positions in this report are real astronomy. They were calculated on the phone with Drishti\'s built-in astronomy engine, and anyone can check them against a published ephemeris.\n\nEverything else (yogas, doshas, dasha periods, match points and their meanings) is what the classical texts say, according to this calculation. Schools and almanacs differ in their rules, and careful scientific tests have not found that birth charts predict personality, events or the success of a marriage.\n\nRead this report as a traditional, symbolic map, not as a verdict. Please do not make decisions about marriage, health, money or anyone\'s future from it alone.'**
  String get reportHonestBody;

  /// Chart tab for the Tajik annual chart (Varshphal)
  ///
  /// In en, this message translates to:
  /// **'Varshphal'**
  String get varshTab;

  /// No description provided for @varshIntro.
  ///
  /// In en, this message translates to:
  /// **'The Tajik annual chart: a chart for the moment the Sun returns to its birth position in the sidereal zodiac, read for the year that follows.'**
  String get varshIntro;

  /// No description provided for @varshYear.
  ///
  /// In en, this message translates to:
  /// **'Year {n} of life'**
  String varshYear(String n);

  /// No description provided for @varshYearRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String varshYearRange(String from, String to);

  /// No description provided for @varshCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current year'**
  String get varshCurrent;

  /// No description provided for @varshReturn.
  ///
  /// In en, this message translates to:
  /// **'Solar return'**
  String get varshReturn;

  /// No description provided for @varshReturnMoment.
  ///
  /// In en, this message translates to:
  /// **'The Sun returns to its birth position on {date}.'**
  String varshReturnMoment(String date);

  /// No description provided for @varshPlace.
  ///
  /// In en, this message translates to:
  /// **'Cast for {place}'**
  String varshPlace(String place);

  /// No description provided for @varshChangePlace.
  ///
  /// In en, this message translates to:
  /// **'Change place'**
  String get varshChangePlace;

  /// No description provided for @varshUseBirthplace.
  ///
  /// In en, this message translates to:
  /// **'Use birthplace'**
  String get varshUseBirthplace;

  /// No description provided for @varshPlaceNote.
  ///
  /// In en, this message translates to:
  /// **'Traditions differ: some cast the year chart for the birthplace, others for where you live that year.'**
  String get varshPlaceNote;

  /// No description provided for @varshChart.
  ///
  /// In en, this message translates to:
  /// **'Varsha chart'**
  String get varshChart;

  /// No description provided for @varshDay.
  ///
  /// In en, this message translates to:
  /// **'Day return: the Sun is above the horizon.'**
  String get varshDay;

  /// No description provided for @varshNight.
  ///
  /// In en, this message translates to:
  /// **'Night return: the Sun is below the horizon.'**
  String get varshNight;

  /// No description provided for @varshMuntha.
  ///
  /// In en, this message translates to:
  /// **'Muntha'**
  String get varshMuntha;

  /// No description provided for @varshMunthaIntro.
  ///
  /// In en, this message translates to:
  /// **'A point that moves one sign each year from the birth ascendant.'**
  String get varshMunthaIntro;

  /// No description provided for @varshSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get varshSign;

  /// No description provided for @varshHouse.
  ///
  /// In en, this message translates to:
  /// **'House from the year\'s ascendant'**
  String get varshHouse;

  /// No description provided for @varshLord.
  ///
  /// In en, this message translates to:
  /// **'Lord'**
  String get varshLord;

  /// No description provided for @varshOffices.
  ///
  /// In en, this message translates to:
  /// **'Panchadhikaris (office-bearers)'**
  String get varshOffices;

  /// No description provided for @varshOfficesIntro.
  ///
  /// In en, this message translates to:
  /// **'Five planets hold office for the year; one of them becomes the year lord.'**
  String get varshOfficesIntro;

  /// No description provided for @varshOfficeJanma.
  ///
  /// In en, this message translates to:
  /// **'Lord of the birth ascendant'**
  String get varshOfficeJanma;

  /// No description provided for @varshOfficeVarsha.
  ///
  /// In en, this message translates to:
  /// **'Lord of the year\'s ascendant'**
  String get varshOfficeVarsha;

  /// No description provided for @varshOfficeMuntha.
  ///
  /// In en, this message translates to:
  /// **'Lord of the Muntha'**
  String get varshOfficeMuntha;

  /// No description provided for @varshOfficeTriRashi.
  ///
  /// In en, this message translates to:
  /// **'Tri-rashi lord'**
  String get varshOfficeTriRashi;

  /// No description provided for @varshOfficeDinaRatriDay.
  ///
  /// In en, this message translates to:
  /// **'Lord of the Sun\'s sign (day return)'**
  String get varshOfficeDinaRatriDay;

  /// No description provided for @varshOfficeDinaRatriNight.
  ///
  /// In en, this message translates to:
  /// **'Lord of the Moon\'s sign (night return)'**
  String get varshOfficeDinaRatriNight;

  /// No description provided for @varshAspectsLagna.
  ///
  /// In en, this message translates to:
  /// **'aspects the year\'s ascendant'**
  String get varshAspectsLagna;

  /// No description provided for @varshNoAspectLagna.
  ///
  /// In en, this message translates to:
  /// **'no aspect on the year\'s ascendant'**
  String get varshNoAspectLagna;

  /// No description provided for @varshStrength.
  ///
  /// In en, this message translates to:
  /// **'strength {value} of 20'**
  String varshStrength(String value);

  /// No description provided for @varshYearLord.
  ///
  /// In en, this message translates to:
  /// **'Year lord (Varshesha)'**
  String get varshYearLord;

  /// No description provided for @varshYearLordRule.
  ///
  /// In en, this message translates to:
  /// **'Chosen by the standard Tajik rule: the strongest office-bearer (by Pancha-vargeeya bala) that aspects the year\'s ascendant.'**
  String get varshYearLordRule;

  /// No description provided for @varshYearLordFallback.
  ///
  /// In en, this message translates to:
  /// **'None of the five aspects the year\'s ascendant, so the strongest of them is taken. Texts differ here: some take the Muntha lord or apply further rules.'**
  String get varshYearLordFallback;

  /// No description provided for @varshYearLordNote.
  ///
  /// In en, this message translates to:
  /// **'Traditions differ on the year lord: some prefer a friendly aspect over a hostile one, some never let the Moon be year lord, and strength is computed in slightly different ways.'**
  String get varshYearLordNote;

  /// No description provided for @varshMudda.
  ///
  /// In en, this message translates to:
  /// **'Mudda dasha'**
  String get varshMudda;

  /// No description provided for @varshMuddaIntro.
  ///
  /// In en, this message translates to:
  /// **'Vimshottari dasha compressed into this one year: each planet\'s share of 120 years becomes its share of the year. The first period keeps the balance from your birth star.'**
  String get varshMuddaIntro;

  /// No description provided for @varshNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get varshNow;

  /// No description provided for @varshAspects.
  ///
  /// In en, this message translates to:
  /// **'Tajik aspects'**
  String get varshAspects;

  /// No description provided for @varshAspectsIntro.
  ///
  /// In en, this message translates to:
  /// **'Aspects between the seven planets within their combined orbs (deeptamsha). An applying aspect (Ithasala) is read as matters coming together; a separating one (Ishrafa) as matters passing.'**
  String get varshAspectsIntro;

  /// No description provided for @varshApplying.
  ///
  /// In en, this message translates to:
  /// **'Ithasala (applying)'**
  String get varshApplying;

  /// No description provided for @varshSeparating.
  ///
  /// In en, this message translates to:
  /// **'Ishrafa (separating)'**
  String get varshSeparating;

  /// No description provided for @varshAngle0.
  ///
  /// In en, this message translates to:
  /// **'conjunction'**
  String get varshAngle0;

  /// No description provided for @varshAngle60.
  ///
  /// In en, this message translates to:
  /// **'sextile (friendly)'**
  String get varshAngle60;

  /// No description provided for @varshAngle90.
  ///
  /// In en, this message translates to:
  /// **'square (hostile)'**
  String get varshAngle90;

  /// No description provided for @varshAngle120.
  ///
  /// In en, this message translates to:
  /// **'trine (friendly)'**
  String get varshAngle120;

  /// No description provided for @varshAngle180.
  ///
  /// In en, this message translates to:
  /// **'opposition (hostile)'**
  String get varshAngle180;

  /// No description provided for @varshOrb.
  ///
  /// In en, this message translates to:
  /// **'{value}° from exact'**
  String varshOrb(String value);

  /// No description provided for @varshNoAspects.
  ///
  /// In en, this message translates to:
  /// **'No Tajik aspects within orb this year.'**
  String get varshNoAspects;

  /// No description provided for @varshNote.
  ///
  /// In en, this message translates to:
  /// **'Varshphal follows Tajika Neelakanthi as presented by B.V. Raman. The sidereal return uses your ayanamsa setting. Shown according to this calculation: it describes what the tradition says, not what must happen.'**
  String get varshNote;

  /// Title of the baby name tool (More screen and app bar).
  ///
  /// In en, this message translates to:
  /// **'Baby name ideas'**
  String get babyNamesTitle;

  /// Subtitle of the baby name tool on the More screen.
  ///
  /// In en, this message translates to:
  /// **'The traditional first syllable from the birth nakshatra, with name ideas'**
  String get babyNamesSubtitle;

  /// Short introduction at the top of the baby name tool.
  ///
  /// In en, this message translates to:
  /// **'Tradition gives each quarter (pada) of the 27 nakshatras a syllable. A name that begins with the syllable of the Moon\'s pada at birth is said to suit the child.'**
  String get babyNamesIntro;

  /// Segment: take the nakshatra from a saved profile's chart.
  ///
  /// In en, this message translates to:
  /// **'From a profile'**
  String get babyNamesFromProfile;

  /// Segment: choose the nakshatra and pada yourself.
  ///
  /// In en, this message translates to:
  /// **'Pick by hand'**
  String get babyNamesByHand;

  /// Label of the profile picker.
  ///
  /// In en, this message translates to:
  /// **'Baby\'s profile'**
  String get babyNamesPerson;

  /// Label of the nakshatra picker.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra'**
  String get babyNamesNakshatra;

  /// Label of the pada (quarter of a nakshatra) picker.
  ///
  /// In en, this message translates to:
  /// **'Pada'**
  String get babyNamesPada;

  /// Where the Moon was at birth.
  ///
  /// In en, this message translates to:
  /// **'Moon in {nakshatra}, pada {pada}'**
  String babyNamesMoonIn(String nakshatra, int pada);

  /// Heading of the card that shows the naming syllable.
  ///
  /// In en, this message translates to:
  /// **'Starting syllable'**
  String get babyNamesSyllable;

  /// Shown when the profile has no birth time.
  ///
  /// In en, this message translates to:
  /// **'Without a birth time the Moon\'s position is approximate, so the pada may differ. If you know the nakshatra and pada from a panchang, pick them by hand.'**
  String get babyNamesApproxNote;

  /// Heading of the list of names.
  ///
  /// In en, this message translates to:
  /// **'Name ideas'**
  String get babyNamesIdeas;

  /// List filter: show all names.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get babyNamesFilterAll;

  /// List filter chosen by the parent: names usually given to boys.
  ///
  /// In en, this message translates to:
  /// **'Boy names'**
  String get babyNamesFilterBoy;

  /// List filter chosen by the parent: names usually given to girls.
  ///
  /// In en, this message translates to:
  /// **'Girl names'**
  String get babyNamesFilterGirl;

  /// Note under the boy/girl filter; the app never predicts a baby's sex.
  ///
  /// In en, this message translates to:
  /// **'This filter only narrows the list by how names are usually used. Nothing here is worked out from a chart.'**
  String get babyNamesFilterNote;

  /// Small tag on a name usually given to boys.
  ///
  /// In en, this message translates to:
  /// **'Boy'**
  String get babyNamesTagBoy;

  /// Small tag on a name usually given to girls.
  ///
  /// In en, this message translates to:
  /// **'Girl'**
  String get babyNamesTagGirl;

  /// Small tag on a name given to both boys and girls.
  ///
  /// In en, this message translates to:
  /// **'Either'**
  String get babyNamesTagBoth;

  /// Shown when names for a rare retroflex sound are replaced by the nearest sound.
  ///
  /// In en, this message translates to:
  /// **'Few well-known names begin with exactly this sound. Many families use the nearest sound, {syllable}:'**
  String babyNamesNearest(String syllable);

  /// Shown when no names are listed for the syllable.
  ///
  /// In en, this message translates to:
  /// **'Few or no well-known names begin with this sound. Families often choose the syllable of another pada of the same nakshatra.'**
  String get babyNamesNone;

  /// Shown when the boy/girl filter leaves no names.
  ///
  /// In en, this message translates to:
  /// **'No names in this list match the filter.'**
  String get babyNamesNoneFiltered;

  /// Heading of chips with the syllables of the same nakshatra's other padas.
  ///
  /// In en, this message translates to:
  /// **'Syllables of the other padas'**
  String get babyNamesOtherPadas;

  /// Reassuring note at the end of the tool.
  ///
  /// In en, this message translates to:
  /// **'The naming syllable is a tradition, not a rule. Any name you love is a good name.'**
  String get babyNamesTradition;

  /// Note on how names are grouped by their first sound.
  ///
  /// In en, this message translates to:
  /// **'Short and long vowels (such as i and ī), e and ai, and o and au are counted together, as is usual.'**
  String get babyNamesVowelNote;

  /// Shown in teen mode.
  ///
  /// In en, this message translates to:
  /// **'This tool is available for adults only.'**
  String get babyNamesAdultsOnly;

  /// Title of the learning tool (More screen and app bar).
  ///
  /// In en, this message translates to:
  /// **'Learn astrology'**
  String get learnTitle;

  /// Subtitle of the learning tool on the More screen.
  ///
  /// In en, this message translates to:
  /// **'A lesson a day and a glossary of terms'**
  String get learnSubtitle;

  /// Introduction on the Today tab.
  ///
  /// In en, this message translates to:
  /// **'Short lessons on how astrology works, each separating astronomy, which you can check, from tradition.'**
  String get learnIntro;

  /// Tab with the lesson of the day.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get learnTabToday;

  /// Tab with all lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get learnTabLessons;

  /// Tab with the glossary of terms.
  ///
  /// In en, this message translates to:
  /// **'Glossary'**
  String get learnTabGlossary;

  /// Heading of today's lesson card.
  ///
  /// In en, this message translates to:
  /// **'Lesson of the day'**
  String get learnLessonOfDay;

  /// Progress through the bundled lessons.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons done'**
  String learnProgress(int done, int total);

  /// Number of a lesson in the course.
  ///
  /// In en, this message translates to:
  /// **'Lesson {n}'**
  String learnLessonN(int n);

  /// Button that marks a lesson as done.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get learnMarkDone;

  /// Button that clears the done mark of a lesson.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get learnMarkNotDone;

  /// Shown on a lesson that is marked as done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get learnDone;

  /// Button that opens the next lesson.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get learnNext;

  /// Button that opens a lesson.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get learnRead;

  /// Button that opens the list of all lessons.
  ///
  /// In en, this message translates to:
  /// **'Browse all lessons'**
  String get learnBrowseAll;

  /// Heading of the beginner lessons.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get learnBeginner;

  /// Heading of the intermediate lessons.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get learnIntermediate;

  /// Heading of extra lessons that arrived with the optional daily feed.
  ///
  /// In en, this message translates to:
  /// **'New lessons'**
  String get learnFromFeed;

  /// Hint text of the glossary search field.
  ///
  /// In en, this message translates to:
  /// **'Search terms'**
  String get learnSearchHint;

  /// Shown when the glossary search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No terms match your search.'**
  String get learnNoResults;

  /// Heading of the note that separates measurable astronomy from tradition.
  ///
  /// In en, this message translates to:
  /// **'Astronomy and tradition'**
  String get learnAstronomyTradition;

  /// No description provided for @skyNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Sky now'**
  String get skyNowTitle;

  /// No description provided for @skyNowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Moon phase, void-of-course Moon and retrogrades'**
  String get skyNowSubtitle;

  /// No description provided for @skyTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Sky today'**
  String get skyTodayTitle;

  /// No description provided for @skyPhaseNew.
  ///
  /// In en, this message translates to:
  /// **'New Moon'**
  String get skyPhaseNew;

  /// No description provided for @skyPhaseWaxingCrescent.
  ///
  /// In en, this message translates to:
  /// **'Waxing crescent'**
  String get skyPhaseWaxingCrescent;

  /// No description provided for @skyPhaseFirstQuarter.
  ///
  /// In en, this message translates to:
  /// **'First quarter'**
  String get skyPhaseFirstQuarter;

  /// No description provided for @skyPhaseWaxingGibbous.
  ///
  /// In en, this message translates to:
  /// **'Waxing gibbous'**
  String get skyPhaseWaxingGibbous;

  /// No description provided for @skyPhaseFull.
  ///
  /// In en, this message translates to:
  /// **'Full Moon'**
  String get skyPhaseFull;

  /// No description provided for @skyPhaseWaningGibbous.
  ///
  /// In en, this message translates to:
  /// **'Waning gibbous'**
  String get skyPhaseWaningGibbous;

  /// No description provided for @skyPhaseLastQuarter.
  ///
  /// In en, this message translates to:
  /// **'Last quarter'**
  String get skyPhaseLastQuarter;

  /// No description provided for @skyPhaseWaningCrescent.
  ///
  /// In en, this message translates to:
  /// **'Waning crescent'**
  String get skyPhaseWaningCrescent;

  /// No description provided for @skyMoonPhase.
  ///
  /// In en, this message translates to:
  /// **'Moon phase'**
  String get skyMoonPhase;

  /// Lit fraction of the Moon's disc.
  ///
  /// In en, this message translates to:
  /// **'{percent}% lit'**
  String skyLit(String percent);

  /// No description provided for @skyNextPhases.
  ///
  /// In en, this message translates to:
  /// **'Next phases'**
  String get skyNextPhases;

  /// The sign the Moon is in now.
  ///
  /// In en, this message translates to:
  /// **'Moon in {sign}'**
  String skyMoonInSign(String sign);

  /// When the Moon enters the next sign.
  ///
  /// In en, this message translates to:
  /// **'Enters {sign}: {time}'**
  String skyMoonEnters(String sign, String time);

  /// No description provided for @skyZodiacSidereal.
  ///
  /// In en, this message translates to:
  /// **'Sidereal signs (Vedic)'**
  String get skyZodiacSidereal;

  /// No description provided for @skyZodiacTropical.
  ///
  /// In en, this message translates to:
  /// **'Tropical signs (Western)'**
  String get skyZodiacTropical;

  /// No description provided for @skyVoidTitle.
  ///
  /// In en, this message translates to:
  /// **'Void-of-course Moon (Western)'**
  String get skyVoidTitle;

  /// The Moon is void of course now, until a time.
  ///
  /// In en, this message translates to:
  /// **'Void now, until {time}'**
  String skyVoidNow(String time);

  /// The next void-of-course period, start and end time.
  ///
  /// In en, this message translates to:
  /// **'Next void: {start} – {end}'**
  String skyVoidNext(String start, String end);

  /// The aspect (e.g. 'trine (120°)') and planet that open the void.
  ///
  /// In en, this message translates to:
  /// **'Last aspect: {aspect}, Moon and {planet}'**
  String skyVoidLastAspect(String aspect, String planet);

  /// No description provided for @skyVoidWholeSign.
  ///
  /// In en, this message translates to:
  /// **'The Moon makes no major aspect in this sign, so it is void for the whole sign.'**
  String get skyVoidWholeSign;

  /// No description provided for @skyVoidExplain.
  ///
  /// In en, this message translates to:
  /// **'A Western idea: the time from the Moon\'s last major aspect (conjunction, sextile, square, trine or opposition) to the Sun, Mercury, Venus, Mars, Jupiter or Saturn until it changes sign. Many Western astrologers avoid starting new things then. Vedic astrology does not use it.'**
  String get skyVoidExplain;

  /// No description provided for @skyAspectConjunction.
  ///
  /// In en, this message translates to:
  /// **'conjunction (0°)'**
  String get skyAspectConjunction;

  /// No description provided for @skyAspectSextile.
  ///
  /// In en, this message translates to:
  /// **'sextile (60°)'**
  String get skyAspectSextile;

  /// No description provided for @skyAspectSquare.
  ///
  /// In en, this message translates to:
  /// **'square (90°)'**
  String get skyAspectSquare;

  /// No description provided for @skyAspectTrine.
  ///
  /// In en, this message translates to:
  /// **'trine (120°)'**
  String get skyAspectTrine;

  /// No description provided for @skyAspectOpposition.
  ///
  /// In en, this message translates to:
  /// **'opposition (180°)'**
  String get skyAspectOpposition;

  /// No description provided for @skyRetroTitle.
  ///
  /// In en, this message translates to:
  /// **'Retrograde now'**
  String get skyRetroTitle;

  /// No description provided for @skyRetroNone.
  ///
  /// In en, this message translates to:
  /// **'No planet is retrograde right now.'**
  String get skyRetroNone;

  /// Date the planet turned retrograde.
  ///
  /// In en, this message translates to:
  /// **'Stationed retrograde: {date}'**
  String skyRetroSince(String date);

  /// Date the planet turns direct.
  ///
  /// In en, this message translates to:
  /// **'Stations direct: {date}'**
  String skyRetroUntil(String date);

  /// No description provided for @skyUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get skyUpcomingTitle;

  /// No description provided for @skyUpcomingNone.
  ///
  /// In en, this message translates to:
  /// **'No stations or sign changes in the next 30 days.'**
  String get skyUpcomingNone;

  /// A planet entering a sign.
  ///
  /// In en, this message translates to:
  /// **'{planet} enters {sign}'**
  String skyEventIngress(String planet, String sign);

  /// A planet stationing retrograde, with its sign.
  ///
  /// In en, this message translates to:
  /// **'{planet} stations retrograde ({sign})'**
  String skyEventRetro(String planet, String sign);

  /// A planet stationing direct, with its sign.
  ///
  /// In en, this message translates to:
  /// **'{planet} stations direct ({sign})'**
  String skyEventDirect(String planet, String sign);

  /// Times are shown for this Panchang place.
  ///
  /// In en, this message translates to:
  /// **'Times for {place}'**
  String skyTimesFor(String place);

  /// Comma-separated list of retrograde planets.
  ///
  /// In en, this message translates to:
  /// **'Retrograde: {planets}'**
  String skyRetroList(String planets);

  /// No description provided for @skyNoRetroShort.
  ///
  /// In en, this message translates to:
  /// **'No planet retrograde'**
  String get skyNoRetroShort;

  /// No description provided for @skyNote.
  ///
  /// In en, this message translates to:
  /// **'Phase times are the same moment everywhere on Earth; signs follow the system you chose in Settings.'**
  String get skyNote;

  /// No description provided for @skyRetroExplain.
  ///
  /// In en, this message translates to:
  /// **'A planet looks retrograde when Earth overtakes it (or it overtakes Earth), so it seems to move backwards against the stars. A station is the day it seems to stand still.'**
  String get skyRetroExplain;

  /// Home-screen Timings widget title with the Panchang place.
  ///
  /// In en, this message translates to:
  /// **'Choghadiya · {place}'**
  String widgetTimingsTitle(String place);

  /// Badge for an auspicious choghadiya on the widget.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get widgetTimingsGood;

  /// Badge for an inauspicious choghadiya on the widget.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get widgetTimingsAvoid;

  /// The current choghadiya lasts until this time.
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String widgetTimingsUntil(String time);

  /// Followed by a countdown clock (h:mm:ss) to the next choghadiya.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} in'**
  String widgetTimingsNextIn(String name);

  /// Followed by a countdown clock to the start of Rahu Kaal.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal starts in'**
  String get widgetRahuStartsIn;

  /// Followed by a countdown clock to the end of Rahu Kaal.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal ends in'**
  String get widgetRahuEndsIn;

  /// Optional profile section: relationship and work status, used to tailor advice
  ///
  /// In en, this message translates to:
  /// **'Life situation'**
  String get possLifeSituation;

  /// No description provided for @possLifeSituationInfo.
  ///
  /// In en, this message translates to:
  /// **'Optional. Readings then show only the advice that fits. Kept on this phone only, never shared.'**
  String get possLifeSituationInfo;

  /// No description provided for @possRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get possRelationship;

  /// No description provided for @possWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get possWork;

  /// No description provided for @possMarried.
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get possMarried;

  /// No description provided for @possPartnered.
  ///
  /// In en, this message translates to:
  /// **'In a relationship'**
  String get possPartnered;

  /// No description provided for @possSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get possSingle;

  /// Label for advice meant for anyone not married (single or in a relationship)
  ///
  /// In en, this message translates to:
  /// **'Not married'**
  String get possUnmarried;

  /// Work status: employed in a job
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get possJob;

  /// Work status: runs own business
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get possBusiness;

  /// No description provided for @possStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get possStudent;

  /// No description provided for @possHomemaker.
  ///
  /// In en, this message translates to:
  /// **'Homemaker'**
  String get possHomemaker;

  /// No description provided for @possRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get possRetired;

  /// No description provided for @possSeeking.
  ///
  /// In en, this message translates to:
  /// **'Looking for work'**
  String get possSeeking;

  /// No description provided for @possHome.
  ///
  /// In en, this message translates to:
  /// **'Homemaker or retired'**
  String get possHome;

  /// Header above 'if you are married / single / in a job…' advice lines in a reading
  ///
  /// In en, this message translates to:
  /// **'What it could mean'**
  String get possTitle;

  /// No description provided for @possBeCareful.
  ///
  /// In en, this message translates to:
  /// **'Be careful'**
  String get possBeCareful;

  /// No description provided for @possSetSituation.
  ///
  /// In en, this message translates to:
  /// **'Set your situation to see only what fits you'**
  String get possSetSituation;

  /// No description provided for @possChangeSituation.
  ///
  /// In en, this message translates to:
  /// **'Change situation'**
  String get possChangeSituation;

  /// No description provided for @possDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get possDone;

  /// No description provided for @possWhatThisMeans.
  ///
  /// In en, this message translates to:
  /// **'What this means for you'**
  String get possWhatThisMeans;

  /// No description provided for @possNote.
  ///
  /// In en, this message translates to:
  /// **'Traditional meanings, not certainties. Your own choices matter more.'**
  String get possNote;

  /// Sub-header for advice about the running main dasha period, e.g. 'Saturn period'
  ///
  /// In en, this message translates to:
  /// **'{planet} period'**
  String possDashaTitle(String planet);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'hi',
    'kn',
    'ml',
    'mr',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
