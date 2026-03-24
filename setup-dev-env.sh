#!/usr/bin/env bash
# =============================================================================
# FamilyChoreApp — Android/Ubuntu (WSL2) Dev Environment Setup
# =============================================================================
# Usage: bash setup-dev-env.sh [--project-path <path>]
#
# What this script does:
#   1. Installs JDK 17
#   2. Downloads & installs Android SDK command-line tools
#   3. Accepts Android licences and installs required SDK packages
#   4. Clones the Flutter SDK (stable)
#   5. Runs flutter precache
#   6. Appends environment variables to ~/.bashrc (skipped if already present)
#   7. Prints a health-check reminder
# =============================================================================

set -euo pipefail

# ── Colours ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # no colour

info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

# ── Defaults ─────────────────────────────────────────────────────────────────
ANDROID_HOME_DIR="$HOME/android-sdk"
FLUTTER_DIR="$HOME/flutter"
CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
CMDLINE_TOOLS_ZIP="$HOME/Downloads/commandlinetools-linux-latest.zip"
SHELL_RC="$HOME/.bashrc"
# Default project path — override with --project-path
PROJECT_PATH="/mnt/c/Users/${USER}/Documents/Projects/family-cal"

# ── Argument parsing ──────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
    case "$1" in
        --project-path)
            PROJECT_PATH="$2"; shift 2 ;;
        --help|-h)
            grep '^#' "$0" | sed 's/^# \?//'
            exit 0 ;;
        *)
            error "Unknown option: $1. Use --project-path <path> or --help." ;;
    esac
done

echo ""
echo "======================================================"
echo "  FamilyChoreApp — Dev Environment Setup"
echo "======================================================"
echo ""
info "Android SDK will be installed to : $ANDROID_HOME_DIR"
info "Flutter SDK will be installed to  : $FLUTTER_DIR"
info "Flutter project path              : $PROJECT_PATH"
info "Shell RC file                     : $SHELL_RC"
echo ""

# ── Helper: check if a string is already in the RC file ──────────────────────
rc_has() { grep -qF "$1" "$SHELL_RC" 2>/dev/null; }

# ─────────────────────────────────────────────────────────────────────────────
# STEP 1 — JDK 17
# ─────────────────────────────────────────────────────────────────────────────
info "Step 1/5 — Installing JDK 17..."

if java -version 2>&1 | grep -q 'version "17'; then
    success "JDK 17 already installed — skipping."
else
    sudo apt-get update -qq
    sudo apt-get install -y openjdk-17-jdk
    success "JDK 17 installed."
fi

java -version

# ─────────────────────────────────────────────────────────────────────────────
# STEP 2 — Android SDK command-line tools
# ─────────────────────────────────────────────────────────────────────────────
info "Step 2/5 — Installing Android SDK command-line tools..."

SDKMANAGER="$ANDROID_HOME_DIR/cmdline-tools/latest/bin/sdkmanager"

if [[ -x "$SDKMANAGER" ]]; then
    success "sdkmanager already present — skipping download."
else
    mkdir -p "$HOME/Downloads"
    mkdir -p "$ANDROID_HOME_DIR/cmdline-tools"

    if [[ ! -f "$CMDLINE_TOOLS_ZIP" ]]; then
        info "Downloading Android command-line tools..."
        curl -fL -o "$CMDLINE_TOOLS_ZIP" "$CMDLINE_TOOLS_URL"
        success "Download complete."
    else
        info "Zip already present — skipping download."
    fi

    info "Extracting command-line tools..."
    TMP_EXTRACT="$(mktemp -d)"
    unzip -q "$CMDLINE_TOOLS_ZIP" -d "$TMP_EXTRACT"

    # The zip extracts a folder called 'cmdline-tools'; rename to 'latest'
    if [[ -d "$TMP_EXTRACT/cmdline-tools" ]]; then
        mv "$TMP_EXTRACT/cmdline-tools" "$ANDROID_HOME_DIR/cmdline-tools/latest"
    else
        # Fallback: use whatever directory was extracted
        EXTRACTED_DIR="$(ls -d "$TMP_EXTRACT"/*/  | head -1)"
        mv "$EXTRACTED_DIR" "$ANDROID_HOME_DIR/cmdline-tools/latest"
    fi

    rm -rf "$TMP_EXTRACT"
    success "Android command-line tools installed to $ANDROID_HOME_DIR/cmdline-tools/latest"
fi

# ─────────────────────────────────────────────────────────────────────────────
# STEP 3 — SDK packages & licences
# ─────────────────────────────────────────────────────────────────────────────
info "Step 3/5 — Accepting Android licences and installing SDK packages..."

# Accept licences non-interactively
yes | "$SDKMANAGER" --licenses > /dev/null 2>&1 || true

"$SDKMANAGER" \
    "platform-tools" \
    "build-tools;35.0.0" \
    "platforms;android-35"

success "SDK packages installed."

# ─────────────────────────────────────────────────────────────────────────────
# STEP 4 — Flutter SDK
# ─────────────────────────────────────────────────────────────────────────────
info "Step 4/5 — Installing Flutter SDK..."

if [[ -d "$FLUTTER_DIR/.git" ]]; then
    success "Flutter already cloned — pulling latest on stable branch..."
    git -C "$FLUTTER_DIR" fetch --tags
    git -C "$FLUTTER_DIR" checkout stable
    git -C "$FLUTTER_DIR" pull
else
    git clone https://github.com/flutter/flutter.git -b stable "$FLUTTER_DIR"
    success "Flutter cloned."
fi

"$FLUTTER_DIR/bin/flutter" precache
success "flutter precache complete."

# ─────────────────────────────────────────────────────────────────────────────
# STEP 5 — Shell environment variables
# ─────────────────────────────────────────────────────────────────────────────
info "Step 5/5 — Configuring shell environment in $SHELL_RC..."

BLOCK_START="# >>> FamilyChoreApp dev environment >>>"
BLOCK_END="# <<< FamilyChoreApp dev environment <<<"

if rc_has "$BLOCK_START"; then
    warn "Environment block already present in $SHELL_RC — skipping."
else
    cat >> "$SHELL_RC" <<EOF

$BLOCK_START
# Android SDK
export ANDROID_HOME=$ANDROID_HOME_DIR
export PATH=\$PATH:\$ANDROID_HOME/cmdline-tools/latest/bin
export PATH=\$PATH:\$ANDROID_HOME/platform-tools

# Flutter
export PATH=\$PATH:$FLUTTER_DIR/bin

# Flutter project path
export FLUTTER_PROJECT="$PROJECT_PATH"

# Quick build alias
alias apk-drop='flutter build apk && echo "APK ready: \$(date)"'
$BLOCK_END
EOF
    success "Environment variables written to $SHELL_RC."
fi

# ─────────────────────────────────────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "======================================================"
echo -e "  ${GREEN}Setup complete!${NC}"
echo "======================================================"
echo ""
echo "  Next steps:"
echo ""
echo "  1. Reload your shell:"
echo "       source ~/.bashrc"
echo ""
echo "  2. Run a health check:"
echo "       flutter doctor -v"
echo ""
echo "  3. Build the app (from inside the project):"
echo "       cd \"\$FLUTTER_PROJECT\""
echo "       flutter build apk --debug"
echo ""
echo "  4. Deploy from Windows PowerShell:"
echo "       adb install <project>\\build\\app\\outputs\\flutter-apk\\app-debug.apk"
echo ""
echo "  Common issues → see README.md Health Check section."
echo ""
