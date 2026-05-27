# Khushu خشوع

**One Ummah Serving Allah**

An Islamic prayer app with a clean, simple interface to help you wherever you are in your salat journey.

<p align="center">
  <img src="docs/store-listing/screenshot-light.png" width="280" alt="Light mode" />
  &nbsp;&nbsp;
  <img src="docs/store-listing/screenshot-dark.png" width="280" alt="Dark mode" />
</p>

## Features

- **Accurate prayer times** — online via AlAdhan API or fully offline via adhan-dart
- **Dual Asr calculation** — standard (Maliki, Hanbali, Shafi'i) and Hanafi
- **Regional methods** — auto-selects ISNA, MWL, Umm Al-Qura, etc. based on location
- **Prayer guide** — tap any prayer to see rakat breakdown for your fiqh (Sunni / Ja'fari)
- **GPS auto-detect** — with bundled 33k-city offline search, no internet required
- **Qibla compass** — dual-arrow with live magnetometer bearing and Ka'bah icon (requires internet)
- **Hijri calendar** — switch between Gregorian and Islamic dates
- **Adhan notifications** — per-prayer settings (Off / Sound / Adhan) with Doha recordings
- **Light & dark mode** — follows your system theme
- **Works fully offline** — prayer times and city search, no internet required

## Tech

- **Flutter** (Dart) — cross-platform Android & iOS
- **Riverpod** — state management
- **Hive** — local caching
- **adhan-dart** — offline prayer time calculations
- **flutter_qiblah** — Qibla compass
- **FVM** — Flutter version management
- **Fastlane** — Play Store deployment

## Development

```bash
# Install FVM if you don't have it
dart pub global activate fvm

# Install Flutter version pinned to this project
fvm install

# Get dependencies
fvm flutter pub get

# Run on connected device
fvm flutter run

# Run tests
fvm flutter test
```

## Release

See [docs/releasing.md](docs/releasing.md) for the release process.

## Roadmap

1. Multi-language support
2. iOS release

## License

Open source. Free. Ad-free. For the Ummah.
