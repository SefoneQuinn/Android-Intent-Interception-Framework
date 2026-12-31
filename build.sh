#!/usr/bin/env bash
# AndroidIntentInterception build script (Ubuntu / WSL — no Android Studio needed)
#
# Usage:
#   ./build.sh                          Build the repo in the current directory (debug)
#   ./build.sh --release                Build release instead of debug
#   ./build.sh --clone <git-url> [dir]  Clone (or ff-update) a fresh copy, then build it
#   ./build.sh --patches <dir>          Apply every *.patch in <dir> (sorted) before building.
#                                       Patches already applied are detected and skipped.
#   Combine freely, e.g.:
#   ./build.sh --clone https://github.com/<you>/AndroidIntentInterception.git --patches ~/patches
#
# Requirements: JDK 17+, Android SDK (platforms;android-35 + build-tools;35.0.0).
# The NDK is NOT required for this module (no native code in the MVP).
# Set ANDROID_HOME if your SDK is not in a standard location.
set -euo pipefail

MODE="debug"
CLONE_URL=""
CLONE_DIR=""
PATCH_DIR=""

while [ $# -gt 0 ]; do
  case "$1" in
    --release) MODE="release"; shift ;;
    --clone)
      CLONE_URL="${2:?--clone needs a git URL}"
      if [ $# -ge 3 ] && [ "${3#-}" = "$3" ]; then
        CLONE_DIR="$3"; shift 3
      else
        CLONE_DIR="./AndroidIntentInterception-build"; shift 2
      fi
      ;;
    --patches) PATCH_DIR="${2:?--patches needs a directory}"; shift 2 ;;
    -h|--help) grep '^#' "$0" | sed 's/^# //'; exit 0 ;;
    *) echo "Unknown argument: $1 (try --help)"; exit 1 ;;
  esac
done

# Resolve patches dir to absolute path BEFORE any cd
if [ -n "$PATCH_DIR" ]; then
  PATCH_DIR="$(cd "$PATCH_DIR" && pwd)"
fi

# ---------- Clone mode ----------
if [ -n "$CLONE_URL" ]; then
  if [ -d "$CLONE_DIR/.git" ]; then
    echo "==> Updating existing clone in $CLONE_DIR"
    git -C "$CLONE_DIR" pull --ff-only
  else
    echo "==> Cloning $CLONE_URL -> $CLONE_DIR"
    git clone "$CLONE_URL" "$CLONE_DIR"
  fi
  cd "$CLONE_DIR"
fi

# ---------- Apply patches (selective) ----------
if [ -n "$PATCH_DIR" ]; then
  echo "==> Applying patches from $PATCH_DIR"
  shopt -s nullglob
  patches=("$PATCH_DIR"/*.patch)
  if [ ${#patches[@]} -eq 0 ]; then
    echo "    (no .patch files found — continuing without)"
  fi
  for p in "${patches[@]}"; do
    if git apply --check "$p" 2>/dev/null; then
      git apply "$p"
      echo "    applied: $(basename "$p")"
    elif git apply --reverse --check "$p" 2>/dev/null; then
      echo "    already applied, skipping: $(basename "$p")"
    else
      echo "ERROR: patch does not apply cleanly: $p" >&2
      echo "Resolve manually: git -C . status / git apply --reject $p" >&2
      exit 1
    fi
  done
fi

# ---------- Java check ----------
echo "==> Java:"
java -version 2>&1 | head -2 || { echo "ERROR: java not found. Install JDK 17+: sudo apt install openjdk-17-jdk"; exit 1; }
JAVA_MAJOR="$(java -version 2>&1 | head -1 | sed -E 's/.*version "([0-9]+).*/\1/')"
if [ "$JAVA_MAJOR" -lt 17 ]; then
  echo "ERROR: JDK $JAVA_MAJOR is too old, need 17 or newer." >&2
  exit 1
fi

# ---------- Android SDK ----------
SDK=""
for cand in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Android/Sdk" "$HOME/android-sdk" "/usr/lib/android-sdk" "/opt/android-sdk"; do
  if [ -n "$cand" ] && [ -d "$cand" ]; then SDK="$cand"; break; fi
done
if [ -z "$SDK" ]; then
  echo "ERROR: Android SDK not found. Set ANDROID_HOME, e.g.:" >&2
  echo "  export ANDROID_HOME=\$HOME/Android/Sdk" >&2
  exit 1
fi
echo "==> Android SDK: $SDK"
printf 'sdk.dir=%s\n' "$SDK" > local.properties

# Install the pinned SDK packages if sdkmanager is available and they're missing
SDKMANAGER=""
[ -x "$SDK/cmdline-tools/latest/bin/sdkmanager" ] && SDKMANAGER="$SDK/cmdline-tools/latest/bin/sdkmanager"
[ -z "$SDKMANAGER" ] && command -v sdkmanager >/dev/null 2>&1 && SDKMANAGER="$(command -v sdkmanager)"
if [ -n "$SDKMANAGER" ]; then
  NEED=""
  [ -d "$SDK/platforms/android-35" ] || NEED="$NEED platforms;android-35"
  [ -d "$SDK/build-tools/35.0.0" ] || NEED="$NEED build-tools;35.0.0"
  if [ -n "$NEED" ]; then
    echo "==> Installing missing SDK packages:$NEED"
    yes | "$SDKMANAGER" --licenses >/dev/null 2>&1 || true
    # shellcheck disable=SC2086
    "$SDKMANAGER" $NEED || echo "WARNING: sdkmanager install failed — install manually and re-run."
  fi
fi

# ---------- Build ----------
echo "==> Building ($MODE) with Gradle wrapper..."
chmod +x gradlew
if [ "$MODE" = "release" ]; then
  ./gradlew assembleRelease --stacktrace
  APK="app/build/outputs/apk/release/app-release.apk"
  OUT="out/AndroidIntentInterception-release.apk"
else
  ./gradlew assembleDebug --stacktrace
  APK="app/build/outputs/apk/debug/app-debug.apk"
  OUT="out/AndroidIntentInterception-debug.apk"
fi

mkdir -p out
cp "$APK" "$OUT"
echo ""
echo "BUILD OK -> $OUT"
echo "Install on device:  adb install -r $OUT"
echo "Then enable the module in Vector manager and add System Framework + target apps to scope."
