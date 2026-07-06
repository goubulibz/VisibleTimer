# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/).

## [0.2.0] - 2026-07-06

### Added
- macOS app icon (red pie disc on black), generated reproducibly via `Scripts/make-icon.py`.
- Universal (Apple Silicon + Intel) build via `VisibleTimer/build.sh`.
- Drag-to-install DMG packaging via `Scripts/make-dmg.sh`.
- GitHub Actions: build check on every push and DMG release on version tags.
- Floating panel: proportional (aspect-locked) resizing.
- Floating panel: switchable black / white background.
- Selectable completion sound from macOS's built-in system sounds.
- Custom alert sound: pick any audio file (aiff / wav / mp3 / m4a …) as the alarm.
- Clock mode over 60 minutes: each extra whole hour shows as a red outer ring, while the disc counts down the current hour (e.g. 70 min = 1 ring + a 10-minute disc).
- Countdown digits mode: always-on, or tap-to-peek (auto-hide while running).
- In-app language toggle (中文 / English) for the popover UI, following the system language on first launch.
- Localized hover tooltips on the popover's footer icons.
- Refreshed, more minimal menu-bar popover layout.

### Changed
- Countdown now shows `H:MM:SS` once an hour or more remains (e.g. `2:09:39`), and `MM:SS` below an hour — in both the disc and the menu bar.
- Smaller, auto-scaling center digits that stay inside the disc.
- Larger footer icon hit areas so hover tooltips appear reliably.

## [0.1.0]
- Initial menu-bar timer: red depleting disc, presets, custom minutes,
  proportional / 60-minute modes, floating panel.
