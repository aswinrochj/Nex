# Development progress

An item is ticked only when it is implemented and tested. "Device" means the release APK on an Android 16 emulator.

## Phases

- [x] **1. Setup and UI foundation**: themes, navigation, configurable name, Nex icon
- [x] **2. Database**: 17 tables, constraints, cascades, exported schemas, migrations from every earlier version
- [x] **3. Opportunities and milestones**: search, filters, sorting, duplicate, team, links, timeline, notes, attachments
- [x] **4. Events, birthdays, deadlines**: recurrence including 29 February, priority, status
- [x] **5. Interviews**: several rounds, checklist, preparation notes, follow-up date
- [x] **6. Notifications**: defaults, custom reminders, exact alarms with fallback, reboot, time zone changes, hidden details, list of upcoming alerts, one-minute test
- [x] **7. Calendar**: month, week, day, filters by type
- [x] **8. Analytics**: calculated from the records, rates with their denominator
- [x] **9. Backup and restore**: automatic copies, ZIP and JSON export, share, import with preview, erase all
- [x] **Requested after the first release (0.2.0)**: custom reminders with a message on every record, alerts visible on each record and in one list, test alarm, name in the greeting
- [x] **Requested after 0.2.0 (0.3.0)**: info card on every record, QR code, sharing as a picture with a message and link, link field for events and deadlines
- [x] **Requested after 0.3.0 (0.4.0)**: records, attachments and automatic backups encrypted on the phone, exports encrypted with a password and restored in the app, optional app lock, recovery screen, no copies in Android's backup or phone transfer
- [x] **Requested after 0.4.0 (0.5.0)**: Smart Import, which reads the details of an event from pasted text with fixed rules, review before saving, duplicate check, five more opportunity categories
- [x] **Requested after 0.5.0 (0.6.0)**: Money, with the bank balance asked on the 1st of every month, spending and money received, a low balance warning, a report with a pie chart for a month, a year or all time, sharing as picture or CSV, spending limits, unrecorded spending. Daily and weekly alerts for contests on fixed weekdays
- [ ] **10. Testing and release**: see "Left to do"

## Acceptance criteria

| # | Criterion | Checked by |
|---|---|---|
| 1 | Create and manage hackathons | Widget tests, integration test |
| 2 | Unlimited milestones | Repository tests, integration test |
| 3 | Reminders for milestones | Scheduler tests, integration test |
| 4 | Birthdays and recurring events | Recurrence and form tests |
| 5 | Interviews with rounds | Repository and form tests |
| 6 | General deadlines | Repository and form tests |
| 7 | Calendar shows the right dates | Agenda and calendar tests |
| 8 | Analytics from the database | Test for each formula |
| 9 | Works offline | Integration test in airplane mode; no internet permission in the APK |
| 10 | Automatic backup | Service tests; seen working on the device |
| 11 | Manual JSON export | Service tests; the ZIP and the JSON export were saved and checked on the device |
| 12 | Import and restore | Tests with damaged and hostile files; imported with the file picker on the device |
| 13 | Attachments managed and backed up | Tests; added on the device; checksum in the exported ZIP checked |
| 14 | Notifications after a reboot | Device: delivered on the minute after a reboot, without opening the app |
| 15 | Migrations preserve records | Tests that upgrade databases of every earlier version with records in every table; earlier app versions updated on the device; version 1 backup restored |
| 16 | Critical tests pass | See below |
| 17 | Release APK | Builds, installs and runs |
| 18 | Data encrypted on the phone | Tests; device: after updating from 0.3.0 with data, all records and the attachment were there and a search of all app files found none of their text |
| 19 | Encrypted backup restored in the app | Tests with wrong passwords and altered files; device: exported, app data wiped, wrong password refused, right one restored everything |
| 20 | App lock | Widget tests; device with a PIN: locks at start and after a minute away. Not tried with a real fingerprint or face |

## Tests

- `flutter analyze`: no issues
- `flutter test`: 334 tests pass
- `integration_test/full_flow_test.dart`: passes on the emulator in airplane mode
- Performance, on a laptop with about 9,000 records: screens load their data in under 0.15 s, a full restore takes 1.3 s

Bugs that testing found, now fixed and covered by tests:

- The database accepted a reminder without its number of days or minutes.
- Two "Add" buttons shared a tag, which raised an error during screen changes.
- Calendar days were narrower than the recommended 48 px touch size.
- Opening Money from the notification on the 1st showed the month before.
- Moving an event to a time already past, or changing time zone, could leave the old alarm in place.

## Left to do

Needs a decision from the owner:

- [x] Name (Nex), application id (`app.nex.planner`) and icon
- [ ] Release signing key. The APK is signed with debug keys

Not checked yet:

- [ ] A real phone. Some manufacturers' battery savers delay or block reminders, which an emulator cannot show
- [ ] Smart Import with many real messages. It was tested with written examples of common kinds
- [ ] Android versions other than 16. The app is built for 7.0 and later
- [ ] Sharing a backup to an app that receives it. The app's side was seen working
- [ ] The app lock with a real fingerprint or face, and how long encryption takes on a slower phone with many large attachments
