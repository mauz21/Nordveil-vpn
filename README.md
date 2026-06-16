# NordVeil VPN

NordVeil is a production-oriented Flutter VPN app shell with a commercial dark design system, BLoC state management, `go_router` tab navigation, secure storage, and native VPN service abstraction points for Android and iOS.

## Project Structure

```text
lib/
|-- core/
|   |-- constants/
|   |   |-- app_colors.dart
|   |   |-- app_dimensions.dart
|   |   `-- app_text_styles.dart
|   |-- di/
|   |   `-- injection.dart
|   |-- router/
|   |   `-- app_router.dart
|   |-- theme/
|   |   `-- app_theme.dart
|   `-- utils/
|       |-- error_handler.dart
|       |-- string_extensions.dart
|       `-- validators.dart
|-- data/
|   |-- models/
|   |   |-- server_model.dart
|   |   |-- user_model.dart
|   |   `-- vpn_status_model.dart
|   |-- repositories/
|   |   |-- server_repository.dart
|   |   `-- vpn_repository.dart
|   `-- services/
|       |-- native_vpn_service.dart
|       |-- storage_service.dart
|       |-- vpn_exception.dart
|       `-- vpn_service.dart
|-- presentation/
|   |-- blocs/
|   |   |-- server/
|   |   |-- settings/
|   |   `-- vpn/
|   |-- screens/
|   |   |-- account/
|   |   |-- home/
|   |   |-- onboarding/
|   |   |-- server_list/
|   |   |-- settings/
|   |   |-- splash/
|   |   |-- stats/
|   |   `-- subscription/
|   `-- widgets/
`-- main.dart
```

## Setup Instructions

1. Install Flutter stable and platform tooling:

```bash
flutter doctor
```

2. Install packages:

```bash
flutter pub get
```

3. Run static analysis and tests:

```bash
flutter analyze
flutter test
```

4. Launch the app:

```bash
flutter run
```

Debug builds register `MockVpnService` through `get_it`, so the app can be developed without native VPN engine work. Release builds register `NativeVpnService`.

## Routing

Routing is centralized in `lib/core/router/app_router.dart`.

- Bottom-tab routes use `StatefulShellRoute.indexedStack`.
- `AppShell` owns the custom bottom navigation.
- `/subscription` and `/account` are pushed outside the tab shell.
- Splash resolves first-launch onboarding before entering the shell.

## Native VPN Integration Guide

Flutter calls native code through this MethodChannel:

```text
com.nordveil.app/vpn
```

The Dart implementation lives in `lib/data/services/native_vpn_service.dart`.

### Methods to Implement

#### `connect(config Map)`

Called with:

```json
{
  "id": "us-nyc-01",
  "host": "104.21.44.12",
  "countryCode": "US",
  "protocol": "WireGuard",
  "serverGroup": "americas"
}
```

Native work:

- Validate VPN permission and entitlement.
- Build the tunnel configuration for the selected protocol.
- Start the VPN tunnel.
- Start foreground or background protection where required.
- Return success only after the native tunnel has accepted the config.
- Throw a platform error with a stable error code for user-actionable failures.

#### `disconnect()`

Native work:

- Stop the active VPN tunnel.
- Tear down foreground or background workers.
- Clear native session state.
- Return success after the tunnel has stopped.

#### `getStatus()`

Return a map compatible with `VpnStatusModel.fromJson()`:

```json
{
  "state": "connected",
  "connectedServer": {
    "id": "us-nyc-01",
    "countryName": "United States",
    "countryCode": "US",
    "cityName": "New York",
    "flagEmoji": "US",
    "serverLoad": 42,
    "ping": 36,
    "isPremium": false,
    "isRecommended": true,
    "protocol": "WireGuard",
    "ipAddress": "104.21.44.12",
    "serverGroup": "americas"
  },
  "sessionDurationSeconds": 120,
  "bytesDownloaded": 52428800,
  "bytesUploaded": 8388608,
  "currentIp": "104.21.44.12",
  "connectionTime": "2026-06-15T10:00:00.000"
}
```

Valid `state` values:

- `disconnected`
- `connecting`
- `connected`
- `disconnecting`
- `error`

### Android Notes

Current files:

- `android/app/src/main/kotlin/com/nordveil/nordveil_vpn/MainActivity.kt`
- `android/app/src/main/kotlin/com/nordveil/nordveil_vpn/NordVeilVpnService.kt`
- `android/app/src/main/AndroidManifest.xml`

Native developer tasks:

- Replace MethodChannel stubs in `MainActivity.kt`.
- Implement tunnel startup in `NordVeilVpnService`.
- Integrate the selected native engine, such as WireGuard Android SDK or OpenVPN for Android.
- Handle `VpnService.prepare(...)` permission flow.
- Implement a foreground service notification for long-running VPN sessions.
- Persist native tunnel state so `getStatus()` survives process recreation.

### iOS Notes

Current file:

- `ios/Runner/AppDelegate.swift`

Native developer tasks:

- Replace MethodChannel stubs in `AppDelegate.swift`.
- Add and configure Network Extension targets.
- Implement `NETunnelProviderManager` setup and tunnel start/stop.
- Add required Apple capabilities and provisioning profiles.
- Return normalized status maps to Flutter.

## Screenshots

Placeholder:

- Splash
- Onboarding
- Home connected
- Server selection
- Usage and stats
- Settings
- Subscription

## Build And Release

### Android

1. Configure application id, version code, version name, and signing in `android/app/build.gradle`.
2. Create or configure a release keystore.
3. Verify release mode uses `NativeVpnService`.
4. Run:

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release
```

5. Upload the generated `.aab` from `build/app/outputs/bundle/release/`.

### iOS

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Configure bundle id, signing team, capabilities, and Network Extension targets.
3. Verify entitlements for VPN and background behavior.
4. Run:

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build ipa --release
```

5. Upload through Xcode Organizer or Transporter.

## Quality Checklist

Before release:

- `flutter analyze` passes.
- `flutter test` passes.
- Native VPN permission flows are verified on physical Android and iOS devices.
- Kill switch, DNS leak protection, and reconnect behavior are tested by native QA.
- App Store and Play Store privacy disclosures match the native VPN implementation.
