// Refrata4TV — shell de activity para Android TV (Fase 0).
//
// Fase 0.1: estende org.qtproject.qt.android.bindings.QtActivity (Qt for Android) e carrega
// o QML existente de src/refrata/ui/ (Main.qml) como conteúdo da activity. O classpath da Qt
// entra via wiring de toolchain documentado em docs/android-tv.md; até lá este arquivo é
// apenas o ponto de ancoragem do pacote e do nome referenciado no manifest.
package dev.brutal.refrata4tv.tv;

// TODO(Fase 0.1):
//   import org.qtproject.qt.android.bindings.QtActivity;
//   public class TvActivity extends QtActivity { ... }
//
// Notas de port (10-foot / D-pad):
//  - foco padrão de entrada: LEANBACK_LAUNCHER; nenhum toque necessário.
//  - configChanges mantém a activity viva em mudanças de configuração do launcher TV.
public class TvActivity {
    // Placeholder: substituído pela extensão da QtActivity na Fase 0.1.
}