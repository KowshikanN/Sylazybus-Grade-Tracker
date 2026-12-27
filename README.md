# Sylazybus

> **Syllabus + Lazy** — An academic document scanner, deadline planner, and grade management app built in Flutter for Android.

Developed as a course project for **CIS\*4030 (Mobile Computing)** at the University of Guelph.

---

## Architecture & Data Flow

```mermaid
flowchart TD

subgraph group_syllabus_capture_and_review["Syllabus capture and review"]
  node_syllabus_scanner["Syllabus scanner"]
  node_syllabus_parser["Syllabus parser"]
  node_syllabus_review["Syllabus review"]
end

subgraph group_courses_and_assessments["Courses and assessments"]
  node_main_navigation["Main navigation<br/>[main_scaffold.dart]"]
  node_grade_tracker["Grade tracker<br/>[grade_tracker.dart]"]
  node_add_course["Add course"]
  node_course_grades["Course grades"]
  node_assessment_editor["Assessment editor"]
  node_exam_calculator["Exam calculator"]
end

subgraph group_calendar_and_deadlines["Calendar and deadlines"]
  node_calendar["Calendar<br/>[calendar.dart]"]
  node_assessment_details["Assessment details"]
  node_calendar_export["Calendar export<br/>[export_screen.dart]"]
  node_upcoming_deadlines["Upcoming deadlines"]
end

subgraph group_local_data_and_reminders["Local data and reminders"]
  node_app_startup["App startup<br/>[main.dart]"]
  node_database_service["Database service"]
  node_sqlite_database[("SQLite database<br/>[database.dart]")]
  node_course_model["Course model<br/>[course_model.dart]"]
  node_course_structure["Course structure<br/>[course.dart]"]
  node_notification_service["Notification service"]
  node_application_theme["Application theme"]
end

node_student(("Student"))

node_student -->|"scans syllabus"| node_syllabus_scanner
node_syllabus_scanner -->|"extracts syllabus"| node_syllabus_parser
node_syllabus_scanner -->|"reviews extracted data"| node_syllabus_review
node_syllabus_review -.->|"saves courses and assessments"| node_database_service
node_app_startup -->|"opens navigation"| node_main_navigation
node_app_startup -->|"applies theme"| node_application_theme
node_main_navigation -->|"opens scanner"| node_syllabus_scanner
node_main_navigation -->|"opens grade tracker"| node_grade_tracker
node_main_navigation -->|"opens calendar"| node_calendar
node_grade_tracker -->|"adds courses"| node_add_course
node_grade_tracker -->|"views grades"| node_course_grades
node_add_course -->|"saves course"| node_database_service
node_course_grades -->|"edits assessments"| node_assessment_editor
node_course_grades -->|"calculates exam grade"| node_exam_calculator
node_course_grades -->|"loads grades"| node_database_service
node_exam_calculator -->|"reads course grading data"| node_course_structure
node_calendar -->|"shows assessment details"| node_assessment_details
node_calendar -->|"exports calendar"| node_calendar_export
node_calendar -->|"shows upcoming deadlines"| node_upcoming_deadlines
node_calendar -->|"loads calendar data"| node_database_service
node_upcoming_deadlines -->|"formats deadlines"| node_application_theme
node_database_service -.->|"persists records"| node_sqlite_database
node_database_service -->|"maps course data"| node_course_model
node_notification_service -->|"schedules reminders"| node_database_service

click node_syllabus_scanner "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/scanner/scanner_screen.dart"
click node_syllabus_parser "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/services/syllabus_parser.dart"
click node_syllabus_review "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/scanner/syllabus_review_screen.dart"
click node_main_navigation "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/main_scaffold.dart"
click node_grade_tracker "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/grade_tracker/grade_tracker.dart"
click node_add_course "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/grade_tracker/add_course_screen.dart"
click node_course_grades "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/grade_tracker/course_grades_screen.dart"
click node_assessment_editor "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/grade_tracker/assessment_form_screen.dart"
click node_exam_calculator "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/grade_tracker/final_exam_calculator_screen.dart"
click node_calendar "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/calendar/calendar.dart"
click node_assessment_details "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/calendar/assessment_popup.dart"
click node_calendar_export "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/calendar/export_screen.dart"
click node_upcoming_deadlines "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/screens/calendar/upcoming_screen.dart"
click node_app_startup "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/main.dart"
click node_database_service "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/services/database_service.dart"
click node_sqlite_database "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/data_models/database.dart"
click node_course_model "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/data_models/course_model.dart"
click node_course_structure "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/data_models/course.dart"
click node_notification_service "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/services/notification_service.dart"
click node_application_theme "https://github.com/kowshikann/sylazybus-grade-tracker/blob/main/lib/theme/application_theme.dart"

classDef toneNeutral fill:#f8fafc,stroke:#334155,stroke-width:1.5px,color:#0f172a
classDef toneBlue fill:#dbeafe,stroke:#2563eb,stroke-width:1.5px,color:#172554
classDef toneAmber fill:#fef3c7,stroke:#d97706,stroke-width:1.5px,color:#78350f
classDef toneMint fill:#dcfce7,stroke:#16a34a,stroke-width:1.5px,color:#14532d
classDef toneRose fill:#ffe4e6,stroke:#e11d48,stroke-width:1.5px,color:#881337
classDef toneIndigo fill:#e0e7ff,stroke:#4f46e5,stroke-width:1.5px,color:#312e81
classDef toneTeal fill:#ccfbf1,stroke:#0f766e,stroke-width:1.5px,color:#134e4a
class node_syllabus_scanner,node_syllabus_parser,node_syllabus_review toneBlue
class node_main_navigation,node_grade_tracker,node_add_course,node_course_grades,node_assessment_editor,node_exam_calculator toneAmber
class node_calendar,node_assessment_details,node_calendar_export,node_upcoming_deadlines toneMint
class node_app_startup,node_database_service,node_sqlite_database,node_course_model,node_course_structure,node_notification_service,node_application_theme toneRose
class node_student toneIndigo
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
