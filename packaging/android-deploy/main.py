"""Android deploy entry point — pyside6-android-deploy requires the entry file to be named
main.py. This directory IS the deploy project_dir and buildozer's source.dir: the app code
ships via build/stage_android_src.py, which stages src/refrata (package data included) into
this directory before each build, so buildozer copies it into the APK private dir. The venv
install of the refrata wheel is NOT the shipping mechanism (p4a builds target site-packages
from recipes + pip only); desktop-only modules ship inert until the §5.4 cleanup slice."""
import sys

from refrata.android_entry import main

if __name__ == "__main__":
    sys.exit(main())
