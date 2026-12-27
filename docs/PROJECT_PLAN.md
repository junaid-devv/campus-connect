# Campus Connect development plan

**Approval draft** · COMSATS University Islamabad, Wah Campus · Mobile Application Development

## Goal and current workspace

Campus Connect brings five student services into one Android-first Flutter app. The revised proposal defines those services, section-based timetables, and the student audience. The accompanying planning brief adds guest browsing, Supabase, account and navigation flows, and individual module ownership. This plan and the screen mockups are the pre-build deliverables.

The project directory was empty and had no Git repository, Flutter source, or project configuration. The local toolchain has Git, stable Flutter 3.32.8, Dart 3.8.1, JDK 17, and Android SDK 36.1.0. Flutter Doctor detected unaccepted Android licenses and listed no connected Android device or emulator. It also could not determine the Android Studio bundled Java version, although Flutter is configured to use a standalone JDK. After approval, resolve the Android licenses and confirm a runnable emulator or physical device before the first device build. No Supabase project configuration was available in the workspace.

## Functional scope

| Area | Required behavior | Completion check |
| --- | --- | --- |
| Accounts and dashboard | Restore sessions on splash; offer sign-in, sign-up, password recovery, and **Skip for now**. Normalize and validate registration numbers. Provide profile editing and logout. Display the student or guest greeting, section and next-class state, upcoming events, profile or sign-in access, and shortcuts to all five modules. | A new confirmed student completes their profile and section selection, returns to the same section after relaunch, then can sign out and browse as a guest. |
| Lost & Found | Search by title or description; filter All/Lost/Found and category; open details showing date, category, location, and status. Signed-in students can post with optional photo and private contact details, view contact details, edit or delete their own items, and mark their own items resolved. | A guest browses an item and sees the sign-in prompt on contact or posting. A second account can read the contact once signed in and is denied owner actions. |
| Section-wise timetable | Fetch sections matching the batch and programme on first sign-in. Save the selected section and allow changes. Provide a Monday-to-Friday schedule with subject, code, teacher, room, class times, and empty days. Support temporary section selection for guests. Use campus time for the dashboard's next-class calculation. | Students with the same registration prefix can select different sections. The schedule and dashboard agree after a change and when advancing across empty days or a weekend. |
| Events | Show upcoming university and society events chronologically. Search and filter by category, then open details with organiser, date/time, venue, description, and optional poster. The leader curates events in Supabase. | A guest can find an upcoming event, see details, and open a card with a missing poster. An ordinary student cannot alter the feed. |
| Past Papers | Browse searchable metadata by subject or teacher, filter by academic semester and exam type, and open details. Signed-in users can upload PDFs, open or save PDFs, and remove their own submissions. Show subject/code, teacher, semester, exam type, year, upload date, and an uploader label if suitable for public display. | A guest can inspect metadata. Two signed-in accounts can read a published PDF, and only its contributor can remove it. Invalid and oversized files produce clear feedback. |
| Help & Feedback | Provide FAQs, a category-based form for issue reports, suggestions and questions, a confirmation, and the student's own submission history. The leader manages Pending, Reviewed and Resolved statuses in Supabase. | A guest can browse FAQs. A signed-in student can submit and track their feedback, and a different account is denied access to it. |

## Screen and navigation flow

1. Splash resolves session state. With a valid session, finish profile setup if needed, ask for a section if none is set, then enter Home. Without a session, show Sign in with Create account, Forgot password and Skip for now. Email confirmation and password recovery return through the configured Android app link.
2. The main shell uses Material 3 bottom navigation in this order: Home, Timetable, Lost & Found, Events, More. Home shows quick links for all five services. More links to Past Papers, Help & Feedback, Profile, and sign-in or sign-out.
3. Use `Navigator` and `MaterialPageRoute` for detail pages, profile, section selection, and forms. Return to the parent feed and refresh it after a successful write. The timetable tab opens the saved section automatically. Home shows the next upcoming class and opens the corresponding timetable day.
4. Detail and contribution routes include lost-item detail and create/edit, event detail, paper detail/upload, and feedback submission/history. A shared guest prompt offers Sign in, Create account, and Continue as guest. After authentication, complete onboarding before the user resumes a restricted action.

