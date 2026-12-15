"""Android deploy entry point — pyside6-android-deploy requires the entry file to be named
main.py. This directory IS the deploy project_dir: the app code ships as the `refrata` wheel
installed into the deploy venv (src/refrata is NOT scanned as project source, so desktop-only
modules do not block packaging; the §5.4 cleanup slice will retire them for real). QML and
resources travel inside the wheel via pyproject package-data (ui/tv/** included).
"""
import sys

from refrata.android_entry import main

if __name__ == "__main__":
    sys.exit(main())
