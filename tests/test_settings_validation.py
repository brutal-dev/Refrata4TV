"""Backend slice S1d: settings/history input validation (robustness, RNF-11).

``settings.json`` can be hand-edited, half-written by a crash or synced from
elsewhere, so ``settings.py`` validates every stored value and cleans history
rows. These tests guard the validators (shape checks) and the history cleaner —
pure functions. (``theme`` values are validated at the schema level; the dark-only
enforcement lives in ``theme.py`` — ADR-0002.)
"""
from refrata.settings import _clean_history, _clean_settings, _valid


def test_valid_accent_hex():
    assert _valid("accent", "#FF7A2F") is True
    assert _valid("accent", "#ff7a2f") is True
    assert _valid("accent", "#FF7A2F80") is True    # 9 chars (alpha) allowed
    assert _valid("accent", "FF7A2F") is False       # no '#'
    assert _valid("accent", "#FF7A2") is False       # wrong length
    assert _valid("accent", "#GGGGGG") is False      # non-hex


def test_valid_theme_and_volume():
    assert _valid("theme", "dark") is True
    assert _valid("theme", "light") is True          # schema allows both; theme.py forces dark
    assert _valid("theme", "sepia") is False
    assert _valid("volume", 80) is True
    assert _valid("volume", 150) is True
    assert _valid("volume", 151) is False
    assert _valid("volume", True) is False            # bool is not accepted as int


def test_valid_ui_scale_and_folders():
    assert _valid("uiScale", 100) is True
    assert _valid("uiScale", 85) is False             # only 70/80/90/100
    assert _valid("folders", ["/a", "/b"]) is True
    assert _valid("folders", ["/a", 2]) is False


def test_clean_settings_keeps_unknown_and_drops_invalid():
    raw = {"accent": "#FF7A2F", "volume": 200, "resume": True, "futureKey": 42}
    cleaned = _clean_settings(raw)
    # accent/resume valid -> kept; volume 200 invalid (>150) -> dropped;
    # futureKey not in DEFAULTS -> kept (forward compatibility).
    assert cleaned == {"accent": "#FF7A2F", "resume": True, "futureKey": 42}


def test_clean_settings_rejects_non_dict():
    assert _clean_settings(["not", "a", "dict"]) == {}
    assert _clean_settings(None) == {}


def test_clean_history_normalizes_rows():
    raw = [
        {"path": "/a.mkv", "title": "A", "time": 1.0, "pos": 5000, "len": 60000},
        {"path": "/b.mkv", "title": "B", "pos": "x", "len": None},   # bad pos/len -> 0
        {"title": "no path"},                                        # dropped
        {"path": "", "title": "empty"},                              # dropped
        "not a dict",                                                # dropped
    ]
    out = _clean_history(raw)
    assert len(out) == 2
    assert out[0] == {"path": "/a.mkv", "title": "A", "time": 1.0, "pos": 5000, "len": 60000}
    assert out[1]["path"] == "/b.mkv"
    assert out[1]["pos"] == 0 and out[1]["len"] == 0