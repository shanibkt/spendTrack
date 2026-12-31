<p align="center">
  <img src="assets/logo/new%20logo.png" alt="SpendTrack logo" width="120" />
</p>

<h1 align="center">SpendTrack</h1>

<p align="center"><strong>Your money. Your control.</strong></p>

<p align="center">
  A private, offline-first expense tracker for Android that turns Indian bank
  and UPI SMS alerts into organized transactions, budgets, and insights —
  with no account and no cloud.
</p>

<p align="center">
  <img alt="Platform: Android" src="https://img.shields.io/badge/platform-Android-green" />
  <img alt="Built with Flutter" src="https://img.shields.io/badge/built%20with-Flutter-blue" />
  <img alt="Version 1.1.0" src="https://img.shields.io/badge/version-1.1.0-informational" />
  <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow" />
</p>

---

## 1. Project Introduction

Most expense trackers ask you to type in every payment by hand, or to hand
your financial life over to a cloud account. SpendTrack does neither.

SpendTrack reads the bank and UPI transaction alerts that already arrive on
your phone as SMS, parses them **entirely on your device**, and builds your
ledger automatically: debits, credits, transfers between your own accounts,
and refunds — categorized, budgeted, and summarized into insights. Cash and
anything SMS missed can be added manually in seconds.

There is no sign-up, no server, no analytics, and no ads. Your financial data
lives in a local database on your phone and is never uploaded. The only time
the app uses the internet is to download small bug-fix updates (via
Shorebird); your data is not part of that.

> **Current focus:** Android, and Indian bank / UPI SMS formats in INR (₹).

## 2. Screenshots and Preview

| Home | Transactions | Insights | Settings & Privacy |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" alt="SpendTrack home screen with monthly expenses, income, and net savings" width="200" /> | <img src="docs/screenshots/transactions.png" alt="SpendTrack transactions list with SMS-detected entries" width="200" /> | <img src="docs/screenshots/insights.png" alt="SpendTrack insights and analytics screen" width="200" /> | <img src="docs/screenshots/settings.png" alt="SpendTrack settings and privacy screen" width="200" /> |
| Monthly expenses, income, net savings, and cash-flow at a glance | Automatic SMS ledger with search and filters | Daily, weekly, monthly, and yearly spending analytics | SMS permission, tracking, theme, and backup controls |

*Screenshots taken from the app running on an Android emulator with sample data.*

## 3. Features

### Automatic SMS tracking

- Detects Indian bank and UPI transactions from SMS alerts, including new
  messages as they arrive — even when the app is closed (with your permission)
- Scans your inbox for past bank alerts when you set the app up, and
  re-checks for new messages when you open the app (frequency is configurable)
- Skips OTP, promotional, pending, and personal messages — only messages that
  parse as bank/UPI transactions become ledger entries
- Separately tracks transfers between your own accounts and refunds/cashback
  (both can be turned off in settings)
- Instant on-device notification when money is debited or credited; tap it to
  view the transaction
- Shows scan statistics (messages checked, transactions added, skipped,
  could-not-read) and the list of supported banks
- Add a missed transaction by pasting its bank SMS into the app

### Manual entry and organization

- Add cash and other manual expenses/income with a custom numeric keypad
- Search and filter transactions by type (expenses, income, transfers, refunds)
- Edit, recategorize, and add notes to any transaction
- Manage your own categories with icons

### Budgets and insights

- Monthly category budgets with progress tracking and near-limit alerts
- Home dashboard: monthly expenses vs. income, net savings, and a 7-day
  income-vs-expenses cash-flow view
- Insights: daily / weekly / monthly / yearly spend, average daily
  expenditure, and monthly savings rate — computed strictly from on-device records

### Data, backup, and customization

- Local-only SQLite storage; no account, analytics, or tracking
- JSON backup/restore and CSV import/export, so your data is never locked in
- Light, dark, and system theme modes; configurable currency formatting
- Delete all your data anytime from Settings

## 4. Technology Stack

