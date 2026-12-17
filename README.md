# Job Application Tracker

[![CI](https://github.com/maramnjahi/job_application_tracker/actions/workflows/ci.yml/badge.svg)](https://github.com/maramnjahi/job_application_tracker/actions/workflows/ci.yml)

A Flutter app to keep track of job applications: where you applied, what stage each application is at, and which deadlines or interviews are coming up.

## Features

- Add, edit and delete applications (company, position, status, deadline, interview date, notes)
- Swipe a card to edit or delete it
- Filter by status: Applied, Interviewing, Offer, Accepted, Rejected
- Calendar view of deadlines and interviews
- Light and dark theme, with the choice remembered
- Works offline: data is stored on the device

## Architecture

```
lib/
├── models/        JobApplication + JobStatus, JSON serialization
├── data/          JobApplicationRepository (GetStorage persistence)
├── controllers/   JobController (list, filters, calendar), ThemeController
├── core/theme/    colors and light/dark themes
└── ui/            screens (list, calendar, details) and widgets (card, form sheet)
```

- **State management:** GetX. The UI listens to reactive lists in `JobController`.
- **Persistence:** the repository stores applications as JSON in GetStorage. The controller only talks to the repository, so storage can be swapped without touching the UI.
- **Calendar grouping:** dates are normalized to the day, so a deadline at 9:00 and one at 18:00 land on the same calendar cell.

## Tests

```bash
flutter test
```

Unit tests cover JSON round-trips and malformed stored data, plus the controller's sorting, filtering, update/delete and calendar grouping. They use an in-memory fake repository instead of real storage. CI runs `flutter analyze` and `flutter test` on every push.

## Run locally

Requires Flutter 3.29 or later (Dart 3.7 or later).

```bash
flutter pub get
flutter run
```

## Notes

- `work.md` describes how the project was built and what was difficult.
- `AI_usage.md` describes how AI tools were used during development.
