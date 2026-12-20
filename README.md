# Studify

A study planner for keeping deadlines and focus sessions in one place. Tasks, subjects and appearance preferences stay on the device.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/agenda-dark.png">
  <img src="docs/agenda.png" alt="Studify desktop agenda with example deadlines, a 25-minute focus timer and daily progress">
</picture>

[Dark preview](docs/agenda-dark.png) · [Light preview](docs/agenda.png)

## Plan a study day

1. In **Settings**, add a subject if you want to group coursework.
2. Select **New task**. Choose a deadline, priority and type, such as an exam, reading or project.
3. Open **Today** to see overdue work, deadlines for today and what comes next. Start a 15, 25, 45 or 60-minute focus session. You can switch tabs without losing the timer.
4. In **Tasks**, search titles, notes, types and subjects. Filter by status or sort by priority. Check off completed work or reopen it.
5. In **Calendar**, choose a date to inspect its deadlines or jump back to today.

The daily bar tracks tasks due today. The weekly count uses completion dates starting Monday. The screenshot uses sample tasks. A new installation starts empty.

## Run locally

Built with Flutter 3.50.1 and Dart 3.14. Use the Flutter SDK with a supported device or Chrome.

```sh
cd application/main
flutter pub get
flutter run -d chrome
```

## Verify

From the Flutter project directory, run the following commands.

```sh
flutter analyze lib test
flutter test
flutter build web --release --no-web-resources-cdn
```

Tests cover mobile and desktop navigation, search, focus controls, subject selection, task operations, validation, record recovery and persistence across database restarts.

## Storage and scope

Provider connects the screens to repositories and Hive services. Existing adapter IDs and box names are preserved. There is no remote sync. Clearing browser site data removes that browser's local planner. The focus timer runs while the app is open and resets on a full restart.

## Project history

This personal edition builds on the [Studify team project](https://github.com/yin-kay/Studify), starting from the local development branch at `f24f105`. The original authors and commit history are preserved. The redesign adds the responsive agenda, focus sessions, task search and category controls.
