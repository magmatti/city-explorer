# City Explorer

A showcase iOS app for browsing countries and cities, built with SwiftUI and the [GeoDB Cities API](https://rapidapi.com/wirefreethought/api/geodb-cities).

[Check the app demo here](https://www.youtube.com/watch?v=20wgGMPswiY)

## Features

- Browse and search countries and their cities
- City details: population, timezone, coordinates and a map
- Favorites saved on the device
- English and Polish localization

## Tech stack

- SwiftUI, Combine, MapKit
- MVVM with a repository for favorites (UserDefaults)
- XCTest unit tests

## Set up the API key

The app needs a RapidAPI key with a GeoDB Cities subscription. The free plan is enough.

1. Subscribe to [GeoDB Cities](https://rapidapi.com/wirefreethought/api/geodb-cities) on RapidAPI and copy your `X-RapidAPI-Key`.
2. From the project root, create your local config:

```bash
cp Config/Local.example.xcconfig Config/Local.xcconfig
```

3. Paste the key into `Config/Local.xcconfig`:

```swift
GEODB_API_KEY = your_key
```

The free plan allows about 1 request per second, so the app spaces its requests out and paging can take a moment.

## Running the app

Requires Xcode 16 or later and iOS 17 or later.

```bash
open CityExplorerApp.xcodeproj
```

Run `CityExplorerApp` on a simulator or a physical device (requires setting your own team in Signing & Capabilities).

## Lint

The project uses [SwiftLint](https://github.com/realm/SwiftLint). Install it and run it from the project root:

```bash
brew install swiftlint
```

```bash
swiftlint
```

Rules are in `.swiftlint.yml`.
