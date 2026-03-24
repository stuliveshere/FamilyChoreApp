# Family Hub

A simple Flutter Android app for keeping a household organised.

---

## Features

- **Chores** — shared-pool task management; any family member can browse, claim, and complete chores.
- **Calendar** — read-only view of the family Google Calendar so everyone stays across upcoming events.

Family devices are sideloaded via ADB — the app is not intended for public distribution.

---

## Docs

| Document | Description |
|---|---|
| [docs/app-architecture.md](docs/app-architecture.md) | Flutter packages, project structure, open design decisions |
| [docs/toolchain-setup.md](docs/toolchain-setup.md) | WSL2 build environment setup, automated script, build/deploy workflow |

---

## Quick Start

```bash
# 1. Set up the build environment (WSL2)
bash setup-dev-env.sh

# 2. Reload your shell
source ~/.bashrc

# 3. Build
cd "$FLUTTER_PROJECT"
flutter build apk --debug
```

Deploy the APK from Windows PowerShell:

```powershell
adb install <project>\build\app\outputs\flutter-apk\app-debug.apk
```

See [docs/toolchain-setup.md](docs/toolchain-setup.md) for full details.

---

## Tech Stack

| Layer | Choice |
|---|---|
| Framework | Flutter (Dart) |
| Database | Firebase Firestore |
| Auth | Firebase Auth |
| Calendar | Google Calendar API |
| State | Riverpod |
| Navigation | go_router |

---

## Health Check

```bash
flutter doctor -v
```