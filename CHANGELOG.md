# Changelog

All notable changes to Khushu will be documented in this file.

Format follows [Keep a Changelog](https://keepachangelog.com/). Versioning follows [Semantic Versioning](https://semver.org/).

## [1.3.1] — 2026-05-26

### Changed
- Consolidated release and deploy into single workflow (no separate deploy-aab)
- Semver-encoded version codes (1.3.1 → 10301)

## [1.3.0] — 2026-05-26

### Added
- Offline city search with 33k bundled cities — works without any internet
- Qibla compass: permission handling with system settings deep link for denied access
- Lifecycle observer on Qibla screen to retry after returning from system settings
- Permission settings platform channel (Android)
- AppInfo helper for version display

### Fixed
- Offline prayer times showing wrong hours when device in different timezone (adhan-dart UTC times now converted to target location timezone)
- Qibla infinite spinner on permission timeout (500ms timeout on checkPermission)

### Changed
- Prayer times provider: cache-first with background API refresh for instant loading
- City search (both Settings and first-launch dialog): try bundled cities first, fall back to geocoding API
- Release CI passes APP_VERSION/APP_BUILD_NUMBER via dart-define

## [1.2.1] — 2026-05-26

### Added
- Full-screen crosshair lines on Qibla compass screen to help align the green arrow
- Git worktrees workflow documented in CLAUDE.md

## [1.2.0] — 2026-04-13

### Added
- Qibla compass with live magnetometer bearing via flutter_qiblah
- Dual-arrow compass: red north needle + sage green Qibla arrow with 3D Ka'bah at center
- Ka'bah icon button on prayer times screen (bottom-left) to launch compass
- Calibration overlay with figure-8 illustration when sensor accuracy is low
- Manual calibrate button always available on compass screen
- Static bearing fallback (degrees + direction) for devices without magnetometer
- Offline prayer time calculation via adhan-dart (API → offline → error fallback)

### Changed
- Android compileSdk bumped to 36, minSdk to 23, AGP to 8.9.1

## [1.1.0] — 2026-04-11

### Added
- Prayer notifications with adhan audio playback (Doha recordings, Public Domain)
- Per-prayer notification settings: Off / Sound / Adhan
- Fajr-specific adhan with "As-salatu khayrun min an-nawm"
- Adhan fires with app closed and screen locked
- Stop button on notification
- Notification permission prompt when enabling Sound or Adhan
- "Open Settings" dialog when notification permission denied
- Location-aware cache validation prevents stale prayer times on city switch

### Changed
- Default notifications set to Off (user opts in)
- Notification text shortened to "Time for [Prayer]" with Stop button

### Fixed
- IANA timezone alias handling (Europe/Kiev → Europe/Kyiv)
- Cache not clearing on location change
- HiveService safe to initialize multiple times

## [1.0.4] — 2026-04-08

### Fixed
- Countdown timer using wrong timezone for remote locations

## [1.0.3] — 2026-04-07

### Fixed
- Grant write permissions for GitHub Release creation
- Skip tests on docs-only PRs

## [1.0.2] — 2026-04-07

### Fixed
- Simplified signing to use single KEYSTORE_PASSWORD

## [1.0.1] — 2026-04-07

### Changed
- Remove duplicate test run from release workflow
- Automated Play Store deployment via Fastlane

## [1.0.0] — 2026-04-06

### Added
- Accurate prayer times for Sunni and Shia (Ja'fari) fiqhs via AlAdhan API
- Dual Asr times — standard (Maliki, Hanbali, Shafi'i) and Hanafi
- Prayer guide — tap any prayer to see rakat breakdown (fard, sunnah/nafilah, witr)
- Fiqh-aware terminology — Sunnah for Sunni, Nafilah for Ja'fari
- Ja'fari rakat data verified against Sistani's Tawdih al-Masa'il (Ruling 751)
- GPS auto-detect location with manual city search fallback
- Regional calculation method auto-detection (ISNA, MWL, Umm Al-Qura, etc.)
- Timezone-aware clock showing selected location's local time
- Sunrise row shows "Marks the end of Fajr time — no prayer"
- No active prayer shown between Sunrise and Dhuhr
- Dome header with SVG mosque silhouette
- Garden of Peace color palette (light + dark mode, follows system)
- App icon — dome + crescent on deep green
- Privacy policy page
- GitHub Actions CI (tests on every PR) and release workflow (signed AAB on version bump)
- App ID: dev.khushu
