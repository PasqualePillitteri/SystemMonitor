# System Monitor

A menu bar app for macOS that shows CPU, memory, storage, battery, network, Bluetooth and system details. Written in SwiftUI, no dependencies.

<p>
  <img src="screenshots/overview.png" width="270" alt="Overview">
  <img src="screenshots/cpu.png" width="270" alt="CPU view with top processes">
  <img src="screenshots/ai-sessions.png" width="270" alt="AI sessions grouped by app">
</p>

## Features

- CPU, RAM, disk, battery, Wi-Fi speed and Bluetooth devices in one popover
- Heaviest processes by CPU and RAM, with quit
- Running apps with force quit, recent files and apps
- Open AI coding sessions (Claude Code, Codex, Gemini, Antigravity, Grok and others) grouped by the app they run in, with project folder, uptime, CPU and RAM. Close them from the list, or add your own tools in Preferences
- System details with a copy button (serial number, UUIDs and MAC addresses are left out)
- Quick actions: theme, sleep, keep awake (for one hour, two hours or no limit), restart, shut down, log out
- CPU, RAM, network speed or CPU temperature next to the menu bar icon, if you want them
- Notifications when CPU or RAM go over a threshold, the disk is almost full, the battery is low, or an AI session stops working
- Tells you when a new version is out
- Light and dark theme, compact mode
- English, Italian, Spanish, French, German, Portuguese

When the popover is closed only CPU and RAM are sampled, plus whatever your notifications and menu bar choice need.

## Install

Requires macOS 13 or later, Apple Silicon or Intel.

Download the DMG from [Releases](https://github.com/PasqualePillitteri/SystemMonitor/releases) and drag the app to Applications.

The app is signed and notarized by Apple.

## Notes

- On Apple Silicon, CPU and GPU temperatures are estimates based on battery temperature and load. They are marked with `~` and do not trigger alerts.
- AI sessions are found by looking at running processes. Working or idle is a guess based on CPU usage; conversations are never read.
- Freeing memory and keeping the Mac awake ask for an administrator password. On battery, keep awake turns itself off at 15%.
- The app is not sandboxed, because these features need system tools such as `pmset` and `purge`.
- Once a day the app asks GitHub for the latest release number. You can turn this off in Preferences.

## Build

```
git clone https://github.com/PasqualePillitteri/SystemMonitor.git
cd SystemMonitor
open SystemMonitor.xcodeproj
```

`scripts/make-dmg.sh` builds a universal app and puts the DMG in `dist/`. Set `TEAM_ID` to sign and notarize it with the account signed in to Xcode.

## License

MIT. The Geist font is under the SIL Open Font License, see `SystemMonitor/Resources/Fonts/OFL.txt`.
