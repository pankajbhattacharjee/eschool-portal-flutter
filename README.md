# Gangulidanga eSchool

A Flutter school portal for Gangulidanga Free Primary School. The app supports student and teacher accounts, class-wise homework/classwork/routine/announcement uploads, Google sign-in, password reset, and teacher-managed upload deletion.

## Main Features

- Student and teacher registration/sign-in
- Email/password authentication
- Google sign-in
- Teacher code protection for teacher access
- Class-wise and subject-wise upload management
- Optional document upload through Cloudinary
- Optional Google Drive link sharing
- Student dashboard for viewing uploaded work
- Teacher dashboard for upload and delete management

## Tech Stack

- Flutter
- Firebase Authentication
- Cloud Firestore
- Cloudinary unsigned upload preset
- Google Sign-In

## Firebase Setup

Enable these Firebase services:

- Authentication: Email/Password
- Authentication: Google
- Cloud Firestore

Firestore must contain:

```text
settings/app
  teacherCode: "your-teacher-code"
```

Deploy Firestore rules:

```powershell
firebase deploy --only firestore:rules
```

For Android Google sign-in, add the app SHA fingerprints in Firebase Project Settings, then download a fresh `google-services.json` and replace:

```text
android/app/google-services.json
```

## Android Build

Install Android SDK, command-line tools, platform tools, build tools, and the required NDK from Android Studio SDK Manager.

Then build the APK:

```powershell
flutter clean
flutter pub get
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Run On Phone

```powershell
flutter run -d DEVICE_ID
```

Example:

```powershell
flutter run -d RMX3686
```

## Notes

- Google Drive link is optional.
- Document upload works in the Android APK through the native Android document picker.
- Chrome/web testing does not support the native Android document picker.
- Do not commit build output folders such as `build/`, `.dart_tool/`, or Gradle caches.
