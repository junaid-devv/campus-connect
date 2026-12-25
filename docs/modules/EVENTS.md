# Events

**Owner** Fassih

Handoff under `lib/features/events/` includes `models/campus_event.dart`, `screens/events_screen.dart`, `services/events_service.dart`, and `widgets/event_card.dart`. Also include `20261218000400_events.sql` and this guide. The leader supplies poster Storage and the shared dashboard integration.

The feed reads `events` from Supabase by date, with optional search and category. Details display the organiser, venue, time, and description. Posters come from managed Storage and missing posters use a fallback icon. Home uses the same event service for upcoming items.

Check guest browsing, category and title search, upcoming date boundary, missing poster, and failed reads. Verify a student's client cannot update feed data. For the viva, explain how PostgreSQL stores an absolute event time and how Flutter displays it in the campus time zone.
