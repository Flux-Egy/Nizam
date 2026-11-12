# Nizam – رفيقك لحياة أحسن

An offline-first "life companion" Android app for a student: prayers, tasks,
habits, study, gym, nutrition and sleep in one place. The interface is in
Egyptian Arabic (right-to-left), with English as a second language, in light
and dark themes.

Everything is saved on the phone in a local database, so the app works with
no internet at all.

<p>
  <img src="docs/screenshots/home.png" width="24%" alt="Home, Classic Light" />
  <img src="docs/screenshots/theme_glass_home.png" width="24%" alt="Home, Glass theme" />
  <img src="docs/screenshots/theme_midnight_habits.png" width="24%" alt="Habits, Midnight theme" />
  <img src="docs/screenshots/theme_sand_home.png" width="24%" alt="Home, Sand theme" />
</p>
<p>
  <img src="docs/screenshots/appearance.png" width="24%" alt="Theme picker" />
  <img src="docs/screenshots/tasks_matrix.png" width="24%" alt="Eisenhower matrix" />
  <img src="docs/screenshots/habit_detail.png" width="24%" alt="Habit details" />
  <img src="docs/screenshots/theme_ocean_home.png" width="24%" alt="Home, Ocean theme" />
</p>

All screenshots are rendered at 360 × 800 dp, the size of a small budget
Android phone. There are more in `docs/screenshots/`.

## What is built so far

The app is being built in six phases. **Phase 1 is done.**

| Phase | Contents | Status |
| --- | --- | --- |
| 1 | Project setup, database, Home, To-Do, Habits, backup | Done |
| – | Theme system: six themes, accent colours, fonts | Done |
| 2 | Prayer tracker, adhkar, Quran wird, Qibla | Not started |
| 3 | Study, Smart Planner | Not started |
| 4 | Gym, Nutrition, Sleep and mood | Not started |
| 5 | Stats, home-screen widgets, notification polish | Not started |
| 6 | Supabase sync, AI companion | Not started |

### Phase 1 features

**Home**
- Greeting, today's date, and a daily *life score* (habits and tasks for now;
  each later module adds its own part to the score).
- Ayah / hadith / saying of the day, bundled in the app.
- Today's tasks and today's habits, tickable right from the Home screen.

**To-Do**
- Due date and time, priority, category (Study, Gym, Home, Personal, Deen),
  subtasks, notes.
- Repeating tasks: daily, specific weekdays, weekly, monthly. Finishing one
  creates the next occurrence.
- Reminders as local notifications (at the due time, or 10 min / 30 min /
  1 hour / 1 day before).
- Views: Today, Upcoming, Eisenhower matrix, Completed.
- Swipe to complete or delete (with undo), long-press and drag to reorder
  today's list, drag tasks between matrix boxes, quick-add bar.

**Habits**
- Good habits (every day, specific days, or X times a week) and bad habits
  to quit with a "days clean" counter.
- Icon and colour per habit, optional daily reminder, ready-made suggestions.
- Streaks, best streak, 30-day completion rate, and a GitHub-style calendar
  you can tap to fix past days.
- Archive and restore.

**Settings**
- Language (Arabic / English), your name.
- Notification switch per module.
- JSON backup: share it, save it to the phone, and restore from a file.

### Themes

Open **Settings → Theme & colours**. Every choice is applied to the whole
app the moment you tap it, with an animated transition.

| Theme | Look |
| --- | --- |
| Automatic | Classic Light or Dark, following the phone |
| Classic Light / Classic Dark | Standard Material 3 |
| Glass | Frosted, blurred cards over a soft gradient mesh |
| Midnight | True black for AMOLED screens with one neon accent |
| Sand | Warm beige with an Islamic geometric star pattern |
| Ocean | Deep blue fading into teal |

- **Accent colour:** ten colours, the theme's own, or *wallpaper colours*
  (Material You, Android 12 and newer).
- **Fonts:** Cairo, Tajawal and IBM Plex Sans Arabic, all bundled so they
  work offline.
