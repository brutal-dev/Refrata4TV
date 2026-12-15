"""Android entry bootstrap (S0.1). The deploy tool's entry file must be named `main.py`;
this module holds the logic so the wrapper stays two lines and the same logic can be unit-
tested on desktop later.

p4a runs the app from its private files dir; `settings.DATA_DIR` resolves `REFRATA_DATA` at
import time (settings.resolve_data_dir), so the override must happen before any `refrata`
import — hence the env set at the top of main(), not at module import of the callers."""
import os


def main() -> int:
    data = os.environ.get("REFRATA_DATA") or os.path.join(os.getcwd(), "data")
    os.makedirs(data, exist_ok=True)
    os.environ["REFRATA_DATA"] = data

    from refrata.tvshell import build   # imports PySide6/Qt — Android wheels ship them

    built = build()
    if built is None:
        return 1
    app = built[0]
    # no control file and no client-size fix on Android: plain event loop (tvshell.run adds
    # those only when REFRATA_TV_CONTROL_FILE is set / on win32).
    return app.exec()
