# App Store listing: Drishti

Everything to paste into App Store Connect. Build and upload steps are in `MAC-BUILD.md`.

| Folder or file | What it is |
|---|---|
| `metadata/<lang>/` | Name, subtitle, promotional text, description and keywords, one file each, for `en`, `hi`, `mr`, `bn`, `ta`, `te`, `kn` and `ml` |
| `screenshots/<lang>/` | 8 iPhone screenshots per language, 1320 × 2868 (the 6.9" iPhone size). Apple scales them down for smaller iPhones, so this one size is enough. |
| `icon-1024.png` | App Store icon. It is already inside the app as well; App Store Connect takes it from the build. |

The screenshots are made from the Android phone captures with `tool/screenshots/frame_ios.py`
(Android status and navigation bars removed). Their captions leave out the two features the
iPhone app does not have: automatic palm-line detection and the home-screen widget.

The translations of the listing and the captions are Claude's. Have a native speaker read them
before release, as with the Play listing.

---

## 1. App Information (left menu, under General)

| Field | Value |
|---|---|
| Name | from `metadata/<lang>/name.txt` |
| Subtitle | from `metadata/<lang>/subtitle.txt` |
| Category | Primary: **Lifestyle**. Secondary: **Reference** |
| Content rights | "Yes, it contains, shows or accesses third-party content, and I have the necessary rights." (Ads, the daily feed, place names from GeoNames under CC BY, Astronomy Engine code by Don Cross under the MIT licence.) |
| Age rating | See section 5 |
| License agreement | Apple's standard EULA |

**Languages.** Click the language menu at the top right of the App Information page and add:
Hindi, Marathi, Bangla, Tamil, Telugu, Kannada and Malayalam. For each one, paste that language's
name and subtitle. (Apple added these Indian languages to App Store Connect in March 2026.)

---

## 2. Pricing and Availability

| Field | Value |
|---|---|
| Price | Free (USD 0) |
| Availability | All countries or regions |
| Tax category | Leave the default |

Some countries need extra steps before an app can go live there. App Store Connect shows a
warning for those, and you can untick a country if it asks for something you do not have:

- **European Union:** you must state whether you are a "trader" (Digital Services Act). As a
  developer who earns money from ads, you most likely are, and Apple will then show your address,
  phone and email on the EU store. If you do not want that, untick the EU countries.
- **China mainland:** needs a government licence number. Untick it.

---

## 3. App Privacy

**Privacy Policy URL:** `https://dharmik6kathrotiya.github.io/drishti/privacy-policy.html`

Click **Get Started**, answer **"Yes, we collect data from this app"**, and tick these data types.
The app itself sends nothing anywhere; everything below is collected by the Google AdMob and
Firebase SDKs. For every type, answer **Linked to the user's identity: No** (the app has no
accounts).

| Apple data type | Collected by | Purposes to tick | Used for tracking |
|---|---|---|---|
| Location → **Coarse Location** | AdMob (from the IP address) | Third-Party Advertising, Analytics | **Yes** |
| Identifiers → **Device ID** | AdMob (advertising ID, only after "Allow"), Firebase (installation ID) | Third-Party Advertising, Analytics, App Functionality | **Yes** |
| Usage Data → **Advertising Data** | AdMob | Third-Party Advertising, Analytics | **Yes** |
| Usage Data → **Product Interaction** | Firebase Analytics (adults only), AdMob | Analytics, Third-Party Advertising | No |
| Diagnostics → **Crash Data** | Firebase Crashlytics | App Functionality, Analytics | No |
| Diagnostics → **Performance Data** | AdMob, Firebase | App Functionality, Analytics | No |
| Diagnostics → **Other Diagnostic Data** | AdMob, Firebase | App Functionality, Analytics | No |

Do **not** tick: contact info, health, financial info, contacts, user content, browsing history,
search history, sensitive info. Birth details, charts, journal entries, photos and AI questions
never leave the phone.

Before you save, compare this with Google's own list, which can change:
https://developers.google.com/admob/ios/privacy/data-disclosure

"Used for tracking: Yes" means the app must show Apple's "Allow tracking?" prompt. It does, through
Google's consent tool, once the **IDFA explainer** message is published in AdMob (see
`MAC-BUILD.md` step 0).

---

