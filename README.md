# Campus Connect

Campus Connect is a Flutter student app with section-wise timetables, campus events, Lost & Found, a Past Papers repository, and Help & Feedback.

## Run the app

Use Flutter 3.32.8 or a compatible newer SDK. Follow the [Supabase setup guide](docs/SUPABASE_SETUP.md) to create `config/supabase.local.json`, then start the app.

```powershell
flutter pub get --enforce-lockfile
flutter run -d chrome --web-port 5000 --dart-define-from-file=config/supabase.local.json
```

For Android, connect an emulator or device and run `flutter run --dart-define-from-file=config/supabase.local.json`. Run the checks with:

```powershell
flutter analyze
flutter test
```

Past Papers and Lost & Found read from PostgreSQL, and all uploads use Supabase Storage. The optional seed adds demonstration events and timetable entries. Test paper and item contributions are entered through the app.

The proposal describes registration-number sign-in. The current app uses email/password and stores the university registration in the student's profile while an official registration-to-email mapping is unconfirmed.

## Contributors

| Contributor | Module |
| --- | --- |
| [Junaid](https://github.com/junaid-devv) | Shared foundation, dashboard, integration, and Help & Feedback |
| [Abdullah](https://github.com/m-abdullah-amir) | Lost & Found |
| [Uswa](https://github.com/Uswasajjad246) | Section-wise Timetable |
| [Fassih](https://github.com/fasih-kazmi) | Events |
| [Khansa](https://github.com/Khansa179) | Past Papers |

## Project guides

- [Project plan](docs/PROJECT_PLAN.md) and [team responsibilities](docs/TEAM_RESPONSIBILITIES.md)
- [Database schema](docs/DATABASE_SCHEMA.md) and [UI guide](docs/UI_DESIGN_GUIDE.md)
- [GitHub workflow](docs/GITHUB_WORKFLOW.md) and [testing checklist](docs/TESTING_CHECKLIST.md)
- [Flutter concepts](docs/FLUTTER_CONCEPTS.md) and [viva guide](docs/VIVA_GUIDE.md)
