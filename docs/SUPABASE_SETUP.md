# Supabase setup

## Campus Connect development backend

Ask the project lead for the development Supabase configuration. Set up a separate project using the steps below if you are running this repository independently.

The local `config/supabase.local.json` contains the project URL and publishable key. Email confirmation is enabled. Custom SMTP is required for signup confirmations and password resets for addresses outside the project team. [Supabase email setup](https://supabase.com/docs/guides/auth/auth-smtp)

## Setting up another project

1. Use an active development Supabase project. Under **Project Settings → API Keys**, copy its project URL and publishable key. Keep the service-role key and database password out of Flutter and source control.
2. If using the Dashboard SQL editor, execute the files in [migrations](../supabase/migrations) in filename order on the intended project. Alternatively use the Supabase CLI, link the intended project, review the pending migrations and run `supabase db push`. Use one migration workflow per project so the CLI and remote history stay in sync.
3. Under **Authentication → URL Configuration**, add `app.campusconnect://auth/callback` to allowed redirect URLs. For a web preview on port 5000, add `http://localhost:5000/` and use that exact URL when registering. Keep email confirmation on and configure the project's email delivery for confirmation and recovery.
4. Copy [supabase.example.json](../config/supabase.example.json) to `config/supabase.local.json` and enter the client URL and publishable key. Run from the project root.

   ```powershell
   flutter pub get
   flutter run --dart-define-from-file=config/supabase.local.json
   flutter run -d chrome --web-port 5000 --dart-define-from-file=config/supabase.local.json
   ```

5. Optionally execute [seed.sql](../supabase/seed.sql) on a development project. It inserts labelled demonstration timetable and event records. Create Lost & Found listings and upload papers from a verified test account to exercise the real forms, database and Storage.

See [Supabase password auth](https://supabase.com/docs/guides/auth/passwords), [row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security), and [Storage access control](https://supabase.com/docs/guides/storage/security/access-control).
