# Student Feedback / Evaluation Form

> A Flutter + Firebase app that lets students anonymously rate their teachers and see live, aggregated results.

## Project Overview

**Problem.** Students are often reluctant to give honest feedback about their teachers when their identity can be traced, and teachers rarely see consolidated results.

**Intended users.** Students who want to evaluate their teachers anonymously, and anyone who wants to see how teachers are rated overall.

**Purpose.** Students sign in silently (no account needed), rate one of 10 seeded teachers from 1 to 5 stars, optionally leave a comment, and browse live average ratings. Comments stay private: they are readable only by the anonymous user who wrote them, and the public rating data contains no comments or user IDs.

## Project Objectives

1. Let students submit teacher evaluations without creating an account or revealing their identity.
2. Provide full CRUD on a student's own feedback (create, read, edit, delete).
3. Show live aggregate ratings, including per-teacher rating distributions, searchable, sortable and filterable.
4. Enforce privacy and data validity on the server through Firestore security rules.
5. Apply object-oriented design so the data layer can be swapped (Firestore vs. in-memory) without touching the UI.

## Student Information

| | |
|---|---|
| **Full Name** | Joshua Alberto P. Salvador |
| **Course** | BSIT, CSIT284 (Object-Oriented Software Design) |
| **Year and Section** | 3 – G01 |
| **Workstation Number** | 29 |

## Features

- **Anonymous Authentication**: Firebase Anonymous Auth signs students in automatically.
- **Submit Evaluation**: searchable teacher picker, guided five-star rating labels, optional comment (max 500 characters).
- **My Feedback Management**: view, edit and delete your own submissions.
- **Live Ratings Summary**: average rating and response count per teacher, updated in real time.
- **Search, Sort and Filter**: search teachers; sort by highest rated, most responses or name; filter to teachers with at least 5 responses.
- **Rating Distribution**: per-teacher breakdown of 1–5 star counts.
- **Light / Dark Theme** toggle.
- **Demo Mode**: runs with seeded in-memory data when Firebase is not configured.
- **Input Validation and Error Handling**: client-side checks, snackbar messages, confirmation dialogs for destructive actions, and a setup screen when Firebase initialization fails.
- **Security Rules**: Firestore rules enforce ownership, field whitelisting and value ranges.

## Technologies Used

| Category | Technology |
|---|---|
| Language | Dart (SDK ^3.13.0) |
| Framework | Flutter (Material 3) |
| Backend | Firebase Authentication (Anonymous), Cloud Firestore |
| Packages | `firebase_core`, `firebase_auth`, `cloud_firestore`, `cupertino_icons` |
| Testing / Linting | `flutter_test`, `flutter_lints` |
| Tooling | Firebase CLI, Git, GitHub |
| Platforms | Web, Android, iOS, Windows, macOS, Linux (Flutter targets) |

## Software Design

### Project Structure

The Flutter project is in the `capstone_salvador/` folder.

```
capstone_salvador/
├── lib/
│   ├── main.dart                         # Composition root, theme, bottom navigation
│   ├── models/
│   │   ├── evaluation.dart               # Evaluation, RatingRecord, FeedbackEntry
│   │   └── dummy_evaluations.dart        # Seeded list of 10 teachers
│   ├── screens/
│   │   ├── feedback_screen.dart          # Submit / edit / delete feedback
│   │   └── ratings_summary_screen.dart   # Search, sort, filter, distributions
│   ├── services/
│   │   ├── feedback_repository.dart              # Abstract interface
│   │   ├── firestore_feedback_repository.dart    # Firebase implementation
│   │   ├── in_memory_feedback_repository.dart    # Demo / test implementation
│   │   └── firebase_options.dart                 # Compile-time Firebase config
│   └── widgets/                          # RatingStars, AverageRatingCard, background
├── test/widget_test.dart
├── firestore.rules
└── firebase.json
```

### Architecture

A layered architecture with a clear separation of concerns:

1. **Presentation layer** (`screens/`, `widgets/`): Flutter widgets that render state and react to user input.
2. **Service / data-access layer** (`services/`): the `FeedbackRepository` abstraction and its implementations.
3. **Model layer** (`models/`): immutable domain objects with validating factory constructors.

`main.dart` acts as the **composition root**: `AppBootstrap` decides which repository to create (Firestore when Firebase values are supplied, in-memory otherwise) and injects it into the UI.

### Design Patterns

| Pattern | Where it is used |
|---|---|
| **Repository** | `FeedbackRepository` hides the data source from the UI. |
| **Dependency Injection** | Screens receive a `FeedbackRepository` through their constructors and never create it themselves. |
| **Strategy (via polymorphism)** | `FirestoreFeedbackRepository` and `InMemoryFeedbackRepository` are interchangeable at runtime. |
| **Observer** | Repositories expose `Stream`s (`watchRatings`, `watchMyFeedback`) that the UI subscribes to for live updates. |
| **Factory constructor** | `RatingRecord.fromMap` and `FeedbackEntry.fromMap` validate and build objects from raw data. |

