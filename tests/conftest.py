"""Pytest configuration for the Refrata4TV backend test harness.

The TV branch ships no installed package, so ``pytest.ini`` puts ``src`` on the
import path (``pythonpath = src``). Qt runs headless (offscreen) so the logic
tests need no display (CI / emulator host).
"""
import os

import pytest
from PySide6.QtGui import QGuiApplication

# Headless Qt: must be set before any QGuiApplication is created (in the fixture).
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")


@pytest.fixture(scope="session")
def qapp():
    """A headless QGuiApplication, created once per test session."""
    app = QGuiApplication.instance() or QGuiApplication([])
    yield app