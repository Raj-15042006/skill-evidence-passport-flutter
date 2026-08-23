# 📱 Skill Evidence Passport — Flutter / Dart Client

This is the standalone **Flutter & Dart** cross-platform client for the **Skill Evidence Passport** ecosystem. It provides parity with the web application for iOS, Android, macOS, Windows, and Linux.

---

## 📁 Architecture & Folder Structure

```text
skill_evidence_passport_dart/
├── lib/
│   ├── main.dart                             # Application entrypoint & Provider tree
│   ├── models/
│   │   ├── education_stream_model.dart       # Academic streams, branches, skills & projects
│   │   ├── user_model.dart                   # Role definitions & user profile contracts
│   │   ├── skill_model.dart                  # Taxonomy skills & categories
│   │   ├── evidence_model.dart               # Evidence submissions & artifacts
│   │   ├── verification_model.dart           # Rubric scores & faculty evaluations
│   │   └── audit_log_model.dart              # Cryptographic audit ledger models
│   │
│   ├── providers/
│   │   └── passport_provider.dart            # Global state management & offline fallback
│   │
│   ├── services/
│   │   ├── supabase_service.dart             # REST client for Supabase PostgreSQL
│   │   ├── education_streams_data.dart       # Comprehensive engineering streams & project datasets
│   │   ├── mock_data.dart                    # Initial accredited seed accounts & rubrics
│   │   └── document_verifier.dart            # Artifact fingerprinting & duplicate check
│   │
│   ├── theme/
│   │   └── app_theme.dart                    # Enterprise Navy (#0D1B2A) & Steel Blue theme tokens
│   │
│   └── widgets/
│       ├── auth/
│       │   └── login_screen.dart             # High-contrast auth & instant demo persona switcher
│       ├── common/
│       │   ├── app_header.dart               # Active role badge & live sync indicator
│       │   ├── sidebar.dart                  # Midnight slate navigation sidebar
│       │   └── radar_chart.dart              # Custom canvas skill competency radar
│       ├── student/
│       │   ├── student_dashboard.dart        # Real-time metrics & competency breakdown
│       │   ├── student_academic_profile.dart # 3-tab curriculum & stream project showcase
│       │   ├── browse_skills.dart            # Stream filtered skill & curated project matrix
│       │   ├── evidence_upload_wizard.dart   # Type-aware proof of work submission wizard
│       │   ├── my_evidence_history.dart      # Immutable evidence tracking
│       │   └── my_portfolio_preview.dart     # Public digital passport preview
│       ├── verifier/
│       │   ├── verifier_dashboard.dart       # Queue metrics & faculty overview
│       │   └── verification_queue.dart       # Multi-criterion rubric evaluation interface
│       ├── recruiter/
│       │   ├── recruiter_dashboard.dart      # Talent radar & shortlist management
│       │   └── candidate_search.dart         # Multi-skill talent search & comparison
│       └── admin/
│           ├── admin_dashboard.dart          # Operations & governance overview
│           ├── taxonomy_management.dart      # Skill tree governance
│           └── audit_log_viewer.dart         # SHA-256 ledger viewer & tamper simulation
│
├── pubspec.yaml                              # Flutter manifest & dependencies
└── .gitignore                                # Build artifact & tool exclusions
```

---

## 🛠️ Setup & Running

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.10.0`)
- Dart SDK (`>= 3.0.0 < 4.0.0`)

### Commands

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run in Debug Mode on Chrome
flutter run -d chrome

# 3. Run on Windows Desktop
flutter run -d windows

# 4. Build Release APK (Android)
flutter build apk --release

# 5. Build Web Production Bundle
flutter build web --release
```

---

## 🐙 Uploading as a Standalone Repository to GitHub

If you want this Flutter app in its own dedicated GitHub repository:

```bash
# 1. Initialize git in this directory
git init

# 2. Add files and commit
git add .
git commit -m "feat: initial flutter skill evidence passport mobile app"

# 3. Add remote and push
git remote add origin https://github.com/YOUR_USERNAME/skill-evidence-passport-flutter.git
git branch -M main
git push -u origin main
```
