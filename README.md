<p align="center">
  <img src="assets/images/campus-connect-logo.png" alt="Campus Connect logo" width="80">
</p>

<h1 align="center">Campus Connect</h1>

<p align="center">Class schedules, campus events, Lost &amp; Found, past papers, and student support in one app.</p>

Campus Connect is a student project for COMSATS University Islamabad, Wah Campus. It uses Flutter for Android and web, with Supabase for authentication, PostgreSQL, and file storage. Guests can explore campus information. Signed-in students can save their class section, contribute listings and papers, and track feedback.

[Features](#features) · [Quick start](#quick-start) · [Architecture](#architecture) · [Verification](#verification) · [Contributors](#contributors)

## Features

| Area | What students can do |
| --- | --- |
| **Home** | See the next class for the selected section, today's schedule, and upcoming campus events. Open the relevant timetable day or event directly from the dashboard. |
| **Accounts and profile** | Create an account, sign in, recover a password, edit a display name, and save or change a class section. Guests can pick a temporary section. |
| **Timetable** | Browse the weekly schedule by section and weekday, with room, instructor, and class times. Home and Timetable use campus time (`Asia/Karachi`). |
| **Lost & Found** | Search listings and filter by status or category. Signed-in students can view poster contact details, report items with photos, and edit, resolve, or delete their own listings. |
| **Events** | Browse upcoming and past events, check the venue and organiser, and save an event to a calendar using an `.ics` file. |
| **Past Papers** | Search published records by subject or teacher and filter by semester or exam type. Signed-in students can download PDFs and manage their own uploads. |
| **Help & Feedback** | Read FAQs as a guest. Sign in to submit an issue, suggestion, or question and see the status of your submissions. |

The five main tabs are **Home**, **Timetable**, **Lost & Found**, **Events**, and **Papers**. The account menu opens sign-in or Profile and provides access to Help & Feedback.

## Quick start

Use Git, Flutter 3.32.8 with Dart 3.8.1 or a compatible newer SDK, and Microsoft Edge or Chrome. Android development also requires the Android SDK and a device or emulator.

```powershell
git clone https://github.com/junaid-devv/campus-connect.git
cd campus-connect
flutter pub get --enforce-lockfile
```

### Connect Supabase

1. Obtain the development project URL and publishable key from the project lead, or set up a separate Supabase project.
2. For a new project, apply the [nine SQL migrations](supabase/migrations) in filename order. Follow the [Supabase setup guide](docs/SUPABASE_SETUP.md) to configure email delivery and redirect URLs for sign-up and password recovery.
3. Copy [the configuration template](config/supabase.example.json) and replace both placeholders with the project's client values.

   ```powershell
   Copy-Item config/supabase.example.json config/supabase.local.json
   ```

   The app reads `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` at build time. Git ignores `config/supabase.local.json`. Store service-role credentials and database passwords in backend administration tools.

### Run on web or Android

```powershell
# Microsoft Edge
flutter run -d edge --web-port 5000 --dart-define-from-file=config/supabase.local.json

# Android with an emulator or device connected
flutter devices
flutter run -d ANDROID_DEVICE_ID --dart-define-from-file=config/supabase.local.json
```

Chrome users can substitute `-d chrome`. For Android, replace `ANDROID_DEVICE_ID` with the identifier from `flutter devices`. Open the same web address approved in Supabase Auth, such as `http://localhost:5000/`, when testing sign-up and recovery.

### Try the app with sample data

On a development project, run [the optional seed](supabase/seed.sql) to add fictional classes and events. Select a demo section and open Home or Timetable. Use a confirmed test account to report a sample item and upload an original or permitted sample PDF. Open the two tabs as a guest to see the public listing and published paper metadata. Sign in to test item contact access and PDF downloads.

## Architecture

Flutter screens call feature services, which query Supabase and return typed Dart models. Provider shares account, profile, and section state across screens. Home reuses the same timetable and events services as their dedicated tabs. PostgreSQL stores the actual Lost & Found listings and paper metadata, including the data used for search and filters. Supabase Storage holds item photos, event posters, and uploaded PDFs.

| Path | Responsibility |
| --- | --- |
| [`lib/main.dart`](lib/main.dart), [`lib/app.dart`](lib/app.dart) | Application entry point, backend initialisation, and session routing |
| [`lib/core/`](lib/core), [`lib/navigation/`](lib/navigation) | Shared theme, logo and widgets, campus time, and the five-tab shell |
| [`lib/features/`](lib/features) | Feature screens, typed models, and services for Home, Auth, Profile, and the five service modules |
| [`supabase/`](supabase) | Schema, access policies, search functions, optional fixtures, and demo assets |
| [`test/`](test) | Widget and service tests for shared and feature behavior |

### Accounts and access

- **Guest sessions** can browse section schedules, events, item listings, published paper metadata, and FAQs.
- **Signed-in sessions** can access item contact details and published PDFs. Students manage their own profile, listings, and uploads, and can see their own feedback history.
- **Project administrators** manage official sections, schedules, events, and feedback status through the Supabase Dashboard.

PostgreSQL row-level security enforces access to records. The Lost & Found image and Past Papers PDF buckets are private, with separate read and ownership policies. The app uses email and password for sign-in. The university registration number is stored in the student's profile and used to match eligible sections. Registration-number sign-in would require an official mapping between registration numbers and verified accounts. [Database schema and policies](docs/DATABASE_SCHEMA.md)

## Verification

```powershell
flutter analyze
flutter test
flutter build web --release --dart-define-from-file=config/supabase.local.json
```

The Flutter test suite covers guest navigation and sign-in prompts, registration parsing, PDF validation, campus-time calculations, and database search requests. The [testing checklist](docs/TESTING_CHECKLIST.md) records live checks and the remaining email-delivery and Android callback verification. Release web files are generated in `build/web/`.

## Contributors

**Muhammad Junaid owns the overall app**, including Home, sign-in and onboarding, Profile, shared branding and components, navigation, backend configuration, and final integration. Junaid also owns the Help & Feedback module. The [shared integration PR](https://github.com/junaid-devv/campus-connect/pull/6) wired the screens together, and the [final merge PR](https://github.com/junaid-devv/campus-connect/pull/7) brought the complete app into `main`.

| Contributor | Responsibility | Merged contribution |
| --- | --- | --- |
| [Muhammad Junaid](https://github.com/junaid-devv) | Shared app, Home dashboard, and Help & Feedback | [Feedback #4](https://github.com/junaid-devv/campus-connect/pull/4) · [Integration #6](https://github.com/junaid-devv/campus-connect/pull/6) |
| [Abdullah](https://github.com/m-abdullah-amir) | Lost & Found | [PR #5](https://github.com/junaid-devv/campus-connect/pull/5) |
| [Uswa](https://github.com/Uswasajjad246) | Section-wise Timetable | [PR #2](https://github.com/junaid-devv/campus-connect/pull/2) |
| [Fassih](https://github.com/fasih-kazmi) | Events | [PR #1](https://github.com/junaid-devv/campus-connect/pull/1) |
| [Khansa](https://github.com/Khansa179) | Past Papers | [PR #3](https://github.com/junaid-devv/campus-connect/pull/3) |

`main` holds the integrated application and `develop` is the team integration branch. Module PRs target `develop` so each contributor's work can be reviewed before it reaches `main`. [Team responsibilities](docs/TEAM_RESPONSIBILITIES.md) · [GitHub workflow](docs/GITHUB_WORKFLOW.md)

## Project guides

- [Supabase setup](docs/SUPABASE_SETUP.md) and [database schema](docs/DATABASE_SCHEMA.md)
- [Project plan](docs/PROJECT_PLAN.md) and [UI design guide](docs/UI_DESIGN_GUIDE.md)
- [Testing checklist](docs/TESTING_CHECKLIST.md), [Flutter concepts](docs/FLUTTER_CONCEPTS.md), and [viva guide](docs/VIVA_GUIDE.md)