## Permission model

| Capability | Guest | Signed-in student | Project leader dashboard |
| --- | --- | --- | --- |
| Home, public listings and event details, paper metadata, FAQs | Browse | Browse | Browse or curate as applicable |
| Section timetable | Choose temporarily and browse | Save or change own section | Maintain sections and schedules |
| Lost item contact | Sign-in prompt | Read contacts for visible listings | Maintain project data with dashboard access |
| Lost item contributions | Sign-in prompt | Create and manage own listings and photos | Maintain project data with dashboard access |
| Paper PDF and contributions | Metadata and sign-in prompt | Open published PDFs and manage own uploads | Maintain project data with dashboard access |
| Profile and feedback | Read general help | Edit permitted profile fields, submit and view own feedback | Review feedback and change its status |

Guest mode uses the unauthenticated Supabase client role. Access checks apply at the Flutter action and backend policy levels. The leader manages official timetable and event data and feedback statuses through the Supabase Dashboard with separately controlled project access.

## Architecture and packages

Use a Material 3 `MaterialApp`, a simple navigation shell, and feature folders for `auth`, `home`, `profile`, `lost_found`, `timetable`, `events`, `past_papers`, and `feedback`. Put each feature's Dart models, screens, services, and shared-within-feature widgets in its own directory as needed. `lib/main.dart` initializes settings and Supabase; `lib/app.dart` opens the theme and session flow. Place configuration, shared UI, and reusable utilities in `lib/core/` and shell routing in `lib/navigation/`. Keep SQL under `supabase/migrations/` with deliberately fictional fixtures in `supabase/seed.sql`. Add focused feature and shared tests in `test/`.

Screens call feature services for queries and uploads and render typed Dart models. Keep transient search, form, and day selection local with `setState`. Use Provider for shared session/profile or timetable selection only where needed. Keep cross-feature dashboard dependencies to small read interfaces for next class and upcoming events, with independent loading and retry.

| Dependency | Intended use |
| --- | --- |
| Flutter and Dart SDK | Material 3, navigation, forms, async work, tests, and adaptive layouts |
| `supabase_flutter` | Supabase Auth sessions, PostgreSQL queries, and Storage |
| `provider` | Session/profile and section state shared across routes, if needed |
| `image_picker` | Select an optional lost-item photo |
| `file_picker` | Select a PDF and evaluate Android save-to-device support |
| `intl` and `timezone` | Consistent labels and IANA-based `Asia/Karachi` calculations |
| `path_provider` and `open_filex` | Evaluate temporary file storage and opening a PDF in the Android viewer |

Resolve compatible stable versions against the installed SDK during foundation work and commit the app dependency lockfile. Keep file actions lightweight and verify Android picker and viewer behavior before settling the final package list.

## Auth, database, and file decisions