### Object-Oriented Principles Applied

- **Abstraction**: `FeedbackRepository` (an `abstract interface class`) defines *what* the app needs, not *how* it is stored.
- **Encapsulation**: private fields and helpers (`_user`, `_feedback`, `_validateInput`) hide implementation details; models are immutable (`final` fields).
- **Polymorphism**: UI code works with any `FeedbackRepository` implementation.
- **Single Responsibility**: models, repositories, screens and reusable widgets each have one job.
- **Dependency Inversion**: high-level UI depends on an abstraction, not on Firebase.
- **Open/Closed**: a new storage backend can be added by implementing the interface without changing the UI.

### Data Model (Cloud Firestore)

| Collection | Document fields | Who can read |
|---|---|---|
| `feedback/{id}` | `ownerUid`, `teacherId`, `rating`, `comment`, `createdAt`, `updatedAt` | Only the owner |
| `ratings/{id}` | `teacherId`, `rating` | Any signed-in user |

Each submission writes **two documents with the same ID in one atomic batch**: the private `feedback` document and a public, anonymized `ratings` document. Security rules verify (with `getAfter` / `existsAfter`) that the two always stay consistent, so aggregate ratings can be public while comments and user IDs stay private.

## Installation and Setup Instructions

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart ≥ 3.13
- (Optional, for persistent data) a Firebase project and the [Firebase CLI](https://firebase.google.com/docs/cli)

### 1. Clone the repository

```bash
git clone https://github.com/joshwawi/CSIT284-Capstone-Salvador.git
cd CSIT284-Capstone-Salvador/capstone_salvador
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3a. Quick start: demo mode (no Firebase)

```bash
flutter run -d chrome
```

Without Firebase values the app runs with seeded in-memory ratings. Feedback works but is lost when the app closes.

### 3b. Full setup: with Firebase

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Under **Authentication → Sign-in method**, enable **Anonymous**.
3. Create a **Cloud Firestore** database.
4. Register a Web and/or Android app and copy the API key, App ID, Auth domain, Project ID and Messaging sender ID.
5. Deploy the security rules from `capstone_salvador/`:
   ```bash
   firebase login
   firebase use --add
   firebase deploy --only firestore:rules
   ```
6. Run the app with your values as compile-time defines:
   ```bash
   flutter run -d chrome \
     --dart-define=FIREBASE_API_KEY=your-api-key \
     --dart-define=FIREBASE_PROJECT_ID=your-project-id \
     --dart-define=FIREBASE_MESSAGING_SENDER_ID=your-sender-id \
     --dart-define=FIREBASE_WEB_APP_ID=your-web-app-id \
     --dart-define=FIREBASE_AUTH_DOMAIN=your-project-id.firebaseapp.com
   ```
   For Android, use `flutter run` with `--dart-define=FIREBASE_ANDROID_APP_ID=your-android-app-id` instead of the Web app ID and auth domain.

   > Firebase values are passed at build time and are intentionally kept out of source control.

### Run tests and static analysis

```bash
flutter test
flutter analyze
```

## Screenshots

### Evaluation Screen
Students pick a teacher, choose a 1–5 star rating and optionally write a comment (up to 500 characters). The current average rating for the selected teacher is shown at the top.

![Evaluation screen](screenshots/evaluate.png)

### Teacher Picker
A searchable dialog for choosing the teacher by name or subject.

![Teacher picker](screenshots/teacher-picker.png)

### Ratings Summary
All teachers with their average rating and response count, with search, sort and a response-count filter. Each teacher also has a rating distribution (1–5 stars).

![Ratings summary](screenshots/ratings.png)

_Note: the app has no administrative screen or login form, since authentication is anonymous and automatic._

## Known Limitations

- **Anonymous identity is device-bound.** Clearing app/browser data creates a new anonymous user, so a student can no longer see or edit feedback submitted under the old one.
- **Demo mode is not persistent**, and its seeded ratings only cover one teacher.
- **The teacher list is hard-coded** (`dummy_evaluations.dart`); there is no admin interface to manage teachers or subjects.
- **No limit on repeat submissions.** The security rules do not restrict a user to one evaluation per teacher.
- **Aggregates are computed on the client** from all `ratings` documents, which will not scale to very large datasets.
- **Test coverage is limited** to widget tests running against the in-memory repository.

## Future Improvements

- Admin dashboard to manage teachers, subjects and evaluation periods.
- Enforce one evaluation per student per teacher (e.g., document ID = `uid_teacherId`).
- Server-side aggregation (Cloud Functions) for scalable averages.
- Optional sign-in (e.g., school email) while preserving anonymity of results.
- Exportable reports and trend charts over time.
- Unit tests for the repositories and integration tests against the Firebase Emulator Suite.
- Profanity / abuse moderation for comments.

## Author

Joshua Alberto P. Salvador — CSIT284 Capstone Project
