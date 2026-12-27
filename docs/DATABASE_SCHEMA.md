# Database schema

| Table | Purpose and relationships | Student access |
| --- | --- | --- |
| `profiles` | One row per Auth user. The normalized registration generates batch and programme. A composite foreign key restricts section selection to the correct cohort. | Read own row. Edit name and section. A signup trigger creates the profile with the submitted details. |
| `sections` | Batch, programme and section code. | Readable by guests and students. |
| `timetable_entries` | Many recurring classes per section. Each has a weekday, campus-local times, subject code/name, teacher and room. | Readable by guests and students. |
| `lost_found_items` | Listings owned by Auth users. Holds descriptions, tags, locations, dates, state, and optional image references. | Browse and search. Owner creates, edits, resolves, or deletes. |
| `lost_found_contacts` | Private contact row with the listing's primary key as a foreign key. | Signed-in students can read it. It is written with the listing by the guarded save function. |
| `events` | Event category, organiser, start instant, venue and optional poster. | Readable by guests and students. |
| `past_papers` | Academic metadata and a path to a PDF in private Storage. | Guests and students browse published metadata. Students download published PDF objects and manage their own drafts and uploads. |
| `feedback` | Reports, questions and suggestions owned by an Auth user. | Owner submits and reads their own history. The project leader updates status via the Dashboard. |

The Auth trigger normalizes the registration and PostgreSQL rejects duplicate registrations. Sign-in uses verified email plus password. Confirming an email account and formatting a registration are independent of enrolment verification.

The two repository search functions apply filters in PostgreSQL under the calling role. The Lost & Found write function checks the caller owns the listing ID and writes its contact in the same transaction. The image bucket permits reading images linked to a visible listing. Owners can upload under their user prefix and delete unlinked photos from their folder. An upload that fails after creating an image may need orphan cleanup from the Dashboard.

Past Papers stores a draft before allowing its owner to upload a PDF. Publication checks that the file exists. Removal hides the row, removes the object and deletes the row. If a removal or upload is interrupted, the owner can find the draft under **My unfinished uploads**. The storage policy evaluates visibility of the linked row and requires sign-in even for published papers. Downloads use authenticated SDK requests and the device save picker.

Read access for official events, section lists and timetable does not include client write grants. The project leader manages these rows and uploads posters via the Dashboard. Demo events and timetable rows are labelled in the app. See [Supabase setup](SUPABASE_SETUP.md).
