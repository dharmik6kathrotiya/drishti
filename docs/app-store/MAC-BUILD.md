# Drishti for iPhone: build and upload on the Mac

Everything in the project is ready for iOS. You only do the steps below on the Mac.
Each step says what you should see. If something differs, the "When something goes wrong"
section at the end covers the usual problems.

Time needed the first time: about 2 hours, most of it downloads (Xcode is about 15 GB).

---

## 0. Before you start (on any computer)

You need three things from the web consoles. Two of them may already be done.

1. **AdMob iOS ids.** In AdMob, add an app: platform iOS, "not listed on a store yet", name Drishti.
   Then create 5 ad units for it: Banner, Interstitial, App open, Rewarded, Native advanced.
   Write down the **App ID** (`ca-app-pub-…~…`) and the 5 **unit ids** (`ca-app-pub-…/…`).
   Send them to Claude, or put them in yourself in step 3.
2. **AdMob → Privacy & messaging**, for the iOS app:
   - create and publish a **European regulations (GDPR)** message, like the one you have for Android;
   - create and publish an **IDFA explainer** message. This makes Apple's "Allow tracking?" prompt
     appear. Without it, iPhone users only ever get non-personalised ads, and your App Privacy
     answers below would be wrong.
3. **Apple Developer account** signed in (developer.apple.com). You already have it.

Firebase needs nothing: the iOS app `com.kaal.drishti` is already registered in the
`kaal-apps-and-games` project, and its settings are in `lib/firebase_options.dart`.

---

## 1. Install the tools on the Mac (once)

Open **Terminal** and run these one by one.

1. **Xcode:** install it from the Mac App Store, open it once, accept the licence and let it
   install the iOS platform. Then:
   ```bash
   sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -runFirstLaunch
   ```
2. **Homebrew** (installs the other tools). Follow the one-line install on https://brew.sh, then:
   ```bash
   brew install cocoapods git
   ```
3. **Flutter 3.47.6** (the exact version this project is built with):
   ```bash
   git clone https://github.com/flutter/flutter.git -b 3.47.6 ~/flutter
   echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.zshrc
   source ~/.zshrc
   flutter --version          # must say 3.47.6
   flutter config --enable-swift-package-manager
   flutter doctor             # the Xcode and CocoaPods lines should be green
   ```
   `flutter doctor` may complain about Android Studio or Chrome on the Mac: ignore those.

---

## 2. Put the project on the Mac

Unzip `drishti-ios.zip` into your home folder, so you have `~/drishti`. Then:

```bash
cd ~/drishti
flutter clean
flutter pub get
cd ios && pod install && cd ..
```

`pod install` ends with "Pod installation complete!". It takes several minutes the first time.

(The zip contains the `.git` folder, so `git status`, `git pull` and `git push` work from the Mac
too. Run `gh auth login` once if you want to push.)

---

## 3. AdMob ids (skip if Claude already put them in)

Open `config/admob.json` in any text editor and add the 5 iOS unit ids:

```json
  "ADMOB_BANNER_IOS": "ca-app-pub-5828307858131272/…",
  "ADMOB_INTERSTITIAL_IOS": "ca-app-pub-5828307858131272/…",
  "ADMOB_APP_OPEN_IOS": "ca-app-pub-5828307858131272/…",
  "ADMOB_REWARDED_IOS": "ca-app-pub-5828307858131272/…",
  "ADMOB_NATIVE_IOS": "ca-app-pub-5828307858131272/…",
```

