# Flutter Android Toolchain Setup
## WSL2 + Windows Shared Folder Workflow

---

## Overview

Build and compile on the WSL2 Linux side; deploy via ADB on the Windows side. The project lives on the Windows filesystem for backup and general accessibility. The Android SDK and Flutter SDK stay on WSL2's ext4 filesystem for performance.

---

## What Lives Where

| Thing | Location | Reason |
|---|---|---|
| Project source | `/mnt/c/.../Documents/Projects/` | Backup rotation, Windows access |
| Android SDK | `~/android-sdk` (ext4) | Build speed, no Windows need |
| Flutter SDK | `~/flutter` (ext4) | Build speed, no Windows need |
| Gradle cache | `~/.gradle` (ext4) | Speed critical — keep off NTFS |
| APK output | Inside project (Windows side) | Direct `adb install` from Windows |

**Note on build speed:** Gradle's daemon and build cache live in `~/.gradle` on ext4, so incremental builds stay fast even though the project source is on NTFS. Cold builds will be slower than a pure ext4 setup, but day-to-day iteration is fine.

---

## Toolchain Stack

```
WSL2 Ubuntu
├── JDK 17 (via apt or SDKMAN)
├── Android SDK cmdline-tools (manual install — no Android Studio needed)
│   ├── build-tools
│   ├── platform-tools (adb)
│   └── platforms;android-35
├── Flutter SDK (via git clone or snap)
└── VS Code (Windows-side, WSL Remote extension)
    └── Flutter + Dart extensions
```

---

## Automated Setup

Run the setup script from the project root — it handles all steps below automatically:

```bash
bash setup-dev-env.sh
# Optional: override the project path
bash setup-dev-env.sh --project-path "/mnt/c/Users/<you>/Documents/Projects/FamilyChoreApp"
```

---

## Manual Setup

### 1. Install JDK 17

```bash
sudo apt update
sudo apt install openjdk-17-jdk
java -version
```

### 2. Install Android SDK Command-Line Tools

Download from: https://developer.android.com/studio#command-line-tools-only

```bash
mkdir -p ~/android-sdk/cmdline-tools
cd ~/android-sdk/cmdline-tools
unzip ~/Downloads/commandlinetools-linux-*.zip
mv cmdlinetools latest    # must be named 'latest'

# Accept licences and install required packages
~/android-sdk/cmdline-tools/latest/bin/sdkmanager --licenses
~/android-sdk/cmdline-tools/latest/bin/sdkmanager \
  "platform-tools" \
  "build-tools;35.0.0" \
  "platforms;android-35"
```

### 3. Install Flutter SDK

```bash
cd ~
git clone https://github.com/flutter/flutter.git -b stable
flutter precache
flutter doctor   # will report any missing pieces
```

### 4. Shell Environment (`~/.bashrc` or `~/.zshrc`)

```bash
# Android SDK
export ANDROID_HOME=$HOME/android-sdk
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
export PATH=$PATH:$ANDROID_HOME/platform-tools

# Flutter
export PATH=$PATH:$HOME/flutter/bin

# Project shortcut (adjust path to match your setup)
export FLUTTER_PROJECT="/mnt/c/Users/Stu/Documents/Projects/family-cal"

# Quick build + drop alias
alias apk-drop='flutter build apk && echo "APK ready: $(date)"'
```

Reload with `source ~/.bashrc`.

---

## Workflow

### Build (WSL2 side)

```bash
cd "$FLUTTER_PROJECT"
flutter build apk --debug
# APK lands at: build/app/outputs/flutter-apk/app-debug.apk
# (this path is inside the project, visible from Windows)
```

### Deploy (Windows side — PowerShell or cmd)

```powershell
adb install C:\Users\Stu\Documents\Projects\family-cal\build\app\outputs\flutter-apk\app-debug.apk
```

Enable **Developer Options** and **USB Debugging** on the target device. The phone should appear in `adb devices` on the Windows side.

### Optional: combined build + drop script

Create `build-deploy.sh` in the project root:

```bash
#!/bin/bash
flutter build apk --debug && echo "Build done. Run adb install from Windows."
```

---

## Health Check

```bash
flutter doctor -v
```

| Issue | Fix |
|---|---|
| `cmdline-tools component is missing` | Ensure SDK path has `cmdline-tools/latest/` structure |
| `Android license status unknown` | Run `sdkmanager --licenses` |
| `Unable to locate Android SDK` | Check `ANDROID_HOME` is exported correctly |
| `No connected devices` | ADB is on Windows side; check from PowerShell, not WSL |
