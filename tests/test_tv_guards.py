"""Security (step 7): TV-branch guards + hardening checks.

- UPD-01 regression guard: the in-app updater must not start at boot on the TV
  branch (RF-26 post-v1, ADR-0005/RN-05 fork key, RNF-10: egress only to
  user-initiated third parties). The startup call was disabled in __main__.py.
- Injection: history rows carry hostile payloads as plain data (parameterized
  SQL — no interpolation of user input).
- DoS: an oversized playlist is rejected instead of read whole (MAX_PLAYLIST).
- Integrity (OWASP A08): the yt-dlp self-update fetch refuses non-HTTPS and
  non-PyPI addresses before any network call.
"""
from pathlib import Path

import pytest

from refrata import ytdlp
from refrata.history import HistoryStore
from refrata.playlists import read_playlist

_MAIN = Path(__file__).resolve().parents[1] / "src" / "refrata" / "__main__.py"


@pytest.fixture
def store(tmp_path):
    s = HistoryStore(tmp_path / "history.db")
    yield s
    s.close()


def test_updater_not_started_at_boot():
    text = _MAIN.read_text(encoding="utf-8")
    active = [ln for ln in text.splitlines()
              if "updater.start(" in ln and not ln.lstrip().startswith("#")]
    assert active == [], (
        "updater must not start at boot on the TV branch (UPD-01; RF-26 post-v1, "
        f"ADR-0005, RNF-10): {active}")


def test_ytdlp_self_update_defaults_off():
    """OBS-01 (security review): the PyPI self-update check must be opt-in —
    `settings.value("autoUpdate", ...)` must default to False, not True."""
    text = _MAIN.read_text(encoding="utf-8")
    active = [ln for ln in text.splitlines()
              if "autoUpdate" in ln and "ytdlp.allowed" in ln and not ln.lstrip().startswith("#")]
    assert len(active) == 1 and '"autoUpdate", False' in active[0].replace("'", '"'), (
        f"yt-dlp self-update must default OFF (RNF-10): {active}")


def test_hostile_history_payload_stays_data(store):
    evil = "'; DROP TABLE history;--"
    store.played("/movies/a.mkv", evil)
    row = store.get("/movies/a.mkv")
    assert row is not None and row["title"] == evil       # stored verbatim, never executed
    assert store.count(evil) == 1                          # searchable as plain text (instr)
    assert store.recent(10)[0]["path"] == "/movies/a.mkv"  # table intact


def test_oversized_playlist_rejected(tmp_path):
    p = tmp_path / "big.m3u"
    p.write_bytes(b"#EXTM3U\n" + b"x" * (17 * 1024 * 1024))   # > MAX_PLAYLIST (16 MiB)
    assert read_playlist(str(p)) == []                        # rejected, not read whole


def test_ytdlp_fetch_refuses_non_https_and_non_pypi(monkeypatch):
    monkeypatch.delenv("REFRATA_PYPI_URL", raising=False)
    with pytest.raises(RuntimeError):
        ytdlp._get("http://pypi.org/pypi/yt-dlp/json", 1024)     # plain HTTP
    with pytest.raises(RuntimeError):
        ytdlp._get("https://evil.example/yt_dlp.whl", 1024)      # HTTPS, wrong host