Open `ios/Runner/Info.plist` and replace the value under `GADApplicationIdentifier`
(`ca-app-pub-3940256099942544~1458002511`, Google's test app) with your iOS **App ID**.

Safety net: if any iOS unit is still a Google test id, a release build shows **no ads at all** on
iPhone, so a build with test ads can never reach Apple.

---

## 4. Signing in Xcode (once)

```bash
open ios/Runner.xcworkspace
```

(Open the **.xcworkspace**, not the .xcodeproj.)

1. In the left panel click **Runner** (the blue icon), then the **Runner** target, then the
   **Signing & Capabilities** tab.
2. Tick **Automatically manage signing**.
3. **Team:** choose your Apple Developer team. (If it is missing, Xcode → Settings → Accounts →
   "+" → Apple ID, and sign in.)
4. **Bundle Identifier** must be `com.kaal.drishti`. Xcode registers it with Apple for you.
5. Close Xcode.

---

## 5. Test on your iPhone first (strongly recommended)

1. Connect the iPhone with a cable. On the iPhone: Settings → Privacy & Security →
   **Developer Mode** → on (it restarts). Trust the Mac when asked.
2. Run:
   ```bash
   flutter run --release --dart-define-from-file=config/admob.json
   ```
3. **Register the iPhone as an AdMob test device** before you look at any ad. In the Terminal
   output, find a line like
   `<Google> To get test ads on this device, set: … testDeviceIdentifiers = @[ @"2077ef9a63d2b398840261c8221a0c9b" ]`.
   Add that id to `ADMOB_TEST_DEVICES` in `config/admob.json`, separated by a comma:
   `"ADMOB_TEST_DEVICES": "B89AE5ECF59A2FED57F52ED72C9AA863,2077ef9a63d2b398840261c8221a0c9b"`.
   Stop the app (`q`) and run it again. Ads must now show a "Test Ad" label. Never tap a real ad.
4. Check these on the phone:
   - [ ] onboarding, language choice, age group
   - [ ] the consent form (if you are in a GDPR country) and the "Allow tracking?" prompt
   - [ ] add a profile; Today, Kundli, Dasha, Panchang, Match, Calendar all show data
   - [ ] switch language to Hindi and one South Indian language
   - [ ] scan a QR code (camera permission prompt appears)
   - [ ] palm guide: choose a photo, mark the lines
   - [ ] **Ask (AI helper):** download the model on Wi-Fi and ask one question. This is the
         riskiest part on iPhone. If it fails or crashes, tell Claude before you submit.
   - [ ] turn on a daily reminder; it arrives (Settings → Notifications)
   - [ ] share a PDF Kundli report
   - [ ] Settings → Delete all data works
   - [ ] test ads appear (banner, and an interstitial after a few screens)

---

## 6. Build the upload file

```bash
cd ~/drishti
flutter build ipa --release --dart-define-from-file=config/admob.json
```

It ends with `Built IPA to build/ios/ipa/` and a file `drishti.ipa` (or `Drishti.ipa`).

The version comes from `pubspec.yaml` (`version: 1.2.1+4` means version 1.2.1, build 4).
Every new upload to Apple needs a higher build number (the part after `+`).

---

## 7. Create the app in App Store Connect (once)

https://appstoreconnect.apple.com → **Apps** → **+** → **New App**:

| Field | Value |
|---|---|
| Platforms | iOS |
| Name | Drishti: Kundli & Astrology (if it is taken: Drishti: Kundli & Panchang) |
| Primary language | English (U.S.) |
| Bundle ID | com.kaal.drishti |
| SKU | DRISHTI-IOS |
| User access | Full access |

---

## 8. Upload the build

Install **Transporter** from the Mac App Store, sign in with your Apple ID, drag
`build/ios/ipa/*.ipa` into it, and click **Deliver**.
(Or in Xcode: open `build/ios/archive/Runner.xcarchive`, then Distribute App → App Store Connect.)

After 10 to 30 minutes the build appears in App Store Connect under **TestFlight**. Apple emails
you if something is wrong with it.

---

## 9. Fill in the store listing and submit

Follow `docs/app-store/README.md`. It lists every field in App Store Connect with the value to
paste, the screenshots to upload, the App Privacy answers and the notes for the reviewer.

---

## When something goes wrong

| Problem | Fix |
|---|---|
| `Generated.xcconfig must exist` during `pod install` | Run `flutter pub get` first, then `pod install` again. |
| `pod install` says a pod needs a higher iOS version | The Podfile is already at iOS 16.4. Run `pod repo update` and try again. |
| Error about `llamadart_llama_cpp_flutter` or Swift packages | `flutter config --enable-swift-package-manager`, then `flutter clean && flutter pub get`. |
| `No profiles for 'com.kaal.drishti'` | Step 4: choose your Team with automatic signing. |
| Upload error `Invalid MinimumOSVersion` for `llama.framework` | Swift Package Manager was off when building. Enable it (row above) and build again. |
| Upload error `ITMS-90683 Missing purpose string` | Tell Claude the key name it shows; a text must be added to Info.plist. |
| Build number already used | Raise the number after `+` in `pubspec.yaml` and build again. |
| Ads never appear in the release build | An iOS id is still a test id (step 3), or the AdMob app is not approved yet (new apps can take a day). |
