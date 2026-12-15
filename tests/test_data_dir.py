"""Backend slice S1b (ADR-0003): the data-dir resolution contract.

ADR-0003: on Android the platform glue sets ``REFRATA_DATA`` to the app-private
files dir, and ``settings.resolve_data_dir`` honours it. These tests guard that
contract (and the desktop defaults) without touching real user data — the
session ``REFRATA_DATA`` temp folder is set in ``conftest.py``.
"""
from pathlib import Path

from refrata.settings import resolve_data_dir


def test_refrata_data_override_wins(tmp_path):
    # Android contract: the glue points REFRATA_DATA at app-private storage.
    target = tmp_path / "app-private"
    assert resolve_data_dir({"REFRATA_DATA": str(target)}) == target


def test_localappdata_default():
    base = Path("C:/Users/tester/AppData/Local")
    assert resolve_data_dir({"LOCALAPPDATA": str(base)}) == base / "Refrata"


def test_home_fallback_when_no_override():
    # No REFRATA_DATA and no LOCALAPPDATA -> ~/.Refrata (the Android/Linux path;
    # on Android the glue must still set REFRATA_DATA for app-private storage).
    assert resolve_data_dir({}) == Path.home() / "Refrata"


def test_resolution_does_not_create_dirs(tmp_path):
    # resolve_data_dir is pure resolution: it returns a Path, it does not mkdir.
    target = tmp_path / "nested" / "dir"
    assert resolve_data_dir({"REFRATA_DATA": str(target)}) == target
    assert not target.exists()