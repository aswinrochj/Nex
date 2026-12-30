# Database schema (v5)

Defined in `lib/core/database/tables.dart`, with Drift on SQLite. The file is encrypted, so ordinary SQLite tools cannot open it. See [Encryption](ARCHITECTURE.md#encryption).

## Conventions

| Topic | Rule |
|---|---|
| Primary keys | UUID v4 as `TEXT`, created by the app. Restoring a backup can therefore match records exactly. |
| Calendar dates | `TEXT`, `YYYY-MM-DD`. No time zone attached. |
| Times of day | `TEXT`, `HH:mm`, nullable. Null means "date only". |
| Instants | `INTEGER`, UTC milliseconds. Used for `created_at`, `updated_at`, `completed_at`, `changed_at`. |
| Enums | `TEXT` name. Reordering a Dart enum cannot corrupt data. Converters reject unknown names, also when a backup is restored. |
| Foreign keys | `PRAGMA foreign_keys = ON` on every connection. |

Dates and times are what the user typed, not instants. An interview at 10:00 stays at 10:00 if the phone changes time zone. The conversion to an instant happens only when a notification is scheduled.

Every table below also has `id` and, unless noted, `created_at` and `updated_at`.

## Record tables

**opportunities**: `name`, `organizer?`, `category`, `description?`, `registration_url?`, `website_url?`, `registered_on?` (date), `participation_type` (individual, team), `team_name?`, `project_title?`, `project_description?`, `status`

**team_members**: `opportunity_id` → opportunities, `name`, `position`

**milestones**: `opportunity_id` → opportunities, `title`, `description?`, `category`, `date`, `time?`, `state` (pending, completed, cancelled), `completed_at?`

**interviews** (one per application): `company`, `job_title`, `job_type`, `applied_on?` (date), `status`, `recruiter_contact?`, `preparation_notes?`, `follow_up_on?` (date)

**interview_rounds**: `interview_id` → interviews, `title`, `kind` (assessment, interview), `date`, `time?`, `mode` (online, in person, phone), `meeting_url?`, `venue?`, `state` (scheduled, completed, cancelled), `outcome` (pending, passed, failed)

**interview_checklist_items**: `interview_id` → interviews, `kind` (question, document), `label`, `is_done`, `position`

**events**: `name`, `category`, `person_or_organizer?`, `date`, `start_time?`, `end_time?`, `location?`, `link?`, `description?`, `recurrence` (none, daily, weekly, monthly, yearly), `recurrence_interval`, `recurrence_weekdays?` (bit mask), `recurrence_until?` (date), `leap_day_rule` (feb28, mar1)

**deadlines**: `title`, `description?`, `link?`, `category`, `date`, `time?`, `priority`, `status` (pending, in progress, completed, cancelled), `completed_at?`

**money_entries**: `amount` (in hundredths, always positive), `category` (also says whether it was spent or received), `date`, `note?`

**monthly_balances**: `month` (primary key, the first day of the month), `amount` (what was in the account when it began, in hundredths; can be negative). No `id` or timestamps. The current balance is not stored: it is this amount plus what was received minus what was spent.

## Shared tables

**notes**, **attachments** and **reminders** can belong to several record types. Each has one nullable foreign key per possible owner, and a `CHECK` that exactly one is set. SQLite can then cascade deletes itself, which a generic `owner_type` + `owner_id` pair would not allow.

| Table | Possible owners | Other columns |
|---|---|---|
| notes | opportunity, milestone, interview, round, event, deadline | `body` |
| attachments | opportunity, interview, event, deadline | `file_name`, `stored_name` (generated, never a path), `size_bytes`, `sha256` |
| reminders | opportunity, milestone, round, interview, event, deadline | see below |

**reminders**: `kind` plus the columns that kind uses:

- `daysBefore`: `amount`, `time`. Example: four days before, at 09:00.
- `minutesBefore`: `amount`. Only fires for records that have a time.
- `absolute`: `date`, `time`, `message?`. A custom reminder. It does not depend on the date of its record, so an opportunity or application as a whole can have one.

A `CHECK` requires the columns that each kind uses.

## System tables

**scheduled_notifications**: what the app has asked Android to deliver. `notification_id` (`INTEGER` primary key, never reused), `reminder_id`, `occurrence_date`, `fire_at` (instant), `signature` (everything that was handed to Android, to detect changes). Unique on (`reminder_id`, `occurrence_date`), which prevents duplicates. `reminder_id` is deliberately not a foreign key: the row has to outlive a deleted reminder until its Android alarm has been cancelled. Not included in backups.

**opportunity_status_history**, **interview_status_history**: record id (foreign key), `status`, `changed_at`. No `updated_at`.

**settings**: `key` (primary key), `value` (JSON), `updated_at`.

## Decisions worth knowing

1. **The registration deadline is a milestone, not a column on `opportunities`.** The form still shows a "Registration deadline" field, which edits the milestone of that category. Storing it twice would show it twice in the calendar and send two notifications. A partial unique index allows one per opportunity.
2. **Status changes are recorded.** Current status alone cannot give a shortlisting rate: an entry that was shortlisted and then rejected would no longer count as shortlisted.
3. **"Missed", "due today" and "overdue" are calculated, never stored.** Stored values would be wrong the next morning.
4. **An interview's result is its `status`; each round has its own `outcome`.** A third result field could contradict them.

## Deletes

| Deleting | Also removes |
|---|---|
| Opportunity | team members, milestones, notes, attachments, status history, and the milestones' notes and reminders |
| Interview | rounds, checklist items, notes, attachments, reminders, status history, and the rounds' notes and reminders |
| Milestone, round, event, deadline | its notes and reminders, and attachments where it has them |

Rows go by `ON DELETE CASCADE` in one transaction. After it commits, the app cancels the Android alarms and deletes the attachment files. A check at startup finishes that work if the app was killed in between.

## Indexes

- Every foreign key column.
- `date` on milestones, interview_rounds, events, deadlines and money_entries.
- `status` on opportunities, interviews and deadlines; `category` on opportunities.
- `fire_at` on scheduled_notifications.
- Partial unique: milestones(`opportunity_id`) where `category` is registration deadline.

## Migrations

| Version | Change |
|---|---|
| 1 | First release |
| 2 | `reminders` gains `opportunity_id` and `message`. SQLite cannot change a `CHECK`, so the table is rebuilt and its rows copied |
| 3 | `events` and `deadlines` gain `link` |
| 4 | Same tables. More opportunity categories: conference, fellowship, paper submission, webinar, placement. The new number makes older apps refuse such backups with a clear message |
| 5 | New tables `money_entries` and `monthly_balances`. New event category: contest |

Backups from every earlier version can be restored: missing columns and tables stay empty.

To change a table:

1. Raise `AppDatabase.currentVersion` and write the step in `migration`.
2. Export the new schema and regenerate the test helpers:

   ```bash
   dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
   dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
   ```

3. `test/core/migration_test.dart` then checks the upgrade from every earlier version. Add a test that upgrades a filled database.
4. Teach `BackupData.parse` to accept backups of the older version.
