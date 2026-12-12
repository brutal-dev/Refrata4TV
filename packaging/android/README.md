# packaging/android — esqueleto Android TV (Fase 0)

Esqueleto do empacotamento Android TV do fork **Refrata4TV** (opção A: PySide6-android).
Plano completo em [`docs/android-tv.md`](../../docs/android-tv.md).

## Estrutura

```
packaging/android/
├── settings.gradle            # inclui :app, repos google/mavenCentral
├── build.gradle               # wrapper do projeto (AGP 8.5.2)
├── README.md
└── app/
    ├── build.gradle           # módulo app (minSdk 23 / target 34, Java 17)
    └── src/main/
        ├── AndroidManifest.xml  # leanback required, touch optional, LEANBACK_LAUNCHER
        └── java/dev/brutal/refrata4tv/tv/TvActivity.java  # shell da Qt Activity
```

## Estado e pendências

- **Fase 0 (este esqueleto):** projeto gradle + manifest TV + shell de activity. O manifest
  referencia `@mipmap/tv_banner` (banner do launcher TV) e `@mipmap/ic_launcher` /
  `@style/Theme.Refrata4TV` / `@string/app_name`, a serem criados com os assets de marca do
  fork (ícone Refrata4TV, tokens do protótipo) na Fase 1.
- **Fase 0.1 (toolchain):** wiring do runtime Qt for Android (ou receita python-for-android) —
  `TvActivity` passa a estender `org.qtproject.qt.android.bindings.QtActivity` e carrega
  `src/refrata/ui/Main.qml`. Sem esse wiring o módulo não compila por-design.
- **Fase 3 (release):** assinatura com chave própria do fork; nunca reutilizar a chave
  Ed25519 do updater upstream.

## Build (alvo Fase 0.1+)

```bash
cd packaging/android
./gradlew :app:assembleDebug   # requer SDK + toolchain Qt/p4a configurados
```