## 4. Version page ("1.2.1 Prepare for Submission")

Do this for every language. Choose the language from the menu at the top right of the page.

| Field | Value |
|---|---|
| iPhone screenshots (6.9" display) | Drag in the 8 files from `screenshots/<lang>/`, in order 1 to 8 |
| Promotional Text | `metadata/<lang>/promotional_text.txt` |
| Description | `metadata/<lang>/description.txt` |
| Keywords | `metadata/<lang>/keywords.txt`. If App Store Connect says it is too long (some languages are counted in bytes), delete words from the end. |
| Support URL | `https://dharmik6kathrotiya.github.io/drishti/support.html` |
| Marketing URL | `https://github.com/dharmik6kathrotiya/drishti` |

These are filled in only once, in English (they are the same for every language):

| Field | Value |
|---|---|
| Version | 1.2.1 |
| Copyright | 2026 Kaal (or your full legal name) |
| Routing App Coverage File | none |
| Build | the build you uploaded (appears after processing, about 30 min) |
| Sign-in required | **No** (the app has no accounts) |
| Contact information | your name, phone and `help.kaal@gmail.com` |
| Notes | paste the reviewer notes from section 6 |
| Version release | "Manually release this version" (you choose the moment after approval) |

When you choose the build, Apple may ask about **encryption**. The app already declares
`ITSAppUsesNonExemptEncryption = NO` (it uses only standard HTTPS), so the question is usually
skipped. If it is asked: "None of the algorithms mentioned above".

---

## 5. Age rating

Click **Edit** next to Age Rating and answer:

| Question | Answer |
|---|---|
| Violence, sexual content, nudity, profanity, horror, drugs, alcohol, tobacco, weapons | None |
| Medical or treatment information | None (readings say clearly they are not medical advice) |
| Gambling, simulated gambling, contests | No |
| Unrestricted web access | No |
| User-generated content, messaging or chat with other people | No |
| Advertising | Yes |
| Made for Kids | No |

Drishti is designed for ages 13 and up (Play lists it the same way). If the questionnaire gives a
lower age than 13+, choose **13+** where App Store Connect offers a higher age rating.

---

## 6. Notes for the reviewer (App Review Information → Notes)

Paste this. Apple sometimes rejects astrology apps as repetitive "fortune telling" apps
(guideline 4.3), so the notes explain why this one is different.

```
Drishti is a free, open-source Vedic and Western astrology app. Source code: https://github.com/dharmik6kathrotiya/drishti

It is not built from a template. All calculations run on the device: planetary positions from Drishti's built-in astronomy engine (VSOP87 planetary theory, within a few arcseconds of NASA JPL ephemerides), an offline database of 170,000 places with historical time zones, and our own engine for Panchang, dashas, 16 divisional charts, Kundli matching (Ashtakoot and the South Indian 10 Porutham), Western charts and a Hindu calendar, in 8 Indian languages. Every reading shows the rule and source behind it, and the app says plainly that astrology is a tradition, not a science. Nothing is sold through fear; there are no in-app purchases.

No account or login is needed. To test: open the app, choose a language and an age group, then add a birth profile (any name, date, time and city, for example 15 March 1992, 10:30, Mumbai). The Today, Kundli, Panchang and Match tabs then show that person's data.

Ads: Google AdMob. Where required, Google's consent form is shown first, and Apple's App Tracking Transparency prompt is shown before any personalised ads. Users aged 13 to 17 get non-personalised ads only.

Optional on-device AI helper ("Ask"): when the user starts it, the app downloads a 400 MB language model file (data, not executable code) from our public GitHub release. Questions never leave the device.

Camera: only to scan a profile QR code and to take an optional palm photo. Photos stay on the device.
```

---

## 7. Submit

Click **Add for Review**, then **Submit to App Review**. Review usually takes 1 to 3 days.

If Apple rejects under **4.3 (spam)**, reply in the Resolution Center with the points from the
notes above (open source, own calculation engine, 8 languages, offline AI, no fear selling) and
ask for a second look. Tell Claude the exact rejection text if you want help with the reply.

---

## Later versions

- Raise the version in `pubspec.yaml` (for example `1.2.2+5`) and build again.
- Fill in **What's New in This Version** for each language.
- The screenshots can stay the same until the screens change.
