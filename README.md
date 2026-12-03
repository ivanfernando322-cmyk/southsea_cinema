# Southsea Cinema

Southsea Cinema is a Flutter app for browsing the available films, selecting tickets, managing a basket, saving bookings locally and updating customer settings.

The app is configured to run on Android only.

## Screenshots

![Home page](images/home.png)

![Movie listing](images/movie_listing.png)

![Basket](images/basket.png)

![Settings](images/settings.png)

![Navigation drawer](images/navigation_drawer.png)

## Features

### Film listing

- Loads the film catalogue from `assets/data/movies.json`.
- Displays each film poster, title, age rating, screening time, synopsis and ticket price.
- Shows loading and asset-loading error states.
- Uses a card for each film with a **Book tickets** button.

### Ticket selection

- Opens the selected film in a dedicated listing view.
- Allows between 1 and 5 tickets to be selected.
- Updates the live subtotal when the ticket quantity changes.
- Adds the selected tickets to an in-memory basket with **Add to order**.

### Basket and bookings

- Lists basket items and allows individual items to be removed.
- Displays the total ticket count and total amount to pay.
- Saves a booking in the local SQLite database when **Checkout** is pressed.
- Generates a sequential booking number and clears the basket after successful checkout.
- Displays past bookings in descending booking-number order.
- Creates `cinema_data.db` with three example bookings when it is first created.

### Settings

- Saves a customer name, address and email address.
- Saves the newsletter preference.
- Saves and applies a light or dark theme preference.
- Uses `shared_preferences` for settings persistence.

### Navigation and appearance

- The navigation drawer contains **Home**, **My Basket** and **My Settings** links.
- The app includes custom Southsea Cinema light and dark themes.
- Web, iOS and desktop targets are rejected by the app's platform check.

## Prerequisites

- macOS with Zsh
- Flutter SDK
- Android Studio
- Android SDK
- An Android Virtual Device (AVD)
- JDK 21

The Android build uses Gradle 8.14, which is not compatible with Java 25. You can point Flutter to JDK 21 with:

```bash
flutter config --jdk-dir=/path/to/jdk-21
```

## Installation

From the project directory, download the Flutter dependencies:

```bash
flutter pub get
```

## Running on an Android Emulator

Start or create an Android emulator in Android Studio, then confirm that Flutter detects it:

```bash
flutter devices
```

If the emulator is not running, list the configured emulators:

```bash
flutter emulators
```

Launch an emulator by name:

```bash
flutter emulators --launch <emulator-name>
```

Run the app on the Android emulator:

```bash
flutter run -d <android-device-id>
```

## Running Tests

Run the complete test suite:

```bash
flutter test
```

Run one test file:

```bash
flutter test test/views/basket_screen_test.dart
```

Run static analysis:

```bash
flutter analyze
```

## Test Coverage

Generate coverage data:

```bash
flutter test --coverage
```

This writes coverage information to `coverage/lcov.info`. View the coverage percentages in VS Code using the **Flutter Coverage** extension by **Flutterando** in the Testing view.

## Project Structure

```text
southsea_cinema/
├── android/
├── assets/
│   ├── data/
│   │   └── movies.json
│   └── images/
├── lib/
│   ├── constants.dart
│   ├── main.dart
│   ├── database/
│   │   └── cinema_db.dart
│   ├── models/
│   ├── repositories/
│   ├── views/
│   │   ├── basket_screen.dart
│   │   ├── home_view.dart
│   │   ├── movie_listing.dart
│   │   └── settings_screen.dart
│   └── widgets/
├── test/
│   ├── database/
│   ├── models/
│   ├── repositories/
│   ├── views/
│   ├── widgets/
│   └── main_test.dart
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

## Dependencies

### Runtime

- `shared_preferences` for customer settings and theme preferences
- `sqflite` for local SQLite booking storage
- `path` for constructing the SQLite database path
- `cupertino_icons` for Cupertino-style icons

### Testing

- `flutter_test` for widget and unit tests
- `flutter_lints` for static analysis rules
- `sqflite_common_ffi` for SQLite tests
- `shared_preferences_platform_interface` as a test-only shared preferences package
