# System Monitor

A menu bar app for macOS that shows CPU, memory, storage, battery, network, Bluetooth and system details. Written in SwiftUI, no dependencies.

<img src="screenshots/battery.png" width="380" alt="Battery view">

## Features

- CPU, RAM, disk, battery, Wi-Fi speed and Bluetooth devices in one popover
- Running apps with force quit, recent files and apps
- Open AI coding sessions (Claude Code, Codex, Gemini, Antigravity, Grok and others) grouped by the app they run in, with project folder, uptime, CPU and RAM. Close them from the list, or add your own tools in Preferences
- System details with a copy button (serial number, UUIDs and MAC addresses are left out)
- Quick actions: theme, sleep, keep awake, restart, shut down, log out
- Optional CPU and RAM percentages in the menu bar
- Notifications when CPU or RAM go over a threshold
- Light and dark theme, compact mode
- English, Italian, Spanish, French, German, Portuguese

When the popover is closed only CPU and RAM are sampled.

## Install

Requires macOS 13 or later, Apple Silicon or Intel.

Download the DMG from [Releases](https://github.com/PasqualePillitteri/SystemMonitor/releases) and drag the app to Applications.

The app is not notarized, so macOS blocks it the first time. Open it once, then go to System Settings > Privacy & Security and click Open Anyway.

## Notes

- On Apple Silicon, CPU and GPU temperatures are estimates based on battery temperature and load. They are marked with `~` and do not trigger alerts.
- AI sessions are found by looking at running processes. Working or idle is a guess based on CPU usage; conversations are never read.
- Freeing memory and keeping the Mac awake ask for an administrator password.
- The app is not sandboxed, because these features need system tools such as `pmset` and `purge`.

## Build

```
git clone https://github.com/PasqualePillitteri/SystemMonitor.git
cd SystemMonitor
open SystemMonitor.xcodeproj
```

`scripts/make-dmg.sh` builds a universal app and puts the DMG in `dist/`.

## License

MIT. The Geist font is under the SIL Open Font License, see `SystemMonitor/Resources/Fonts/OFL.txt`.
