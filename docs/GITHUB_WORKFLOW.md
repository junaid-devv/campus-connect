# GitHub workflow

The leader initializes the shared repository, establishes `main` and `develop`, and publishes the shared Flutter foundation on `develop` after review. Coordinate the integration order so module tables exist before the shared Storage migration. Each owner copies or takes responsibility for the paths in their handoff manifest.

| Owner | Branch command after updating develop |
| --- | --- |
| Abdullah | `git switch -c feature/lost-found-abdullah` |
| Uswa | `git switch -c feature/timetable-uswa` |
| Fassih | `git switch -c feature/events-fassih` |
| Khansa | `git switch -c feature/past-papers-khansa` |
| Muhammad Junaid | `git switch -c feature/feedback-junaid` |

Before creating a feature branch, run `git fetch origin`, `git switch develop`, and `git pull --ff-only origin develop`. Review `git diff`, then stage the feature's manifest with `git add <paths>`. Run analysis and the module checks, commit with `git commit -m "<describe your change>"`, then push with `git push -u origin HEAD`. Open the PR against `develop` and describe the UI, migrations and verification. The leader merges reviewed feature PRs into `develop`, exercises the joint demo, then opens its PR to `main`.

Keep credentials and local configuration out of Git. Changes to `lib/main.dart`, `lib/app.dart`, `pubspec.yaml`, shared services, theme and navigation go through the leader.
