# Past Papers

**Owner** Khansa

Handoff under `lib/features/past_papers/` includes `models/past_paper.dart`, `screens/past_papers_screen.dart`, `screens/paper_upload_screen.dart`, and `services/past_papers_service.dart`. Also include `20261218000500_past_papers.sql`, `20261218000900_past_papers_search.sql`, and this guide. The leader integrates PDF policies from `20261218000700_storage.sql`, navigation and shared auth.

The repository reads and filters published metadata through a PostgreSQL function. Guests can open paper details. Students can pick a PDF they have permission to share. The service creates a draft, uploads bytes to the private bucket, and publishes the metadata. Authenticated downloads go through the SDK and save picker. Only owners may remove or recover unfinished contributions.

Verify subject and teacher search, academic semester filters, invalid and oversized PDF handling, successful file upload and download, guest restrictions, and owner-only deletion. For the viva, explain how the draft state prevents half-uploaded PDFs appearing in the public list and how the storage policy checks a published record.
