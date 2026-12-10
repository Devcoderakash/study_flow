# StudyFlow

A calm, offline-first syllabus checklist and study progress tracker built with Flutter for **Android**, **iOS**, and **Web**.

**Live Web App:** https://studyflow-tracker-nu.vercel.app

## Features
- **Offline Syllabus Tracking**: Bundled unit-wise and topic/subtopic checklists for **TOC**, **IWT**, **MIS**, and **ML** (`assets/syllabus/`).
- **Calm Pastel UI**: Warm cream canvas (`#FAF8F4`), forest-teal accents (`#1B5E5A`), sunrise hero banners, and light/dark theme support.
- **Mood Check-in & Quick Access**: Daily study mood selector with tips, plus one-tap continue studying and progress shortcuts.
- **Explore & Search**: Search across subjects, units, and topics with pastel subject filter pills.
- **Progress Analytics**: Overall completion ring, 7-day activity chart, subject-wise breakdown, and recently completed topics persisted locally via `shared_preferences`.

## Running Locally

```bash
flutter pub get
flutter run
```

## Building

```bash
# Android release APK
flutter build apk --release

# Web release
flutter build web --release
```
