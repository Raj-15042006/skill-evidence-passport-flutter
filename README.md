# Skill Evidence Passport — Flutter / Dart Android App

This is the **Flutter/Dart Android version** of the Skill Evidence Passport application.

The app is designed to provide the main Skill Evidence Passport features on Android while keeping the same basic structure and data as the main application.

## Project Structure

```text
skill_evidence_passport_flutter/
├── android/
├── ios/
├── lib/
│   ├── main.dart
│   │
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── skill_model.dart
│   │   ├── evidence_model.dart
│   │   └── verification_model.dart
│   │
│   ├── providers/
│   │   └── passport_provider.dart
│   │
│   ├── services/
│   │   ├── supabase_service.dart
│   │   └── document_verifier.dart
│   │
│   ├── theme/
│   │   └── app_theme.dart
│   │
│   └── screens/
│       ├── login_screen.dart
│       ├── student_dashboard.dart
│       ├── skills_screen.dart
│       ├── evidence_screen.dart
│       ├── profile_screen.dart
│       ├── portfolio_screen.dart
│       ├── verifier_dashboard.dart
│       └── admin_dashboard.dart
│
├── assets/
│   └── images/
│
├── pubspec.yaml
└── README.md
```

## Main Purpose

The Android app is used for managing a student's **Skill Evidence Passport**.

A student can:

* Log in
* View their profile
* Add and manage skills
* Add evidence for skills
* View submitted evidence
* Check verification status
* View projects and achievements
* View their digital skill passport

Authorized verifiers can review submitted evidence and update its verification status.

Admin functionality can be included where required by the existing system.

## Main Skill Evidence Flow

```text
Skill
  ↓
Add Evidence
  ↓
Submit Evidence
  ↓
Verifier Review
  ↓
Approved / Rejected
  ↓
Skill Status Updated
```

The app should keep this flow simple and easy to understand.

## Flutter App Requirements

Use Flutter and Dart with a simple structure that is easy to maintain.

Use the existing project architecture where possible instead of introducing unnecessary packages or complicated patterns.

The app should have:

* Simple navigation
* Reusable widgets
* Proper form validation
* Loading states
* Error handling
* Empty states
* Responsive layouts where needed
* Local state management through the existing provider setup

## Supabase Connection

The app should connect to the same Supabase backend used by the Skill Evidence Passport system.

The Flutter app should use Supabase for:

* User authentication
* User profiles
* Skills
* Evidence
* Verification records
* Other required passport data

Do not use permanent fake data where real Supabase data is already available.

Demo/mock data can only be used as a fallback for development when the backend is unavailable.

Keep Supabase keys and other sensitive configuration outside the source code where appropriate.

## Student Screens

### Login

Provide a simple login screen with:

* Email
* Password
* Login button
* Error message
* Loading state
* Logout support

Do not make the login screen unnecessarily complicated.

### Dashboard

Show the student's important passport information:

```text
My Skills
Verified Skills
Evidence
Certifications
Projects
Profile Completion
```

Also show recently added evidence or other useful activity.

The numbers should come from the actual application data.

### Skills

Allow the student to:

* View skills
* Add skills
* Edit skills
* View proficiency
* View verification status
* Open related evidence

### Evidence

Allow the student to:

* Add evidence
* Give the evidence a title
* Add description
* Select evidence type
* Select related skill
* Add date
* Add a link where required
* Upload a file where supported
* Submit evidence

Show evidence status clearly:

```text
Draft
Submitted
Under Review
Verified
Rejected
```

### Profile

Show basic student information such as:

* Name
* Course/program
* Academic information
* Skills
* Projects
* Certifications
* Achievements

Keep the profile page simple and readable.

### Passport / Portfolio

Provide a clean view of the student's Skill Evidence Passport.

Show the strongest information first:

* Student details
* Verified skills
* Projects
* Certifications
* Achievements
* Evidence

Clearly distinguish verified information from information that is still under review.

## Verifier Screens

The verifier area should allow an authorized verifier to:

* View pending submissions
* Open evidence
* View the related skill
* Review the submitted information
* Approve evidence
* Reject evidence
* Add review comments where supported

A student must not be able to verify their own evidence.

## Admin Screens

