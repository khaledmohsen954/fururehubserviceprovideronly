# FutureHube

Flutter application for Future Hub service-station attendants on Android and iOS.

## Implemented checkpoints

The app opens on the welcome screen using the provider design from Figma. The language selector switches between Arabic, English and Urdu, applies the reading direction and remembers the selection. Arabic is the first-launch default.

The foundation includes named routes, GetIt dependency injection, a Cubit with Equatable state for language changes, responsive theme tokens, form and OTP fields, and shared loading, empty, error and retry widgets.
The v2 authentication flow validates Saudi mobile numbers locally, signs in with the mobile number and password, stores the Sanctum token, and loads the employee profile. It restores existing sessions, supports selecting a provider account if the server offers choices, and clears the token at sign-out. First-login activation and password recovery require the additional backend contract.

The authenticated workspace has Home, Orders, Reports and More tabs. Home loads assigned branches and recent fuel orders. Orders supports paginated fuel, product and service lists, pending status filtering, pull-to-refresh and live order details. Reports requests daily fuel/service totals or the employee product-order report for the selected period. Scanning a QR or typing its code opens a matching fuel order or shows the vehicle, assigned drivers and fuel details returned by v2.

Attendants can create fuel orders after choosing an assigned driver, compatible fuel and quantity or price. Fuel, product and service orders support receipt, cancellation, completion code delivery and OTP confirmation. The normal fuel flow checks the vehicle plate before OTP, then uploads the original pump photo and a separately timestamped copy. If the upload fails, the attendant can reopen that order and retry the photo independently of completion.

The collection supplies request shapes and no authenticated response examples. Odometer checks run when requested by vehicle flags. The v2 creation body carries only driver, vehicle, fuel, quantity and total price. Short orders can be created, while reference-only completion awaits confirmation of its v2 contract. Account activation/recovery, profile changes, notifications, support, account deletion and an NFC tag encoding are outside the supplied collection. No credentials are stored in the repository.

## Review the new screens

The Android debug artifact includes a **Design preview** button on the welcome screen. It opens the activation and password-recovery journeys, account editor and photo picker, notifications, rewards, support, policy, deletion and short-order outcome designs without a station account. The empty and sample states for rewards and notifications can be switched from the top menu. Sample data is labelled. Draft forms remain on the device and do not submit account, support or order changes. Legal text and support channels shown in the design require editorial approval.

To open the same review build locally, run `flutter run --dart-define=FUTUREHUB_UI_PREVIEW=true`. The gallery is debug-only. Normal sign-in, scanning and order execution still use their existing authenticated routes.

## Run

Use Flutter **3.50.1** with its bundled Dart **3.14.0**. The SDK version is pinned in `.fvmrc` and dependencies in `pubspec.lock`.

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter run
```

## API configuration

The base origin is taken from the supplied Service Provider v2 Postman collection. To run against an authorized staging environment, pass its HTTPS origin with `--dart-define=FUTUREHUBE_API_ORIGIN=https://your-staging-host.example`. The client appends `/api/v2/service-providers/`, sends the selected language, and attaches a token from secure storage on authenticated requests. On a 401 response it invalidates only the session that made that request. At startup, the app requests the employee profile only when a stored token exists.

## Structure

- `lib/core/` contains routing, network and session handling, validators, theming, translations and shared widgets.
- `lib/layout/global/` contains the welcome screen and language settings.
- `i18n/` contains complete Arabic, English and Urdu string tables.
- `test/` contains network, validator, localization and responsive navigation tests.

## Mobile checks

GitHub Actions runs analysis and tests, builds the debug APK and iOS simulator app, and launches both on virtual devices. The Android smoke check waits for the Arabic sign-in action on the welcome screen. The run artifacts contain the installable Android debug APK and a startup screenshot for each platform. Local iOS builds require macOS and Xcode.
