# Lost & Found

**Owner** Abdullah

Handoff under `lib/features/lost_found/` includes `models/lost_item.dart`, `screens/lost_found_screen.dart`, `screens/lost_item_form.dart`, `services/lost_found_service.dart`, and `widgets/lost_image.dart`. Also include `20261218000300_lost_found.sql` and `20261218000800_lost_found_search.sql` under `supabase/migrations/`, and this guide. The leader integrates the image policies in `20261218000700_storage.sql` and the bottom navigation destination.

The feed uses the `browse_lost_found` database function and rebuilds from its Future when the search, type, or category changes. A listing opens with its metadata. Viewing contact details loads `lost_found_contacts` after sign-in. The form validates text and optional image bytes. It writes the listing and contact through a single PostgreSQL function. The owner can edit, resolve, or delete. A replaced or removed image is cleaned up separately by the service.

Verify guest filters, contact gating, and a complete create, edit, resolve and delete cycle with an image. Using a second test student, verify they can read contact details and cannot change the owner’s listing. For the viva, explain why the contact is a separate table and why the image file permissions are enforced independently.