Only include admin screens that are actually supported by the existing backend.

Possible admin functions include:

* User management
* Skill/category management
* Verification overview
* Basic audit information

Avoid adding fake administrative features that are not connected to the backend.

## UI Style

Keep the design **simple, professional and suitable for an academic/career application**.

Use the existing theme where possible.

A basic color system can use:

```text
Primary: Enterprise Navy
Secondary: Steel Blue
Background: Light / neutral
Success: Green
Warning: Orange
Error: Red
```

Do not overuse gradients, animations, glass effects, or decorative elements.

The UI should look like a real Android application rather than a design showcase.

## Data and State

Make sure changes made in the app are actually saved.

For example:

```text
Add Skill
   ↓
Save to Supabase
   ↓
Success response
   ↓
Update Provider
   ↓
Refresh screen
```

The same should happen for evidence, profile updates and verification changes.

Refreshing or reopening the app should not remove saved information.

## Error and Loading Handling

Every backend operation should handle:

```text
Loading
Success
Empty
Error
```

Examples:

```text
Loading skills...

No skills added yet.

Unable to load evidence.
Try again.
```

Do not leave empty screens when a request fails.

## Android Considerations

Since this is the **Android port** of the Skill Evidence Passport:

* Make touch targets comfortable.
* Use mobile-friendly forms.
* Avoid desktop-only navigation.
* Make lists scroll correctly.
* Make dialogs and bottom sheets usable on smaller screens.
* Handle Android back navigation properly.
* Request file permissions only when necessary.
* Keep upload and download flows suitable for Android.
* Test on different screen sizes.

## Evidence Files

Where file uploads are supported:

* Validate file type
* Validate file size
* Show upload progress where practical
* Handle failed uploads
* Store the file using the existing backend/storage system
* Save the file reference with the evidence record

Do not store unnecessary large files directly in the database.

## Security

Make sure:

* Authentication is handled through Supabase.
* Users can only access their own data.
* Verification functions are restricted to authorized users.
* Admin functions are restricted to admins.
* Sensitive keys are not exposed unnecessarily.
* Frontend visibility is not used as the only security mechanism.

## Offline Handling

A small local fallback can be used for temporary app state when the network is unavailable.

However, clearly distinguish offline/local data from data successfully saved to the server.

Do not show unsaved local information as verified or permanently stored.

## Document Verification

The existing `document_verifier.dart` can be used for basic evidence fingerprinting or duplicate checking.

Keep this feature simple.

For example:

```text
Uploaded Evidence
      ↓
Generate File Hash
      ↓
Check Existing Evidence
      ↓
Continue / Warn About Duplicate
```

Do not describe this as blockchain or tamper-proof verification unless there is an actual implementation providing those guarantees.

## Cleanup and Improvements

Review the existing Flutter project and fix:

* Broken imports
* Unused files
* Duplicate code
* Incorrect routes
* Fake dashboard numbers
* Hardcoded user information
* Broken API calls
* Missing loading states
* Missing error handling
* Forms that do not save
* Buttons that do nothing
* UI elements that are only visual placeholders

Do not rewrite the whole project unnecessarily.

Keep the existing Skill Evidence Passport functionality and improve the parts that are incomplete.

## Testing

Before considering the Android app complete, test this basic flow:

```text
Login
 ↓
Dashboard
 ↓
View Skills
 ↓
Add Skill
 ↓
Add Evidence
 ↓
Submit Evidence
 ↓
View Evidence Status
 ↓
Verifier Reviews Evidence
 ↓
Evidence Approved / Rejected
 ↓
Student Sees Updated Status
 ↓
Logout
 ↓
Login Again
 ↓
Saved Data Still Available
```

Also test basic failures such as:

```text
Wrong login
No internet
Invalid form
Failed upload
Empty data
Unauthorized access
```

## Final Goal

This project is **not a separate product**.

It is the **Flutter Android port of the Skill Evidence Passport**, so the app should stay focused on the same core purpose:

> A digital passport where students maintain their skills and provide evidence of those skills, while authorized users can review and verify that evidence.

Keep the application **basic, functional, connected to the real backend, and easy to maintain**. Avoid unnecessary enterprise terminology and avoid adding features that are only there to make the project look bigger.
