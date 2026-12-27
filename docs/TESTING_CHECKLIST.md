# Testing checklist

## Current verification

- Flutter analysis found no issues and all six Flutter tests passed.
- The IdeaCourt-connected web release build completed with `--no-tree-shake-icons` to work around a missing tool in the local Flutter SDK cache.
- The IdeaCourt-connected Android debug builds are `app-arm64-v8a-debug.apk` and `app-armeabi-v7a-debug.apk` in `build/app/outputs/flutter-apk`. Both passed signature, architecture, logo, and embedded project configuration checks.
- All nine migrations ran on the IdeaCourt project. The database has eight Campus Connect tables with row-level security enabled. The Lost & Found image and Past Papers PDF buckets are private.
- Live checks exercised password sign-in with two temporary confirmed accounts, automatic profile creation, section selection, and profile isolation. The tests also exercised Lost & Found photo uploads, guest search, private contacts and owner-only edits, plus Past Papers uploads, publishing, guest metadata, authenticated downloads and deletion. Temporary accounts, records and files were removed.
- An Android device or emulator was unavailable for runtime testing. Email delivery and Android callback handling remain pending.

## Local verification

- Run `flutter pub get`, `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test`.
- Verify campus time rollover, PDF byte validation, registration format, guest action prompts, and that the two repository services send search filters to Supabase.
- Validate the SQL on a development database before release. The migration checks exercised guest metadata and photos, authenticated PDF visibility, owner writes, private contacts and feedback, and section batch matching in local PostgreSQL with simulated Supabase roles and tables.

## On an active Supabase project and Android device

- Apply migrations in order and confirm all application tables have RLS and the PDF and lost-item buckets are private.
- Register two test students. Check confirmation, password recovery, profile restart, first-login section filtering and saving, changing the section, and real guest browsing.
- Create a Lost & Found post with an image. Browse, search, and filter it as a guest. Verify private contact access as a student, then edit, resolve and delete as owner.
- Upload a permitted sample PDF. Check that guests see metadata and cannot read the object. Download as another student. Delete as owner. Test a non-PDF, oversized file, interrupted upload, and retry.
- Check timetable selection, out-of-day empty state, and Home next class. Check event filters, missing poster, event details, FAQ access, and feedback history across two accounts.
- Verify unauthorized writes directly via the Supabase client role. Check keyboard, back stack, Android file picker, compact displays and increased text scaling. Record live outcomes and any pending checks.
