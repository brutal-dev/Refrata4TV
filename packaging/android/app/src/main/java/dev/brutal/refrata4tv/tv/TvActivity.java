// Refrata4TV — activity shell for Android TV (Phase 0).
//
// Phase 0.1: extends org.qtproject.qt.android.bindings.QtActivity (Qt for Android) and loads
// the existing QML from src/refrata/ui/ (Main.qml) as the activity content. The Qt classpath
// comes in via the toolchain wiring documented in docs/android-tv.md; until then this file is
// just the anchor point for the package and the name referenced in the manifest.
package dev.brutal.refrata4tv.tv;

// TODO(Fase 0.1):
//   import org.qtproject.qt.android.bindings.QtActivity;
//   public class TvActivity extends QtActivity { ... }
//
// Port notes (10-foot / D-pad):
//  - default entry focus: LEANBACK_LAUNCHER; no touch needed.
//  - configChanges keeps the activity alive across TV launcher configuration changes.
public class TvActivity {
    // Placeholder: replaced by the QtActivity extension in Phase 0.1.
}