| Layer | Technology |
| --- | --- |
| App framework | [Flutter](https://flutter.dev) (Dart SDK `^3.14.0`) |
| State management | BLoC — `flutter_bloc`, `bloc_concurrency`, `equatable` |
| Local storage | SQLite via `sqflite`; `shared_preferences` for settings |
| Native Android layer | Kotlin — SMS inbox queries, broadcast receiver for live SMS capture, and notifications |
| UI | Material UI, `flutter_screenutil` for responsive sizing, `intl` for currency/date formatting |
| Files & sharing | `file_picker`, `share_plus`, `path_provider` |
| Over-the-air bug-fix updates | [Shorebird](https://shorebird.dev) code push |
| Testing | `flutter_test`, `sqflite_common_ffi`, `flutter_lints` |

Money is stored as integer paise to avoid floating-point rounding errors.
SMS parsing exists in two places that must stay in sync: a Dart parser
(`sms_parser_engine.dart`) for inbox scans and a Kotlin parser
(`NativeSmsParser.kt`) for live capture and notifications when the app is closed.

## 5. Download and Installation

SpendTrack is not on the Google Play Store yet. Until the store release is
ready, you can build and install it from source:

```bash
git clone https://github.com/shanibkt/paisa_flow.git
cd paisa_flow
flutter pub get
flutter build apk --release
```

Then install the generated APK
(`build/app/outputs/flutter-apk/app-release.apk`) on your Android phone, for
example with:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

**Requirements**

- An Android phone that receives your bank/UPI SMS alerts
- SMS permission granted in the app for automatic tracking (manual entry and
  paste-an-SMS work without it)
- Indian bank / UPI SMS formats (INR) for automatic detection

## 6. Permissions and SMS Access Explanation

SpendTrack asks for the minimum permissions its core feature needs:

| Permission | Why it is needed |
| --- | --- |
| `READ_SMS` | To scan your existing inbox for past bank/UPI alerts when you set up automatic tracking, and to check for new alerts when you open the app. |
| `RECEIVE_SMS` | To detect a new bank/UPI alert the moment it arrives, including when the app is closed, so the transaction and its notification appear right away. |
| `POST_NOTIFICATIONS` | To show the on-device "money debited/credited" notification. Optional — tracking works without it. |
| `INTERNET` | Only to download Shorebird bug-fix patches for the app itself. No user or financial data is ever uploaded. |

How SMS access works in practice:

1. You grant SMS permission from the app's onboarding or Settings screen.
   Nothing is read before that.
2. Messages are checked **on your phone** against known bank/UPI sender and
   message patterns. Messages that do not parse as transactions (OTPs,
   offers, personal texts) are skipped and never become ledger entries.
3. Only the parsed transaction — amount, merchant/category, date, account
   suffix, and a redacted copy of the message text (long digit sequences such
   as OTP codes and full account numbers are masked) — is stored, in the
   app's private local database.
4. You can pause automatic tracking, change how often messages are checked,
   or revoke the permission in Android Settings at any time. Manual entry
   keeps working either way.

SpendTrack is not a messaging app and never sends SMS.

## 7. Privacy and Data Handling

- **No account, no cloud.** There is no sign-up and no server. Your ledger
  exists only on your phone.
- **No analytics, ads, or tracking SDKs.** Nothing about your usage or
  finances leaves the device.
- **On-device parsing.** SMS is read and parsed locally; stored message text
  is redacted before it is saved.
- **No automatic cloud backup.** The app sets `android:allowBackup="false"`,
  so Android does not copy your ledger to cloud backups.
- **You control exports.** Backups (JSON) and exports (CSV) are created only
  when you ask, and shared only where you choose. ⚠️ These files are
  **plain text** and contain your financial history — store and share them
  carefully, like a bank statement.
- **Delete anytime.** "Delete All My Data" in Settings wipes the local
  database. Uninstalling the app removes its data as well.
- **Updates.** Shorebird patches download app code fixes only; they never
  upload your data.

## 8. Getting Started (Developer Setup)

### Prerequisites

- Flutter SDK supporting Dart `^3.14.0`
- Android SDK and JDK 17 (for building/running on Android)
- An Android emulator or device (SMS features need a device/emulator that
  can receive SMS)

### Run locally

```bash
git clone https://github.com/shanibkt/paisa_flow.git
cd paisa_flow
flutter pub get
flutter run
```

### Run checks

```bash
flutter analyze
flutter test
```

The test suite covers the SMS parser engine, local database services, and
BLoC/UI regressions.

### Building a release

1. Create an upload keystore and `android/key.properties`
   (`storePassword`, `keyPassword`, `keyAlias`, `storeFile`).
   Never commit the keystore or `key.properties`.
2. Run `flutter test` and `flutter analyze`.
3. Build the store release with `shorebird release android` so users can
   receive bug-fix patches. For a fix after release, run
   `shorebird patch android` — users get it automatically on next start.

Without `android/key.properties`, release builds fall back to debug signing
for local testing only and must not be published.

### Shorebird OTA updates

`shorebird.yaml` contains the app's public Shorebird `app_id` (not a secret).
If you fork this project and want to publish your own builds with Shorebird,
replace `app_id` with your own app ID from `shorebird init` (or remove
Shorebird if you don't need OTA patches).

## 9. Project Structure

```text
spendTrack/
├── android/                  # Android app (Kotlin native layer)
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── kotlin/com/spendtrack/app/
│           ├── MainActivity.kt          # Flutter host + SMS platform channel
│           ├── SmsBroadcastReceiver.kt  # Live SMS capture when app is closed
│           ├── NativeSmsParser.kt       # Kotlin SMS parser (notifications)
│           └── NotificationHelper.kt    # Transaction notifications
├── assets/logo/              # App logo
├── docs/screenshots/         # README screenshots
├── lib/
│   ├── main.dart             # App entry point
│   ├── core/                 # Theme and BLoC providers
│   ├── data/models/          # Transaction, budget, category, SMS models
│   ├── service/local_service/
│   │   ├── app_database.dart            # SQLite schema and migrations
│   │   ├── sms/                         # Dart SMS parser + Android channel
│   │   ├── sms_tracking/                # Scan, dedupe, and tracking logic
│   │   ├── dashboard/  insights/  budget/  category/  transaction/
│   │   └── settings/                    # Backup/restore and preferences
│   ├── ui/
│   │   ├── pages/            # Home, Transactions, Budgets, Insights,
│   │   │                     # Settings, Add Expense, SMS Tracking,
│   │   │                     # Categories, Onboarding, Transaction Detail
│   │   └── widgets/          # Shared UI components
│   └── util/                 # Constants, routing, money math, SMS redaction
├── test/                     # Parser, database, and BLoC/UI tests
├── pubspec.yaml
├── shorebird.yaml
└── README.md
```

## 10. Roadmap

Planned and in-progress work (order may change):

- [ ] Google Play Store release, including the SMS-permission declaration
      for SMS-based money management
- [ ] More bank and UPI SMS templates, driven by anonymized samples from users
- [ ] Password-encrypted backup files
- [ ] Recurring transactions and subscription tracking
- [ ] Richer insights: category trends and month-over-month comparisons
- [ ] Home-screen widget with monthly spend at a glance

Have an idea? Open an issue — see [Contributing](#11-contributing).

## 11. Contributing

Issues and pull requests are welcome.

1. Fork the repository and create a branch for your change.
2. Make your change, keeping the existing BLoC + local-service structure.
3. Run `flutter analyze` and `flutter test` before opening a pull request.
4. Describe what changed and how you tested it.

**New bank SMS templates** are especially welcome. Two things to know:

- ⚠️ Always **redact/anonymize** sample SMS text before sharing it — remove
  account numbers, phone numbers, UPI IDs, and reference numbers.
- The parser exists twice (Dart: `sms_parser_engine.dart`, Kotlin:
  `NativeSmsParser.kt`). Template changes must be made in **both** places,
  with a test case in `test/sms_parser_engine_test.dart`.

## 12. License and Contact

SpendTrack is licensed under the [MIT License](LICENSE).

- **Author:** Shanib K T ([@shanibkt](https://github.com/shanibkt))
- **Issues & feature requests:** [GitHub Issues](https://github.com/shanibkt/paisa_flow/issues)

---

<p align="center"><em>Your money. Your control. Your phone only.</em></p>
