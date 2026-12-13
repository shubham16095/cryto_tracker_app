# Crypto Tracker App

A cross-platform cryptocurrency market tracker built with Flutter and Dart. The app fetches live ticker data from the public [CoinLore REST API](https://api.coinlore.net/api/tickers/) and presents prices, market changes, and supply information in a searchable interface.

The ticker endpoint returns the top 100 coins by default. Data is fetched when the app opens and can be refreshed with pull-to-refresh; the app does not stream prices continuously.

## Features

- **Splash screen:** Shows `assets/logo.png` on a white background, with a Bitcoin icon fallback if the image cannot load. Automatically opens the market feed after two seconds.
- **Live market feed:** Makes an HTTP GET request to CoinLore, shows a loading indicator while fetching, and displays each coin's name, symbol, USD price, and 24-hour percentage change.
- **Trend indicators:** Uses a green upward arrow for non-negative 24-hour changes and a red downward arrow for negative changes.
- **Search:** Toggleable search filters the loaded tickers immediately by coin name or symbol, case-insensitively.
- **Pull-to-refresh:** Re-fetches ticker data from CoinLore.
- **Coin details:** Tapping a ticker opens a detail card with its symbol, name, USD and BTC prices, 1H/24H/7D changes, market cap, 24-hour volume, total supply, circulating supply, and maximum supply.
- **Defensive UI handling:** Parses percentage changes with `double.tryParse`, provides display fallbacks for missing values, guards async state updates with `mounted`, and handles request failures without leaving the loading indicator active.

## Screens and implementation

The app flow is `SplashScreen` → `HomePage` → `DetailPage`. The current UI and API logic are implemented together in `lib/main.dart`.

The initial FlutLab prototype was built for Android, iOS, and Web. A subsequent stability and UX pass added HTTP status and exception handling, lifecycle guards, safer numeric parsing, live name/symbol search, controller disposal, pull-to-refresh, and the splash-image fallback.

VS Code launch profiles for debug, profile, and release modes are included, along with recommended Dart and Flutter extensions.

## Project structure

```text
Cryto_tracker_app/
├── .vscode/
│   ├── extensions.json        # Recommended Dart and Flutter extensions
│   └── launch.json            # Debug, profile, and release launch profiles
├── android/                   # Android Gradle project and app manifest
├── assets/
│   └── logo.png               # Splash-screen logo
├── ios/                       # iOS Runner project and storyboards
├── lib/
│   └── main.dart              # App screens, CoinLore requests, and UI logic
├── test/                      # Flutter test directory
├── web/                       # Web entry point, manifest, and icons
├── analysis_options.yaml      # Dart analyzer and lint rules
├── pubspec.lock
└── pubspec.yaml               # Flutter dependencies and asset registration
```

## Getting started

### Prerequisites

- Flutter SDK with Dart 3.0 or later
- Chrome for Web, or an Android emulator or connected Android device
- macOS and Xcode to build or run the iOS target

### Install dependencies

```sh
flutter pub get
```

### Check available devices

```sh
flutter devices
```

### Run the app

Run in Chrome:

```sh
flutter run -d chrome
```

Or run on the default connected device or emulator:

```sh
flutter run
```

## API and data

The app uses the unauthenticated CoinLore ticker endpoint:

```text
GET https://api.coinlore.net/api/tickers/
```

It reads the returned JSON `data` list and displays ticker values including `price_usd`, `price_btc`, `percent_change_1h`, `percent_change_24h`, `percent_change_7d`, `market_cap_usd`, `volume24`, `tsupply`, `csupply`, and `msupply`. An internet connection is required. The endpoint's default top-100 response is used; pagination is not implemented.

## Current limitations

- No pagination beyond the endpoint's default top 100 coins.
- Screens and API logic have not yet been split into separate services, models, or files.
- No offline cache, favorites/watchlist persistence, or historical price charts.
- The `test/` directory is currently empty; automated widget and unit tests have not been added.
- Request failures stop the loading indicator, but there is not yet a dedicated error or offline screen.
