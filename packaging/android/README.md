# packaging/android — Android TV skeleton (Phase 0)

Android TV packaging skeleton of the **Refrata4TV** fork (option A: PySide6-android).
Full plan in [`docs/android-tv.md`](../../docs/android-tv.md).

## Structure

```
packaging/android/
├── settings.gradle            # includes :app, repos google/mavenCentral
├── build.gradle               # project wrapper (AGP 8.5.2)
├── README.md
└── app/
    ├── build.gradle           # app module (minSdk 23 / target 34, Java 17)
    └── src/main/
        ├── AndroidManifest.xml  # leanback required, touch optional, LEANBACK_LAUNCHER
        └── java/dev/brutal/refrata4tv/tv/TvActivity.java  # Qt Activity shell
```

## Status and pending items

- **Phase 0 (this skeleton):** gradle project + TV manifest + activity shell. The manifest
  references `@mipmap/tv_banner` (TV launcher banner) and `@mipmap/ic_launcher` /
  `@style/Theme.Refrata4TV` / `@string/app_name`, to be created with the fork's brand assets
  (Refrata4TV icon, prototype tokens) in Phase 1.
- **Phase 0.1 (toolchain):** Qt for Android runtime wiring (or python-for-android recipe) —
  `TvActivity` starts extending `org.qtproject.qt.android.bindings.QtActivity` and loads
  `src/refrata/ui/Main.qml`. Without this wiring the module does not compile by design.
- **Phase 3 (release):** signing with the fork's own key; never reuse the upstream updater's
  Ed25519 key.

## Build (target Phase 0.1+)

```bash
cd packaging/android
./gradlew :app:assembleDebug   # requires SDK + Qt/p4a toolchain configured
```