# Nizam – رفيقك لحياة أحسن

**Lead developer: Ahmed Badr (أحمد بدر)** · © 2026 Ahmed Badr. All rights reserved.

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
<p>
  <img src="docs/screenshots/mushaf_arabic.png" width="24%" alt="The mushaf" />
  <img src="docs/screenshots/mushaf_midnight.png" width="24%" alt="Mushaf with translation, Midnight" />
  <img src="docs/screenshots/theme_glassLight_home.png" width="24%" alt="Home, Glass Light" />
  <img src="docs/screenshots/achievements.png" width="24%" alt="Streaks and badges" />
</p>
<p>
  <img src="docs/screenshots/planner.png" width="24%" alt="Day plan" />
  <img src="docs/screenshots/study.png" width="24%" alt="Study" />
  <img src="docs/screenshots/stats.png" width="24%" alt="Statistics and insights" />
  <img src="docs/screenshots/theme_sunset_home.png" width="24%" alt="Home, Sunset" />
</p>

All screenshots are rendered at 360 × 800 dp, the size of a small budget
Android phone. There are more in `docs/screenshots/`.

## What is built so far

The app is being built in six phases. **Phases 1 to 5 are done.** Phase 6 was dropped on purpose: Nizam stays
fully local, with no account, no cloud and no AI service.

| Phase | Contents | Status |
| --- | --- | --- |
| 1 | Project setup, database, Home, To-Do, Habits, backup | Done |
| – | Theme system: six themes, accent colours, fonts | Done |
| 2 | Prayer tracker, adhkar, Quran wird, Qibla | Done |
| 3 | Study, Smart Planner | Done |
| 4 | Gym, Nutrition, Sleep and mood | Done |
| 5 | Stats, insights, home-screen widget, daily review | Done |
| 6 | ~~Cloud sync, AI companion~~ | Dropped: the app stays fully local |
| – | Health tab, step counter, smartwatch data | Done |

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

### Phase 2 features: the Worship tab

**Prayer times and tracker**
- Prayer times are calculated on the phone, with no internet, for the
  Egyptian General Authority, Muslim World League, Umm al-Qura, Karachi or
  ISNA method, and standard or Hanafi Asr.