- **Reduce blur:** turns off the Glass theme's live blur on slower phones.
  (The blurred cards already share a single backdrop layer to stay cheap.)
- **Readable everywhere:** every theme is checked by automated tests to keep
  text at a contrast of at least 4.5:1, with every accent colour, including
  awkward ones a wallpaper could produce. In Glass the background is kept
  dark enough that text stays readable wherever a card happens to sit.
- **No hard-coded colours:** widgets take every colour from the theme
  (`lib/core/theme/`), which is what makes adding another theme a matter of
  one function.

---

## Getting the app on your phone

There are two ways. The first needs nothing installed on your computer.

### Option A: download the APK built by GitHub

Every time code is pushed, GitHub builds the app automatically.

1. Open the repository on GitHub and click the **Actions** tab.
2. Click the newest run with a green tick.
3. Scroll down to **Artifacts** and download **nizam-apk**.
4. Unzip it, copy `app-release.apk` to your phone and open it.
   Android will ask you to allow installing from this source: allow it.

### Option B: build it yourself

You only do steps 1 to 3 once.

#### 1. Install Flutter

1. Install **Git**: <https://git-scm.com/downloads>
2. Install **VS Code**: <https://code.visualstudio.com>
3. In VS Code open the Extensions panel (`Ctrl+Shift+X`), search for
   **Flutter** and install it.
4. Press `Ctrl+Shift+P`, type **Flutter: New Project**, and when VS Code says
   it cannot find the Flutter SDK choose **Download SDK**. Pick a simple
   folder such as `C:\src` (no spaces in the path), then choose
   **Add SDK to PATH**.
5. Close VS Code and open it again.

The official guide, with pictures, is at
<https://docs.flutter.dev/get-started/install>.

This project was built and tested with **Flutter 3.50**.

#### 2. Install the Android tools

1. Install **Android Studio**: <https://developer.android.com/studio>.
   Open it once and let the setup wizard download the Android SDK.
2. In Android Studio open **More Actions → SDK Manager → SDK Tools**, tick
   **Android SDK Command-line Tools** and click Apply.
3. Open a terminal (in VS Code: **Terminal → New Terminal**) and run:

   ```
   flutter doctor --android-licenses
   ```

   Type `y` to accept each licence.
4. Check everything:

   ```
   flutter doctor
   ```

   You want a green tick next to **Flutter** and **Android toolchain**.
   The other lines (Chrome, Visual Studio, Xcode) do not matter for this app.

#### 3. Prepare your phone

1. Open **Settings → About phone** and tap **Build number** seven times
   until it says you are a developer.
2. Go to **Settings → System → Developer options** and turn on
   **USB debugging**. On Xiaomi / Redmi / Poco phones also turn on
   **Install via USB**.
3. Connect the phone with a USB cable and tap **Allow** on the prompt that
   appears on the phone.
4. Check that Flutter sees it:

   ```
   flutter devices
   ```

#### 4. Run the app

In a terminal, inside the project folder:

```
flutter pub get
flutter run
```

The first build takes several minutes. After that, while `flutter run` is
open, press `r` in the terminal to see code changes instantly (hot reload).

#### 5. Build a release APK

```
flutter build apk --release
```

The file is written to `build/app/outputs/flutter-apk/app-release.apk`.
Copy it to any phone and install it.

For smaller files (one per processor type) use
`flutter build apk --release --split-per-abi`; most phones need the
`arm64-v8a` one.

#### 6. (Optional) sign the APK with your own key

Without this step the release APK is signed with a debug key. That is fine
for your own phone. Use your own key if you plan to share updates with other
people, because Android only installs an update that is signed with the same
key as the installed app.

1. Create a key (run once, and remember the password you choose):

   ```
   keytool -genkey -v -keystore nizam-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias nizam
   ```

2. Move `nizam-release.jks` into the `android/app/` folder.
3. Create the file `android/key.properties` with this content:

   ```
   storeFile=nizam-release.jks
   storePassword=YOUR_PASSWORD
   keyAlias=nizam
   keyPassword=YOUR_PASSWORD
   ```

