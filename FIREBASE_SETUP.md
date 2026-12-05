# Firebase setup (one time)

## 1) Firebase console (console.firebase.google.com)
1. Create a project (e.g. smart-habit-tracker).
2. Build > Authentication > Get started > Sign-in method > enable **Email/Password**.
3. Build > Firestore Database > Create database (start in test mode, pick any region).
4. Firestore > Rules, paste then Publish:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/habits/{habitId} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

## 2) In your project terminal
```
flutter pub add firebase_core firebase_auth cloud_firestore
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```
- In `flutterfire configure` choose your project and tick **android**.
- Answer **yes** when it asks to overwrite `lib/firebase_options.dart`.

## 3) Run
```
flutter clean
flutter pub get
flutter run
```
If the build complains about minSdk, open android/app/build.gradle.kts and set `minSdk = 23`.

Without step 2 the app still works: it just runs in local (guest) mode.
