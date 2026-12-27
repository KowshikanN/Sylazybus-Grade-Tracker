# Sylazybus

> **Syllabus + Lazy** — An academic document scanner, deadline planner, and grade management app built in Flutter for Android.

Developed as a course project for **CIS\*4030 (Mobile Computing)** at the University of Guelph.

---

## Architecture & Data Flow

```mermaid
flowchart TD
    A["Course Syllabus Input<br/>Camera Photo · Gallery Image · PDF"] --> B["Two-Stage Extraction Pipeline<br/>ML Kit OCR + Regex Fallback → Gemini LLM"]
    B --> C["Review & Edit Screen<br/>User Verification"]
    C --> D[("Local SQLite Database<br/>sqflite · course_model.dart")]

    D --> E["Scanner Tab<br/>Imported Course List"]
    D --> F["Calendar Tab<br/>Syncfusion Grid & 24h Alerts"]
    D --> G["Grade Tracker Tab<br/>Weighted Averages & Final Calculator"]

    F --> H["Device Calendar Export<br/>device_calendar · TZDateTime → Google Calendar"]
    D --> I["Local Notifications<br/>POST_NOTIFICATIONS · RECEIVE_BOOT_COMPLETED"]
```

---

## Key Features

- **Syllabus Scanning & Review:** Capture a photo, choose an image from the gallery, or upload a PDF; extract course codes, assessment names, due dates, and weights via ML Kit OCR/regex and Gemini, then review and edit entries before saving.
- **Persistent Local Database:** Stores courses and assessments on-device using `sqflite` (`course_model.dart`) so data persists across restarts and stays synchronized across tabs.
- **Interactive Calendar & Device Export:** Colour-coded `syncfusion_flutter_calendar` view with tap-to-inspect details, upcoming 24-hour assessment reminders, and export to the device's native calendar (`device_calendar` with `TZDateTime` conversion and runtime permission checks).
- **Grade Tracker & Final Calculator:** Add or update courses and marks, calculate running weighted averages automatically, and compute the score required on a final exam to reach a target grade.
- **Local Notifications:** Schedules deadline reminders and supports re-registration after device reboots (`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`).

---

## Tech Stack & Dependencies

- **Framework:** Flutter (Dart SDK `>=3.12.0 <4.0.0`), targeting Android
- **OCR & AI:** `google_mlkit_text_recognition`, `google_generative_ai`, `pdfx`, `image_picker`, `file_selector`
- **Storage:** `sqflite`, `path`, `path_provider`
- **Calendar & Export:** `syncfusion_flutter_calendar`, `device_calendar`, `timezone` (using `dependency_overrides` for `timezone` to resolve version constraints alongside `syncfusion_flutter_calendar`)

---

## Setup & Running

1. Create a `.env` file in the project root with your Gemini API key (keep `.env` out of Git).
2. Install dependencies and run with your environment file:

```powershell
flutter pub get
flutter run --dart-define-from-file=.env
```

Android permissions configured in `android/app/src/main/AndroidManifest.xml`: `CAMERA`, `READ_EXTERNAL_STORAGE` (up to SDK 32), `READ_MEDIA_IMAGES`, `READ_CALENDAR`, `WRITE_CALENDAR`, `POST_NOTIFICATIONS`, and `RECEIVE_BOOT_COMPLETED`.

---

## Course & Credits

This application was created as a **course project for CIS\*4030 (Mobile Computing)** at the University of Guelph.

- **Kowshikan Naveendran**
- **Kyle Kornelson**
- **Mashrur Chowdhury**
- **Taaha Saleem**