4. Build again with `flutter build apk --release`.

Keep the `.jks` file and the password somewhere safe. Both files are ignored
by git on purpose, so they are never uploaded.

### If reminders arrive late or not at all

Some phones (Xiaomi, Oppo, Realme, Huawei, Samsung) stop apps in the
background to save battery. Open **Settings → Apps → Nizam → Battery** and
choose **No restrictions**, and allow **Autostart** if your phone has that
setting.

---

## How the code is organised

The project follows a feature-first clean architecture. Each feature has
three layers:

- **domain**: plain Dart classes and rules (what a task is, how a streak is
  counted). No Flutter, no database. This is the part covered most by tests.
- **data**: where things are stored (the Drift database) and scheduled
  (notifications).
- **presentation**: screens, widgets and Riverpod providers.

```
lib/
├── main.dart                     App entry point: starts services, runs the app
├── app.dart                      Root widget: theme, language, router
├── l10n/                         All UI text
│   ├── app_ar.arb                Arabic (the source language)
│   ├── app_en.arb                English
│   └── l10n.dart                 context.l10n helper
├── core/                         Shared by every feature
│   ├── database/
│   │   ├── tables.dart           Table definitions (Drift)
│   │   ├── app_database.dart     The database class + migrations
│   │   └── app_database.g.dart   Generated, do not edit
│   ├── backup/                   JSON export / restore
│   ├── notifications/            Local notifications behind an interface
│   ├── router/                   Navigation (go_router) + bottom bar
│   ├── theme/                    Themes, contrast checks, backgrounds
│   ├── platform/                 Small bridges to Android (wallpaper colour)
│   ├── time/                     Date helpers (weeks start on Saturday)
│   ├── utils/                    Id generation
│   ├── widgets/                  Reusable widgets (cards, progress ring…)
│   └── providers.dart            App-wide Riverpod providers
└── features/
    ├── home/
    │   ├── domain/               Life score, daily quote
    │   ├── data/                 Bundled ayat / hadith / sayings
    │   └── presentation/         Home screen and its cards
    ├── tasks/
    │   ├── domain/               Task, recurrence rules, list filters
    │   ├── data/                 Drift repository, reminder scheduler
    │   └── presentation/         Screens, editor sheet, matrix, controller
    ├── habits/
    │   ├── domain/               Habit, streak statistics, suggestions
    │   ├── data/                 Drift repository, reminder scheduler
    │   └── presentation/         Screens, editor sheet, heatmap, controller
    └── settings/
        ├── domain/               AppSettings
        ├── data/                 SharedPreferences storage
        └── presentation/         Settings screen and controller

test/                             Unit, database and UI tests
tool/screenshots_test.dart        Regenerates docs/screenshots
android/                          Android project (manifest, icons, Gradle)
.github/workflows/build.yml       Automatic analyze + test + APK build
```

### Ready for sync

Phase 6 adds cloud sync. The database is already shaped for it: every row
has a client-generated id, an `updatedAt` timestamp (for last-write-wins), a
`deletedAt` tombstone instead of being physically deleted, and an `isDirty`
flag for changes that have not been uploaded yet.

---

## Working on the code

```
flutter analyze                          Check the code for problems
flutter test                             Run all tests
dart run build_runner build              Regenerate the database code
flutter gen-l10n                         Regenerate the translations
flutter test tool/screenshots_test.dart --update-goldens
                                         Regenerate the README screenshots
```

Run `build_runner` after changing anything in `lib/core/database/tables.dart`.
The translations are also regenerated automatically by `flutter run`.

To add or change UI text, edit `lib/l10n/app_ar.arb` and
`lib/l10n/app_en.arb` (the same key in both files).

## Credits

- Typefaces, all under the SIL Open Font License (the licence texts are next
  to the font files in `assets/fonts/`):
  [Cairo](https://fonts.google.com/specimen/Cairo),
  [Tajawal](https://fonts.google.com/specimen/Tajawal) and
  [IBM Plex Sans Arabic](https://fonts.google.com/specimen/IBM+Plex+Sans+Arabic).
