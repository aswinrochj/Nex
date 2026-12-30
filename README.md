# Nex

![Five Nex screens: home, a hackathon, the calendar, an info card with a QR code, and analytics](docs/screenshots/overview.png)

An offline Android app for tracking hackathons, internships, interviews, events, birthdays, deadlines and your money. No account and no server: records stay on the phone.

What works, what was tested and what is left: [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md).

## Screenshots

The records shown are made up.

<p align="center">
  <img src="docs/screenshots/home.png" width="250" alt="Home: what is next, counts and quick add">
  <img src="docs/screenshots/detail.png" width="250" alt="A hackathon with its timeline">
  <img src="docs/screenshots/calendar.png" width="250" alt="Calendar with the plans for a day">
</p>

<p align="center">
  <img src="docs/screenshots/qr.png" width="250" alt="Info card with a QR code to share">
  <img src="docs/screenshots/analytics.png" width="250" alt="Analytics: counts and success rates">
</p>

## Smart Import

Paste a message, email or announcement about an event, and Nex fills in the details for you.

1. Open **Smart Import** from Home or from the top of Opportunities.
2. Paste the text and press **Find details**.
3. Check the result, correct what is wrong, and press **Save**. Nothing is saved before that.

What it looks for:

- Name, organizer, category, topics and location
- Dates and times: the event, registration, submission, interviews, results
- Links and contacts
- Eligibility, team size, fees, prizes, and support such as travel or accommodation

What it does with them:

- Marks what it is not sure about, such as a date without a year, and leaves out what the text does not say.
- Sets your default reminders for the dates.
- Tells you if you may already have the event. You can add to that entry or save a separate one.
- Keeps the original text as a note, unless you turn that off.

It uses fixed rules, not an AI model. There is nothing to download, it works offline, and the text stays on the phone. It reads English text about one event at a time, and unusual wording can be read wrongly, so compare the result with the text. How it works: [Architecture](docs/ARCHITECTURE.md#smart-import).

## Money

New in 0.6.0. Keep track of your bank balance and what you spend. Open **Money** from Home.

- **Balance.** Enter what is in your account once. After that, Nex asks again on the 1st of every month, with a notification and when you open the app.
- **Spending and money received.** Add the amount, what it was for, a category and the date. The balance is worked out as you go.
- **Low balance.** Below ₹100 the Money page and the card on Home turn red. You can change the amount or turn it off.
- **Report.** A pie chart of where the money went, for a month, a year or all time, with the balance, the largest amounts and a comparison with the month before. Share it as a picture or as a spreadsheet file (CSV).
- **Limits.** Set the most you want to spend in a month, in total or per category, and see how much is left for each day.
- **Forgotten spending.** If the new balance does not match your entries, Nex tells you how much is missing.

Nex is not connected to your bank. It knows only what you enter, and that is encrypted on the phone like everything else. Rupees are the default; you can choose another currency.

## Daily and weekly alerts

New in 0.6.0. For contests that take place on the same days every week, such as every Wednesday and Saturday, or for something you do every day.

1. Open **Daily and weekly alerts** from Home and press **Add alert**.
2. Choose "Every week" and the days, or "Every day", and the start time.

Nex reminds you 15 minutes before and at the start, every time. You can change that for each alert. They are also in the calendar. Allow precise timing in Settings, or Android may deliver them late.

## Install

1. On the phone, download the APK from the [latest release](https://github.com/aswinrochj/Nex/releases/latest).
2. Open it and, if Android asks, allow installing from that app.

Needs Android 7.0 or later. To update, install the new version over the old one. Do not uninstall first, because that deletes your records.

## Build requirements

- Flutter 3.47.2 or later (stable channel)
- Android SDK with platform 37, and its licences accepted: `flutter doctor --android-licenses`
- A phone or emulator with Android 7.0 (API 24) or later

The first build needs internet access to download Gradle, the Android NDK and libraries. The app itself never does.

## Run

```bash
flutter pub get
flutter run
```

After changing the tables in `lib/core/database/tables.dart`, regenerate the Drift code, and see [Migrations](docs/DATABASE_SCHEMA.md#migrations):

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Check

```bash
flutter analyze
flutter test
```

The full flow on a device, with the real database and notifications. **It erases the app's data, so use an emulator:**

```bash
flutter test integration_test/full_flow_test.dart -d emulator-5554
```

## Build an APK

```bash
flutter build apk --release
```

The file is `build/app/outputs/flutter-apk/app-release.apk`. For a smaller file per processor type, add `--split-per-abi`.

It is signed with debug keys. That is fine for installing it yourself, but not for publishing. Set up [release signing](https://docs.flutter.dev/deployment/android#sign-the-app) before you rely on the app: Android only installs an update that has the same signature, and uninstalling deletes your records.

## Change the name or application id

Edit `android/branding.properties` and rebuild. Nothing else needs to change. Android treats a new application id as a different app with empty data, so export a backup before you change it.

The version is `version` in `pubspec.yaml`. The launcher icon is in `android/app/src/main/res/`; `branding/` has the SVG and a 512 px PNG for a store listing.

## Your data

- Records, attachments and automatic backups are encrypted in the app's private storage. The key cannot leave the phone. Uninstalling the app deletes everything, including the automatic backups.
- Export a complete backup regularly under Settings > Backup and restore, and keep it somewhere other than the phone. You choose a password for it. To get the data back, on this phone or a new one, choose "Import a backup" there and enter the password. **A forgotten password cannot be recovered.**
- "Export records only" makes a file that anyone can read.
- Settings > App lock asks for your fingerprint, face or screen lock to open the app.
- Every record has a Reminders section that shows when it will alert you and lets you add your own reminder. All of them are listed under Settings > Upcoming reminders, where you can also send yourself a test.
- "QR code and sharing" on a record makes a card with a QR code that you can send with WhatsApp or any other app. Your status, notes and attachments are not on it.
- Reminders need the notification permission. Custom and "1 hour before" reminders are only punctual if you also allow precise timing in Settings.

## Documentation

- [Architecture](docs/ARCHITECTURE.md): layers, notifications, encryption, backup, known limits
- [Database schema](docs/DATABASE_SCHEMA.md): tables, the reasons behind them, migrations

## Licence

[MIT](LICENSE). The libraries that Nex uses have their own licences.
