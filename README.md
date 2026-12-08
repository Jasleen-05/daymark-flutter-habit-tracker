# Daymark

Daymark is a small Flutter habit tracker built as a portfolio project. Add routines, check them off by date, and review the same history in a weekly recap.

## What it demonstrates

- Reusable Flutter widgets and Material 3 styling.
- Responsive navigation: a bottom bar on phones and a navigation rail on wide screens.
- Form validation, dialogs, date selection, and accessible completion controls.
- `ChangeNotifier` state with an `AnimatedBuilder` UI.
- A habit model with JSON conversion and streak calculations.
- A repository interface with local storage through `SharedPreferencesAsync`.
- Unit and widget tests for the model, state changes, and main user flow.

## Run it

Open this folder in VS Code or Android Studio, then run these commands in the project terminal:

```sh
flutter pub get
flutter run -d chrome
```

For Android, connect a phone with USB debugging enabled or start an Android emulator, then run:

```sh
flutter run -d <device-id>
```

See available device IDs with `flutter devices`.

## Check the project

```sh
flutter analyze
flutter test
```

## First launch

Daymark starts with three clearly labeled example routines so the screens and weekly chart have useful content. The examples are not real user activity. The first change turns them into your local list. Data stays on the current device or browser; this version does not sync to an account or cloud service.

## Project structure

```text
lib/
  app/                         App setup
  core/                        Date helpers and theme
  features/habits/
    domain/                    Habit model and streak rules
    data/                      Local-storage repository
    state/                     Screen state and habit actions
    presentation/               Today, routines, insights, and details
test/
  features/habits/             Model and view-model tests
  support/                     In-memory repository for tests
```

## Resume bullet draft

Built **Daymark**, a responsive Flutter habit tracker with date-based check-ins, streak calculations, weekly insights, local persistence, and unit/widget test coverage using a simple model–repository–view-model structure.

Be ready to explain how the repository and `ChangeNotifier` keep storage and UI concerns separate.

