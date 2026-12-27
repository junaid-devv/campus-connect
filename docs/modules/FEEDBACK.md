# Help & Feedback

**Owner** Muhammad Junaid

Handoff under `lib/features/feedback/` includes `models/student_feedback.dart`, `screens/feedback_screen.dart`, and `services/feedback_service.dart`. Also include `20261218000600_feedback.sql` and this guide. Shared foundation includes `lib/core/`, `lib/features/auth/`, `lib/features/profile/`, `lib/features/home/`, `lib/navigation/`, `lib/main.dart`, `lib/app.dart`, assets, Flutter platform configuration, and the profiles/sections and Storage migrations.

The FAQ is available to guests. The validated form writes a category, subject and message to `feedback`. The database defaults status to Pending and limits reads to the owner. The leader can set Reviewed or Resolved using the Dashboard. History reloads after submission and has an explicit status refresh.

Verify FAQ availability, guest sign-in prompts, successful submission, status change and refresh, isolation between two test students, and rejection of client status edits. For the viva, explain the difference between app-level prompts and the backend authorization check.
