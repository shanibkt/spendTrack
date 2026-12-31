# SpendTrack

**Your money. Your control.**

SpendTrack is a private, offline-first expense tracker for Android. It reads bank
and UPI SMS alerts on your phone and turns them into organized transactions,
budgets, and insights — with no account and no cloud. Internet is used only to
download app bug-fix updates (Shorebird); your financial data is never uploaded.

## Features

- Automatically detects Indian bank and UPI transactions from SMS, including new
  messages as they arrive (with your permission)
- Ignores OTP, promotional, pending, and personal messages
- Categories, monthly budgets, split tracking, and spending insights
- Manual entry for cash and anything SMS missed
- Add a missed transaction by pasting its bank SMS
- JSON backup/restore and CSV import/export
- Local-only SQLite storage with no account, analytics, or tracking

## Privacy

- No account or sign-up
- No servers, analytics, or tracking
- SMS is read and parsed only on the device; stored message text is redacted
- `android:allowBackup="false"` prevents automatic cloud backups of your ledger
- Delete all your data anytime from Settings

> **Note:** Currently focused on **Android** and **Indian bank / UPI SMS formats (INR)**.

## Getting Started

### Prerequisites

- Flutter SDK supporting Dart `^3.14.0`
- Android SDK & JDK 17 (for building/running on Android)

### Run Locally

```bash
git clone https://github.com/shanibkt/paisa_flow.git
cd spendTrack
flutter pub get
flutter run
```

### Run Checks

```bash
flutter analyze
flutter test
```

### Shorebird OTA Updates

`shorebird.yaml` contains the app's public Shorebird `app_id` (not a secret).
If you fork this project and want to publish your own builds with Shorebird,
replace `app_id` with your own app ID from `shorebird init` (or remove Shorebird
if you don't need OTA patches).

## Building a Release

1. Create an upload keystore and `android/key.properties`
   (`storePassword`, `keyPassword`, `keyAlias`, `storeFile`).
   Never commit the keystore or `key.properties`.
2. Run `flutter test` and `flutter analyze`.
3. Build the store release with `shorebird release android` so users can
   receive bug-fix patches. For a fix after release, run
   `shorebird patch android` — users get it automatically on next start.

Without `android/key.properties`, release builds fall back to debug signing
for local testing only and must not be published.

## Tech Stack

- **Flutter** & **BLoC** (`flutter_bloc`, `bloc_concurrency`)
- **SQLite** (`sqflite`) for on-device storage
- **Kotlin** layer for SMS inbox queries, broadcast receiving, and notifications
- **Shorebird** for optional over-the-air bug-fix patches

## Contributing

Issues and pull requests are welcome — especially new bank SMS templates
(please always **redact/anonymize** account numbers, phone numbers, UPI IDs,
and reference numbers before sharing sample SMS text).

## License

Licensed under the [MIT License](LICENSE).