- Location: pick one of 51 bundled cities (every Egyptian governorate
  capital plus the region's major cities, each with its usual method), or
  tap *Use my location* for a single coarse reading. Nothing is tracked in
  the background.
- Next-prayer card with a countdown; today's five prayers (Dhuhr becomes
  Jumu'ah on Fridays). Tick a prayer, or tap it to log *on time*, *made up
  late* or *missed*, and whether it was prayed in congregation.
- A 7-day overview; tap any dot to fix a past day.
- A notification as each prayer time begins, plus morning and evening adhkar
  reminders (30 minutes after Fajr and Asr). Both can be turned off in
  Settings.
- Prayers whose time has begun count towards the life score, and Home shows
  today's prayers once a location is set.

**Adhkar**
- Morning, evening, after-prayer and before-sleep adhkar from Hisn
  al-Muslim, each with its source and repeat count.
- Tap a dhikr to count it. Finishing a collection ticks it off for the day.

**Quran wird**
- A daily goal in pages of the 604-page Madani mushaf, with how long a
  khatma takes at that pace.
- Log what you read; the app remembers where you stopped and shows the
  surah, juz and page to continue from, khatmas completed and your reading
  streak.
- Once a goal is set, it counts towards the life score.

**Qibla**
- The bearing and distance to the Kaaba from your location, and a compass
  dial that tells you which way to turn. Phones without a compass still get
  the angle from north.

### Phases 3 to 5: the rest of your day

Open them from **Your areas** at the bottom of Home.

**Day plan (Smart Planner)**
- Builds the rest of today around the prayer times: tasks with a time stay
  put, important tasks come first, then the rest of your study goal (split
  into focus blocks), your Quran wird and other tasks, with short breaks in
  between. Whatever doesn't fit before your day ends is listed separately.

**Study**
- Subjects with a weekly goal, time per subject this week, a 7-day chart and
  your study streak.
- A focus timer (25 + 5 minutes by default) that logs the time by itself
  and keeps running with the screen off, plus manual logging.
- Exams with a countdown.

**Gym**
- Log workouts set by set, or start from Push / Pull / Legs / Full body /
  home templates. Weekly count and volume, plus personal records per
  exercise.

**Food & water** and **Sleep & mood**
- Water counter, meals with calories and protein against optional targets.
- Bedtime and wake time, sleep quality, mood, energy and a note, with
  7-day charts.

**Statistics and insights**
- The week at a glance across every area, and a coach that runs entirely on
  your phone. It looks at your own numbers and tells you things like "your
  mood is a point higher after 7 hours of sleep", "on-time prayers dropped
  this week", or "two habits are still open tonight".

**Goals**
- Settings → My goals: daily study, water, calories and protein, focus and
  break length, when your day starts and ends, and an optional evening
  "review your day" notification. Every goal you set joins the life score.

**Home-screen widget**
- Long-press the home screen → Widgets → Nizam: the next prayer and today's
  score, updated by the app.

### Fitness, food and the diary

- **Exercise library:** 52 exercises with photos of the start and end
  position, played as a short loop. Browse by muscle group, swipe from one
  to the next, or jump with the thumbnail index. Each one shows the muscles
  worked, a form tip in Arabic, step-by-step instructions, and your own
  history of it.
- **Detailed workout log:** every set records what fits the exercise:
  weight × reps, bodyweight reps for push-ups, pull-ups and dips (extra
  weight optional), seconds for a plank, minutes and km for cardio. Rate
  the effort and see the calories burned as you log. Templates include
  Push, Pull, Legs, Full body, Calisthenics, Home and Cardio, and personal
  records include bodyweight max reps.
- **Activity & body:** log walking, running, cycling, swimming, football
  and 8 more activities, with calories burned. Weigh-ins with a chart, and a
  profile (height, age, sex, goal) for your metabolic rate and a suggested
  daily calorie target. Today's energy balance shows eaten, burned and
  remaining calories.
- **Food:** calories, protein, carbs and fat against your targets, and a
  quick-add list of everyday Egyptian foods (ful, ta'ameya, koshary…) with
  adjustable servings.
- **Mushaf index:** jump to any page, juz or surah from inside the reader.
- **Diary:** private entries with mood, pinning and search. Lock it with a
  PIN (only a salted hash is stored, and it relocks when you leave the app),
  and share one entry or all of them.

Calories are estimates (MET values from the Compendium of Physical
Activities, Mifflin–St Jeor for the metabolic rate). They're good for
trends, not lab measurements.

### The Health tab («صحتي»), steps and smartwatches

The fourth tab gathers everything about your body. (Settings moved to the
⚙️ gear at the top of Home.)

- **Today's rings:** steps, water, calories and active minutes against your
  goals. Tap a ring to open its section.
- **Quick logging:** a glass of water, a meal, an activity or last night's
  sleep in one tap.
- **Step counter:** today's steps, distance and calories burned, a daily
  goal (8,000 by default), a streak of days that reached it, and the last 7
  and 30 days. Steps also count towards the day's score.
- **Smartwatches:** Nizam reads **Health Connect**, Android's shared health
  store. Samsung Health, Google Fit, Fitbit, Garmin Connect, Mi Fitness,
  Zepp and other watch apps write there, so turning on sharing in your
  watch's app brings in its steps, distance, active calories, heart rate,
  sleep and weigh-ins. Sleep and weight only fill days you have not logged
  yourself, so nothing you typed is overwritten.
- **No watch?** The phone's own step sensor works with no other app.
- Read only: Nizam never writes to Health Connect, and nothing leaves the
  phone. On Android 13 and older, Health Connect is a separate app from the
  Play Store; the app offers to open its page.

### Growth: never stop getting better

- **The full Quran (mushaf):** all 604 pages of the Madani mushaf in Arabic,
  with the Saheeh International English translation. Read in Arabic only,
  Arabic with English, or English, at any size. Tap an ayah to read and
  copy it with its translation. *Read up to here* adds the pages to your
  daily wird, and the app remembers where you stopped.
- **Streaks with no ceiling:** all five prayers, study, Quran, morning and
  evening adhkar, gym weeks, habits and days above 70%. Every streak counts
  your whole history, so 345 days shows as 345 days.
- **Badges:** twelve achievements with bronze → silver → gold → platinum →
  diamond tiers, then endless *Legend* levels.
- **Weekly challenge** on Home: accept it, or ask for another.
- **Monthly report:** "your best version", each month against the one
  before.
- **Spaced revision:** add a lesson and revise it after 1, 3, 7, 21 and 60
  days. Revisions due today go into the day plan.
- *Never miss twice* and Friday-reflection insights, and *beat last time*
  hints in the workout editor.

### Themes

Open **Settings → Theme & colours**. Every choice is applied to the whole
app the moment you tap it, with an animated transition.

| Theme | Look |
| --- | --- |
| Automatic | Classic Light or Dark, following the phone |
| Classic Light / Classic Dark | Standard Material 3 |
| Glass | Liquid Glass: deep blur, a bright rim of light on every card, a floating frosted tab bar |
| Glass Light | The same, milky white over soft pastels |
| Midnight | True black for AMOLED screens with one neon accent |
| Sand | Warm beige with an Islamic geometric star pattern |
| Ocean | Deep blue fading into teal |
| Rose / Lavender | Soft blush pink / lilac |
| Forest / Mocha / Nord | Deep evergreen / warm coffee / cool arctic slate |
| Sunset | Plum fading into ember |

**Customize** (in the same screen): corner style (sharp, rounded, extra
round), text size, *reduce motion*, and which cards appear on Home.
Pages slide and fade in smoothly, and cards sink slightly under your finger.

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
3. Scroll down to **Artifacts** and download **nizam-android-apk**.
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

### Prayer alerts

Prayer times change a little every day, so alerts are scheduled one week
ahead and topped up every time you open the app. If you don't open Nizam
for more than a week, the alerts stop until you open it again.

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
│   ├── theme/                    14 themes, contrast checks, backgrounds,
│   │                             page transitions
│   ├── platform/                 Small bridges to Android (wallpaper colour,
│   │                             location, compass)
│   ├── time/                     Date helpers (weeks start on Saturday),
│   │                             unlimited day / week streaks
│   ├── utils/                    Id generation
│   ├── widgets/                  Reusable widgets (glass cards, progress
│   │                             ring, charts, steppers, rating faces…)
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
    ├── deen/                     The Worship tab that hosts the next four
    ├── prayer/
    │   ├── domain/               Prayer-time maths, Qibla bearing, prayer log
    │   ├── data/                 Bundled cities, Drift repository, alerts
    │   └── presentation/         Prayer cards, settings, Qibla compass
    ├── adhkar/                   Bundled adhkar, counter, daily log
    ├── quran/
    │   ├── domain/               Mushaf page index, reading log, progress
    │   ├── data/                 Full-text mushaf loader, page / juz map
    │   └── presentation/         Wird card and screen, mushaf/ (index, reader,
    │                             go-to-page)
    ├── study/                    Subjects, sessions, exams, focus timer
    ├── planner/                  Smart day planner around the prayers
    ├── gym/                      Exercise library (photos, tips, MET),
    │                             workouts by exercise type, records
    ├── health/                   Food & macros, quick-add foods, water,
    │                             sleep & mood, activities, weight, energy
    ├── diary/                    PIN-locked, shareable diary
    ├── stats/                    Statistics, offline insights coach, score
    │                             history, daily review, widget text
    ├── growth/                   All-time streaks, badges, weekly challenge,
    │                             monthly report, spaced revision
    ├── habits/
    │   ├── domain/               Habit, streak statistics, suggestions
    │   ├── data/                 Drift repository, reminder scheduler
    │   └── presentation/         Screens, editor sheet, heatmap, controller
    └── settings/
        ├── domain/               AppSettings
        ├── data/                 SharedPreferences storage
        └── presentation/         Settings, appearance (themes, customize,
                                  Home layout), goals

assets/quran/                     Quran text + English translation (Tanzil)
assets/exercises/                 Exercise photos (free-exercise-db)
packages/nizam_ios/               iOS plugin: location and compass (Swift)
ios/                              Xcode project (prepared by tool/ios/)
assets/fonts/                     Cairo, Tajawal, IBM Plex Sans Arabic,
                                  Amiri Quran (with their licences)
test/                             Unit, database and UI tests
tool/screenshots_test.dart        Renders every screen in every theme
android/                          Android project (manifest, icons, Gradle);
                                  MainActivity.kt answers location, compass
                                  and wallpaper questions, NizamWidget.kt is
                                  the home-screen widget
.github/workflows/build.yml       Analyze + test + Android APK, and a job
                                  that renders all screenshots
```

### Fully local, sync-ready

Nizam has no account and no server: everything stays on the phone (back it
up from Settings → Backup). Cloud sync was dropped on purpose, but the
database is still shaped so it could be added later without a migration:
every row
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
If you don't have Flutter installed, push anyway: when the generated code
(database or translations) is out of date, the GitHub build uploads the
fresh files as a **generated-code** artifact. Copy them into `lib/` and
commit them.
The translations are also regenerated automatically by `flutter run`.

**Seeing the UI without a phone:** every GitHub build also runs a
`screenshots` job that renders every screen (in a light and a dark theme)
and every theme's Home, Tasks and Habits screens with demo data. Download
the **screenshots** artifact from the run to review them.

**Database versions:** 1 (Phase 1), 2 (prayer, adhkar and Quran logs),
3 (study, gym, food, sleep and mood), 4 (spaced revision), 5 (detailed
sets, effort and calories, carbs and fat, activities, weigh-ins, diary). Each upgrade is a
step in `AppDatabase.migration`, and backups from older versions restore
into newer ones.

To add or change UI text, edit `lib/l10n/app_ar.arb` and
`lib/l10n/app_en.arb` (the same key in both files).

## Credits

- **Lead developer and owner:** Ahmed Badr (أحمد بدر).

- **Quran text:** Tanzil Quran Text (Uthmani, version 1.1), © 2007–2026
  Tanzil Project, CC BY 3.0, <https://tanzil.net>. The text is included
  verbatim with its copyright notice and must not be changed
  (`assets/quran/quran-uthmani.txt`).
- **English translation:** Saheeh International, from Tanzil
  (`assets/quran/en.sahih.txt`). Tanzil provides translations for
  non-commercial use. If the app is ever sold, swap it for a public-domain
  translation such as Pickthall's.
- **Exercise photos and instructions:** free-exercise-db
  (<https://github.com/yuhonas/free-exercise-db>), released into the
  public domain (The Unlicense). Arabic names and tips are Nizam's own.
- **Quran typeface:** Amiri Quran, © The Amiri Project Authors, SIL Open
  Font License (`assets/fonts/AmiriQuran-OFL.txt`).

- Interface typefaces, all under the SIL Open Font License (the licence texts are next
  to the font files in `assets/fonts/`):
  [Cairo](https://fonts.google.com/specimen/Cairo),
  [Tajawal](https://fonts.google.com/specimen/Tajawal) and
  [IBM Plex Sans Arabic](https://fonts.google.com/specimen/IBM+Plex+Sans+Arabic).
