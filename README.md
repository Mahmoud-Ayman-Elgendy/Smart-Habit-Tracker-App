# Smart Habit Tracker (Flutter)

## Run
1. flutter create .        (inside this folder, to generate android/ ios/ folders)
2. Add INTERNET permission to android/app/src/main/AndroidManifest.xml (inside <manifest>, before <application>):
       <uses-permission android:name="android.permission.INTERNET"/>
3. flutter pub get
4. flutter run             (use an Android emulator or phone; SQLite does not work on Flutter Web)

## Course topics covered
| Requirement | Where |
|---|---|
| Add / edit / delete habits | home_screen.dart, habit_form_screen.dart, Dismissible |
| ListView | ListView.builder in home_screen.dart |
| Done / Not Done | Checkbox + toggleDone in habit_provider.dart |
| Form + validation | habit_form_screen.dart, settings_screen.dart |
| Navigation | Navigator.push / pop (result returned from form) |
| State management | Provider + ChangeNotifier (providers/) |
| SharedPreferences | settings_provider.dart (dark mode, user name) |
| SQLite | db/database_helper.dart |
| REST API | services/quote_service.dart (dummyjson.com/quotes/random) |
| JSON -> Dart model | models/quote.dart (Quote.fromJson) |

## Team
- Name 1 — ID
- Name 2 — ID