- The proposal describes registration-number sign-in. The pre-build default is email/password with registration number in the private profile, because no official registration-to-email mapping was supplied. Confirm whether an authoritative mapping or university identity integration exists before changing that flow. Verify account email using Supabase Auth. Email verification proves access to the supplied email address. A valid registration-number format alone does not establish enrolment. Set up approved redirect URLs and test confirmation and recovery on Android. [Supabase password authentication](https://supabase.com/docs/guides/auth/passwords)
- Treat a registration number as a normalized batch, programme and roll number. The first-login picker queries matching sections and stores the student's choice. A section's identity is scoped to its cohort and programme. A missing or retired section leads to a selection or an empty state.
- Use public-safe record metadata with separate private profiles, contact details and feedback. Link ownership to Supabase Auth IDs and enforce it using RLS. Keep PDFs in private Storage and authorize published-file reads for signed-in users. Use the client-safe URL and publishable key in app configuration. [Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security) · [Supabase Storage buckets](https://supabase.com/docs/guides/storage/buckets/fundamentals)
- Store recurring timetable days and local start/end times, and store absolute event times as timestamps with time zone. For the dashboard, show the next future start in campus time; a running class may be marked In progress on the schedule. Check the remaining days, wrap into the next week, and return an empty result for a section with no entries. A class beginning exactly at the current time counts as upcoming at that instant.

See the [database design](DATABASE_SCHEMA.md) for column, policy, and file handling details.

## Implementation and verification phases

| Phase | Work | Exit check |
| --- | --- | --- |
| 1. Shared foundation | Create project, configure Android, add theme, shell, configuration example, shared widgets, ordered schema foundation, and navigation placeholders. | App starts against intended development settings and shell routes are reachable on Android. |
| 2. Authentication and core app | Implement splash, email confirmation and recovery, guest entry, profile, section prompt, Home, and the shared sign-in gate. | Verify signup, confirmation, recovery, session restore, sign-out, guest browse, and profile setup. |
| 3. Feature development | Each owner builds their module data layer, routes, UI states, validation, tests and handoff documentation on their branch. | Each branch passes analysis and its feature tests, and documents its integration contract and any pending live checks. |
| 4. Integration | Merge slices after review; connect dashboard previews and shared navigation; refresh user session and section data at the correct points. | Compare dashboard and feature data, check tab and back navigation, and verify feature operation as guest and as two students. |
| 5. Verification and refinement | Test Android layouts, accessibility, time boundaries, failure recovery, and database/Storage permissions. Fix issues and re-run checks. | Complete the test checklist, record command results, and exercise a full Android demo. |
| 6. Documentation and viva | Finish README, Supabase setup, module guides, Flutter concepts, demo script, viva questions, and final handoff manifest. | Every owner can demo their feature and explain its DB relationships, access rules, UI state and data flow. |

Run `flutter pub get`, `dart format .`, `flutter analyze`, and `flutter test` after the implementation phases where they apply. Add targeted schedule unit tests for clock boundaries and weekend rollover; widget coverage for guest prompts, validation and empty states; and integration checks against a development Supabase project as guest, owner and another student. Include tests for direct private PDF access, status edits, failed I/O and upload retries, long labels and increased font scale. Record any tests requiring project access as pending until executed. Phase reports include changes, commands, observations, unresolved issues, and the next phase.

## Dependencies, decisions, and viva preparation

| Item | Planning position |
| --- | --- |
| Sign-in policy | Confirm whether university email mapping, restricted signup domains, or verified enrolment is required before committing to a campus identity flow. |
| Real data | The leader needs authoritative section/timetable data and permission to publish event and paper content. Demonstration records remain labeled and fictional. |
| Supabase access | A development URL and publishable key, dashboard access for the leader, and Android redirect setup are needed for live checks. |
| Upload handling | Start with a proposed 5 MB optional image limit and 10 MB PDF limit. Confirm handling on a real Android device and document retry or cleanup behavior. |
| UI decisions | Review the teal and amber mockups before building. See the [UI design guide](UI_DESIGN_GUIDE.md) for the intended behavior of elements depicted in the images. |

For the viva, each owner will explain a Flutter widget/state choice, validation, model serialization, a read or write from the screen through its service to Supabase, one database relationship, and required permissions. The team demo walks through guest mode, account setup, section selection and next class, lost-item contact gating, event details, PDF upload/access, and feedback history. The leader will cover environment setup, the auth session and routes, RLS, Storage, and the branch integration workflow.

See [team responsibilities](TEAM_RESPONSIBILITIES.md) and the [GitHub workflow](GITHUB_WORKFLOW.md) for module ownership and merge order.
