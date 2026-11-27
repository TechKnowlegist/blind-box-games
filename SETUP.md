# Setup

## If you ever get access to a Mac (even temporarily)

1. Install [Xcode](https://apps.apple.com/app/xcode/id497799835) and [Homebrew](https://brew.sh).
2. `brew install xcodegen`
3. From the repo root: `xcodegen generate` — reads `project.yml`, produces
   `BlindBoxGames.xcodeproj`.
4. `open BlindBoxGames.xcodeproj`
5. Pick an iPhone Simulator and hit Run. There are no external Swift
   Package dependencies (just system frameworks — SwiftUI, CoreHaptics,
   AVFoundation), so there's nothing to resolve on first open.

You never edit the `.xcodeproj` directly — it's regenerated from
`project.yml` every time.

## Bundle identifier

`project.yml` sets `PRODUCT_BUNDLE_IDENTIFIER` to `com.gavin.blindboxgames`
as a placeholder. Change it to whatever you like any time — it's only used
for AltStore's own free personal signing, not tied to any paid account.

## Getting CI green (no Mac needed, no cost)

`.github/workflows/ios-ci.yml` runs on every push to `main` and every pull
request, using GitHub's own macOS runners. Check the Actions tab on GitHub
to see each run's result and the Simulator screenshot artifact.

## Installing on your iPhone, for free (AltStore — no Mac, no $99/year)

This builds and installs a real `.ipa` using AltStore's free personal Apple
ID signing, the same approach used for the Nextlayer3D iOS app. The CI
workflow already publishes an unsigned `.ipa` plus an AltStore source feed
to this repo's rolling `latest` GitHub Release on every push to `main`.

### 1. Install AltServer on your computer (Windows)

1. Download `AltInstaller.zip` from
   https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows
2. Install **iTunes directly from Apple** (not the Microsoft Store version)
   — this is what gives Windows the actual Apple Mobile Device Support
   driver AltServer needs to see your phone over USB.
3. If you also want AltServer refreshing apps automatically over Wi-Fi
   (instead of plugging in every 7 days), also install **iCloud for
   Windows** — from the Microsoft Store if the direct Apple download gets
   blocked by Windows (a known issue with that installer's older build).
4. Extract and run `AltServer.exe` — it lives in the system tray, no main
   window.
5. Plug your iPhone in over USB the first time.
6. In iTunes: open the device's **Summary** page, sign in with your real
   Apple ID when prompted, then check **"Sync with this iPhone over
   Wi-Fi"** under Options and click Apply.

### 2. Install AltStore on your phone

1. Click the AltServer tray icon → **Install AltStore** → your device.
2. **Use a separate, non-child Apple ID here** — a free Apple ID you make
   just for this (any email), not a "Child"-type account under Family
   Sharing, since Apple blocks Child accounts from any Xcode/developer-style
   sign-in (which is what this uses under the hood). It doesn't need to be
   the Apple ID your phone is actually signed into.
3. On the phone: **Settings → General → VPN & Device Management** → trust
   the developer profile that appears.

### 3. Add Blind Box Games as a source

1. On your phone, open AltStore → **Browse** → **+** → **Add Source**.
2. Paste:
   `https://github.com/TechKnowlegist/blind-box-games/releases/download/latest/altstore-source.json`
3. Tap **Get** to install it.

### 4. Getting updates

Every push to `main` rebuilds the `.ipa` and refreshes that same release.
Open AltStore and pull to refresh — a newer build shows **Update** instead
of **Open**. The free signing still expires every 7 days regardless;
AltStore refreshes this in the background automatically whenever AltServer
is reachable, or tap **Refresh All** manually.

### Installing it on your dad's phone later

Same steps, repeated on his iPhone with his own (non-child) Apple ID in
AltServer's "Install AltStore" step. The source feed URL is the same one.
