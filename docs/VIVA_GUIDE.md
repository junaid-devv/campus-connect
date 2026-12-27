# Viva guide

**Why Flutter, Dart and Supabase?** Flutter provides Material components and one Android-first codebase. Dart gives typed, null-safe models and `Future` support. Supabase provides Auth, PostgreSQL and Storage, with database-managed access policies.

**What is the difference between a stateless and stateful widget?** A stateless widget renders its inputs, such as `EventCard`. A stateful widget can keep a search filter, form values and a current request. Provider shares session and section selection between routes.

**How do authentication and guests work?** Supabase Auth verifies credentials and provides the app with a session. Flutter uses email/password while the mapping from university registration to email is unconfirmed. Guest mode uses the public client role. RLS limits both roles independently of the visual sign-in prompt.

**What do CRUD and relationships mean?** CRUD stands for create, read, update and delete. In Lost & Found the listing points to the owner's Auth ID, and the private contact row points to the listing ID. In Timetable, many entries point to one section. PostgreSQL enforces these relationships with foreign keys.

**How does a paper become available?** The upload form validates a PDF, records a draft, streams the bytes to the private bucket, then publishes metadata once the object exists. Downloads require a signed-in student using Storage. The user selects a local destination.

**How is the next class calculated?** The app converts the reference clock to campus time, calculates the next occurrence of each section class including a possible week rollover, and chooses the earliest start. The same records back Home and Timetable.

**How are features integrated?** Five bottom tabs share app state and styling. Home uses Timetable and Events services for previews. Papers has its own tab, and Help & Feedback is available from the account menu or profile. Feature branches go through review on `develop` before the leader integrates and advances them to `main`.

For the demonstration, browse as guest, show one guarded action, sign into a test account, choose a section, inspect its current timetable, create and resolve a lost-item listing, open an event, upload and download a sample PDF, then submit feedback and inspect its status.
