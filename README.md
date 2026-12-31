# AndroidIntentInterception

A root-based privacy module for Android built on **Vector** (the modern
LSPosed fork) using the **libxposed API 102**.

**Scope (locked): all Intents + Broadcasts** — Activity, Service and
Broadcast intents: intercept, inspect, modify, or drop them.

**Explicitly out of scope:** generic system-API spoofing (telephony,
location, settings, sensors, camera/mic, content data, …) the way
XPrivacyLua-Ex does it. AndroidIntentInterception only ever acts on Intent/Broadcast
objects. (Technically it hooks framework *dispatch points* such as
`Context.startActivity()` / `sendBroadcast()` and the `system_server`
dispatch — but functionally it only inspects/modifies/drops intents.)

> Status: **v0.1 skeleton.** Project structure + a log-only module entry
> point. No hooks are installed yet — interception logic comes next,
> starting log-only (MVP), then rules.

## Workflow (GitHub is the source of truth)

1. Create a GitHub repo (start **private** — decide public later).
2. Upload/unzip these starting files **at the repo root** (no extra folder).
3. Subsequent changes arrive as `*.patch` files (or new commits on GitHub)
   and are applied selectively by `build.sh --patches <dir>`.
4. Building happens on your machine (WSL Ubuntu). No Android Studio needed.

## Build (WSL / Ubuntu, command line only)

Prerequisites:

- JDK 17 or newer (`sudo apt install openjdk-17-jdk`)
- Android SDK with `platforms;android-35` and `build-tools;35.0.0`
  (`build.sh` installs these via `sdkmanager` if missing)
- `ANDROID_HOME` set if your SDK is non-standard, e.g.
  `export ANDROID_HOME=$HOME/Android/Sdk`
- **NDK is not required** for this module — it is pure Java/Kotlin-style
  bytecode against the libxposed API. (The NDK would only be needed to
  build Vector itself or to add native hooks; we install Vector's release
  on the device instead of building the framework.)

```bash
# One-time after cloning (GitHub uploads can lose the executable bit)
chmod +x build.sh gradlew

# Build the repo you are standing in (debug APK -> out/AndroidIntentInterception-debug.apk)
./build.sh

# Fresh clone from GitHub, apply patches, then build
./build.sh --clone https://github.com/<you>/AndroidIntentInterception.git --patches ~/patches

# Release variant
./build.sh --release
```

Install and try the skeleton:

```bash
adb install -r out/AndroidIntentInterception-debug.apk
```

Then in the Vector manager: enable **AndroidIntentInterception**, add **System
Framework** (system_server) and any apps you want sender-side hooks in to
its scope, reboot / force-stop targets, and watch:

```bash
adb logcat -s IntentIntercept
```

## Pinned versions

| Component        | Version                          |
|------------------|----------------------------------|
| libxposed API    | 102.0.0 (`compileOnly`)          |
| Framework target | Vector (API 102)                 |
| Android Gradle   | 8.7.3                            |
| Gradle wrapper   | 8.9                              |
| Java             | 17                               |
| compile/target   | SDK 35                           |
| minSdk           | 26 (libxposed minimum)           |

If your SDK only has a different platform installed, either install
android-35 (`sdkmanager "platforms;android-35" "build-tools;35.0.0"`) or
edit `compileSdk` / `targetSdk` / `buildToolsVersion` in `app/build.gradle.kts`
to match.

## Project structure

```
.
├── build.sh                     # WSL clone/patch/build script
├── settings.gradle.kts
├── build.gradle.kts
├── gradle/libs.versions.toml    # pinned AGP + libxposed versions
├── gradle/wrapper/              # Gradle wrapper (8.9)
└── app/
    ├── build.gradle.kts
    ├── proguard-rules.pro       # libxposed entry-keeping rules
    └── src/main/
        ├── AndroidManifest.xml
        ├── java/io/selena/intent/
        │   └── core/            # logic: hooking engine, rules, model
        │       ├── ModuleEntry.java # XposedModule entry (log-only skeleton)
        │       └── ui/          # presentation only — no hook logic here
        │           └── MainActivity.java # placeholder info screen
        └── resources/META-INF/xposed/
            ├── java_init.list   # entry class registration
            ├── module.prop      # min/target API 101/102, scope + reload prefs
            └── scope.list       # default scope: system (system_server)
```

Notes on scope: in the modern libxposed API, `system` is the special
virtual package that loads the module into `system_server`
(`onSystemServerStarting`). `staticScope=false` lets users additionally
select sender apps in the Vector manager. `local.properties`, build
outputs, APKs and signing keys are git-ignored — never commit them.
