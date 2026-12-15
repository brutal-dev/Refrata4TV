"""Pytest configuration for the Refrata4TV backend test harness.

The TV branch ships no installed package, so ``pytest.ini`` puts ``src`` on the
import path (``pythonpath = src``). Qt runs headless (offscreen) so the logic
tests need no display (CI / emulator host).
"""
import os
import tempfile

import pytest
from PySide6.QtGui import QGuiApplication

# Headless Qt: must be set before any QGuiApplication is created (in the fixture).
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

# Data dir: point REFRATA_DATA at a temp folder for the session so importing
# refrata.settings (which mkdir's DATA_DIR) never touches real user data.
# Mirrors the upstream test convention; must be set before any test module
# imports refrata.settings.
if "REFRATA_DATA" not in os.environ:
    os.environ["REFRATA_DATA"] = tempfile.mkdtemp(prefix="refrata4tv-test-")


@pytest.fixture(scope="session")
def qapp():
    """A headless QGuiApplication, created once per test session."""
    app = QGuiApplication.instance() or QGuiApplication([])
    yield app