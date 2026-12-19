# Phone-only setup guide (Android)

## Before starting
- Android phone with Chrome
- GitHub account
- Stable internet
- Keep the ZIP in Downloads

## Part A — Create a GitHub repository
1. Open https://github.com in Chrome.
2. Sign in or create a GitHub account.
3. Tap the + menu, then New repository.
4. Repository name: `daily-muhurta`
5. Choose Private while developing.
6. Create repository.

## Part B — Open a cloud computer
1. Open the new repository.
2. Tap the Code button.
3. Choose the Codespaces tab.
4. Tap Create codespace on main.
5. Wait for the browser editor to load.
6. If the screen is cramped, use Chrome menu > Desktop site and rotate the phone to landscape.

## Part C — Upload and extract this starter ZIP
1. Download `Daily_Muhurta_Stage2_Starter.zip` to your phone.
2. In Codespaces, open the Explorer (file icon).
3. Use the Explorer menu (...) > Upload, and upload the ZIP into the repository root.
4. Open Terminal > New Terminal.
5. Run:

```bash
unzip Daily_Muhurta_Stage2_Starter.zip -d .
rm Daily_Muhurta_Stage2_Starter.zip
```

6. The ZIP contains a Flutter project. The project files should now be visible at the repository root (`pubspec.yaml`, `lib/`, `test/`, `.github/`).

## Part D — Install Flutter in the cloud workspace
Run these commands one at a time in the Codespaces terminal:

```bash
git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$HOME/flutter"
export PATH="$HOME/flutter/bin:$PATH"
flutter --version
flutter config --enable-web
flutter pub get
flutter test
```

If the Flutter clone fails, retry once on a stable connection. Do not install Flutter SDK inside Android storage or Termux for this workflow.

## Part E — Preview the app
Run:

```bash
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

When Codespaces asks about port 8080, make it Public only if you intend to share the preview; otherwise keep it Private. Open the forwarded port link in a new browser tab.

## Part F — Save your work
In the terminal:

```bash
git add .
git commit -m "Add Daily Muhurta Stage 2 starter"
git push
```

If Git asks for identity, configure the name/email associated with your GitHub account.

## Part G — Build the APK
1. Open the repository's Actions tab.
2. Select `Build Daily Muhurta`.
3. Tap Run workflow if it has not started automatically.
4. Wait for the green success result.
5. Open the completed workflow run.
6. Under Artifacts, download `daily-muhurta-android-apk`.
7. Extract the artifact ZIP on your phone.
8. Tap `app-release.apk` and approve installation if Android asks.

## Important limitations at this stage
- This is a Flutter starter app, not a finished Panchang app.
- The screen intentionally shows dashes until a verified astronomy/Panchang engine is integrated.
- The current code includes weekday segment rules for Rahu, Yamaganda and Gulika, but no sunrise/sunset provider yet.
- Ads, notifications, native Android widget, cloud sync and public release configuration are not implemented.
- Do not publish this starter or rely on its blank timing fields for religious decisions.
