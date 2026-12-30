# Architecture

## Layers

```
UI (screens, widgets)  →  Providers (Riverpod)  →  Repository interface  ←  Drift implementation
```

- **UI** shows state and forwards user actions. No queries, date rules or scheduling.
- **Providers** hold screen state and are the dependency injection mechanism. Tests override them.
- **Domain** has the rules: milestone status, recurrence, reminder times, analytics formulas. The record models are the immutable classes that Drift generates from the tables, so there is no second copy of each model to keep in step.
- **Repositories** in `data/` are an interface plus its Drift implementation. They return streams, so screens update when the data changes.

Notes, reminders and attachments are shared features: opportunities, interviews, events and deadlines all use them.

`AgendaItem` is the one model of "something on a date". The dashboard, the calendar and the notification scheduler all read it, so they cannot disagree about what happens when.

## Folders

```
lib/
  main.dart               Startup, and the background entry point for time zone changes
  app/                    MaterialApp, routes, navigation shell, theme
  core/
    database/             Tables, converters, Drift database
    domain/               LocalDate, LocalTime, RecordRef
    notifications/        Planner (what), scheduler (keeps Android in step), Android gateway
    security/             Key storage, encryption, app lock
    backup/               Format and validation, export and restore, automatic copies
    errors/ utilities/ widgets/
  features/
    dashboard/ calendar/ analytics/ search/ settings/
    opportunities/ milestones/ interviews/ events/ deadlines/
    money/                                      Balance, entries, limits, report
    smart_import/                               Reads the details of an event from pasted text
    agenda/ notes/ reminders/ attachments/      Shared by the features above
test/                     Mirrors lib/; support/ has the harness and sample data
integration_test/         The full flow, on a device
drift_schemas/            Exported schema of every released version
android/branding.properties   App name and application id
```

## Notifications

1. `planNotifications` turns records and their reminders into a list of notifications. It is pure Dart.
2. `NotificationScheduler.sync` compares that list with Android's pending notifications and with the `scheduled_notifications` table, then schedules, moves or cancels only what differs. Nothing else touches notifications, so there are no duplicates and nothing is left behind.
3. A sync runs at startup, when the app is opened again, after every change to a record, and after a restore.
4. After a reboot or app update, the plugin's boot receiver restores the alarms. After a change of time zone or clock, `TimeChangeReceiver.kt` starts a short background sync.

Custom reminders have their own date, time and message. The planner finds what they are about through `AgendaRepository.subjects`, because their record may have no date. They are silent once the record is done, rejected or withdrawn, like all others.

The "Upcoming reminders" screen and the Reminders section of each record show the scheduler's own plan (`NotificationScheduler.upcoming`), so they cannot differ from what will be delivered. The one-minute test in Settings goes through the same Android alarm as a reminder.

Custom reminders and those counted in minutes or hours use exact alarms if the user allows them, and fall back to inexact ones. Day-based reminders are always inexact, which saves battery.

## Smart Import

`extractDetails` turns a text into `ExtractedDetails`. It is pure Dart with fixed rules, and has no model, network access or side effects.

1. The text is evened out: spaces, quotes, chat formatting and abbreviations.
2. `findDates` finds every date and range, and the words next to each one decide what it is for. If those say nothing, the line above is used, for tables such as "Registration deadline" over a date.
3. A missing year is taken from the other dates in the text, then from the day of the week, then the next time that day comes. Every assumption is stored as a `doubt` that the review screen shows.
4. Unknown values stay null. A benefit is listed only if the text mentions it, and as "not confirmed" if the text says "may".

`ReviewScreen` lets the user correct everything. `ImportRepository` then saves through the same repositories as the forms, in one transaction. An opportunity's dates become milestones and the original text becomes a note, so reminders, the calendar, analytics, search and backups need no code of their own.

`Fingerprint.compare` looks for a record that may be the same, by name, organizer, date and link. "Add to it" only fills empty fields and adds new dates.

To improve the rules, add the text that was read wrongly to `test/features/smart_import_test.dart` first. That file also checks that no text of the maximum length takes long, because a careless pattern can take minutes.

## Daily and weekly alerts

These are ordinary events that repeat daily or on some weekdays. `AlertFormScreen` is a short form for them, and `AlertsScreen` lists them by their next start. There is no table or scheduler of their own, so the calendar, reminders, sharing and backups include them.

## Money

`MoneyBook` holds all entries and monthly balances, and calculates everything else: the balance, totals per category, what can be spent per day, and money that left without an entry. Nothing calculated is stored.

- Amounts are whole hundredths (paise), because decimal fractions cannot be added exactly.
- **The balance question.** `planBalanceQuestions` adds a notification for the 1st of the next months to the scheduler's plan, except where the balance is known. `BalanceQuestion` in the navigation shell asks when the app is opened. Both only start once the user has entered something under Money. The notification never contains an amount.
- **A balance entered late.** `setCurrent` works back to the start of the month from the entries made so far, so nothing counts twice. If the month already has a balance, the difference becomes an entry, which keeps the report equal to the account.
- **The pie chart.** Every category has a fixed colour. Slices also carry their icon and share, and the list below has every value, so the chart can be read without telling colours apart.
- The CSV export puts an apostrophe before text that a spreadsheet app would run as a formula.

## Info cards

`CardData` turns a record into what others may see. The card on screen, the QR code and the message all come from it, so they agree. It leaves out status, priority, notes, attachments, team members, recruiters and meeting links.

