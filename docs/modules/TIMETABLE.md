# Section-wise Timetable

**Owner** Uswa

Handoff under `lib/features/timetable/` includes `models/timetable_entry.dart`, `screens/section_picker_screen.dart`, `screens/timetable_screen.dart`, and `services/timetable_service.dart`. Also include `20261218000200_timetable.sql` and this guide. It depends on the leader's `sections` and `profiles` migration. Home uses `TimetableService` and `nextClass`, and Profile links to the section picker.

The first-login picker queries the profile's batch and programme. The selected section is saved to the profile. A guest choice lasts for the current guest session. The weekday timetable and Home use the same recurring classes. The clock is converted to `Asia/Karachi`. The next-class calculation evaluates each possible day including the following week.

Check Today and Week views, a section with no scheduled classes, a class at the current time, Friday rollover, and changes on the Home card after changing section. For the viva, explain why a registration number is insufficient to identify the section.