- The QR code holds the details as plain text, up to 450 bytes, so any camera app can read it without the app or a connection. It cannot open the designed card: that would need a web page, and the app has no server.
- The shared picture is the card widget itself, always in the light theme and at normal text size. It goes to the app the user picks through Android's share sheet, with the same details and the link as its message.

## Encryption

| Data | Encrypted with |
|---|---|
| Database | SQLite3 Multiple Ciphers (ChaCha20-Poly1305 per page), database key |
| Attachments, automatic copies, copy before a restore | `Sealer`, file key |
| Exported backup | `Sealer`, key from the user's password with Argon2id (64 MiB, 3 passes) |

- **Keys.** `KeyVault.kt` makes a random master key and stores it in `master.key`, encrypted with an AES-256-GCM key that Android's Keystore never releases. The database key and the file key are derived from it with HKDF-SHA256.
- **Sealer.** ChaCha20-Poly1305 with a new key for every item, derived from a random salt and the item's purpose. A changed, swapped or shortened item is refused.
- **A lost key is never replaced.** If the records are encrypted and the key cannot be read, `unlockStorage` throws `StorageLocked` and the app shows `RecoveryApp`. Only "Start over", confirmed twice, deletes anything.
- **Updates from before 0.4.0.** The first start encrypts a copy of the database, opens it with the key, compares it, and only then puts it in place of the original. Attachments and old copies follow in the background; until then they stay readable. The background task for time zone changes waits until this is done.
- **Temporary files.** Decrypted copies for other apps are deleted when the user comes back, and everything else in the cache folder at every start. Encrypted exports stay there for a day, because the app they were shared with may still be sending them.
- **App lock.** Optional. It covers the screen with `AppLockGate` after a minute in another app and asks Android for the fingerprint, face or screen lock. It protects against someone holding the unlocked phone; it is not what the encryption depends on, because reminders must be rescheduled without the user.

## Backup

- An export is a ZIP with `key.json` (the Argon2id settings), `records` and an `attachments/` folder. The last two are encrypted one by one, so nothing is written unencrypted first. Without the password, only the number and size of the attachments can be seen.
- "Records only" is readable JSON without attachments. The app warns about that before it writes one. Unencrypted ZIP and JSON backups of earlier versions can still be imported.
- The records are JSON with raw table rows with a `format` and `schemaVersion`. A file from a newer version is refused.
- A restore checks the whole file first, shows what is in it, saves a copy of the current state, and replaces everything in one transaction. If anything fails, nothing changes.
- Automatic copies are written 10 seconds after a change, when the app goes to the background, and at least daily while it is used. The newest five are kept. They are in app-private storage and only the same phone can open them, so uninstalling deletes them. Only exports survive that.

## Branding

`android/branding.properties` is the only place that defines the app name and application id. Gradle puts them in the APK, and Dart reads the name back at startup. The Dart package (`productivity_app`) and Kotlin namespace (`app.productivity`) are neutral and do not change with the brand.

## Packages

Exact versions are in `pubspec.lock`. These were added to the ones in the brief:

| Package | Why |
|---|---|
| qr | Calculates QR codes. The app draws them itself |
| package_info_plus | App name and version from the APK, so branding has one source |
| drift_flutter | Opens the database file on Android |
| flutter_timezone | `timezone` cannot detect the device's zone |
| url_launcher, open_filex | Open links and attachments |
| archive, crypto | ZIP backups and checksums |
| cryptography | ChaCha20-Poly1305, HKDF and Argon2id, in Dart |
| local_auth | Fingerprint, face or screen lock for the app lock |

### Compatibility findings

- `flutter_local_notifications` 23 needs `compileSdk 37`; Flutter's default is 36. It also needs core library desugaring. Both are set in `android/app/build.gradle.kts`.
- `sqlite3_flutter_libs` is end-of-life. Do not add it. `sqlite3` 3.x bundles SQLite through a build hook, which downloads it during the first build. The built app needs no network. `hooks` in `pubspec.yaml` selects the build with encryption; without it the app cannot open its own database.
- `local_auth` needs a `FlutterFragmentActivity` and an AppCompat theme.
- `flutter_secure_storage` was not used: by default it deletes its contents after an error, which here would mean losing every record.
- Android's `allowBackup` is off, and `data_extraction_rules.xml` excludes transfers to a new phone. The key cannot leave the phone, so a copy would be useless. The exported backup is how data moves to a new phone.

- Do not run `flutter test` or `flutter pub get` during a release build. They regenerate `GeneratedPluginRegistrant.java` with test plugins, and the build fails.

## Known limits

- **Alarm limit.** Some phones allow an app about 500 pending alarms. 250 are scheduled: the next one of every reminder, then the nearest of the others. The rest follow when the app is next opened.
- **Delivery is not guaranteed.** Battery optimisation on some phones delays or drops alarms. Settings says so.
- **Texts of scheduled reminders are not encrypted.** `flutter_local_notifications` keeps them in the app's private preferences, because Android must show them while the app is not running. "Hide details in notifications" leaves names and dates out.
- **Smart Import is a set of rules.** It reads English texts about one event. Unusual wording can put a date under the wrong heading, so the user checks every import.
- **Money knows only what the user enters.** The app has no connection to a bank, and one account is tracked.
- **A forgotten backup password cannot be recovered.**
- **A rooted or infected phone** can read whatever the running app can read.
- Before Android 13, turning on the app lock also blocks screenshots.
