"""Backend slice S1c: the history data layer (personal data + resume).

Guards ``refrata/history.py`` — the SQLite watch-history store (LGPD personal
data) and the accent-insensitive search key — which the TV app reuses for
History (RF-11), resume (RF-06) and library search (RF-25). Pure logic + a temp
SQLite file; no Qt event loop and no Android toolchain needed.
"""
import pytest

from refrata.history import HistoryStore, fold


def test_fold_strips_accents_and_case():
    assert fold("Ação") == "acao"
    assert fold("AÇÃO") == "acao"
    assert fold("João") == "joao"
    assert fold("Ça va") == "ca va"
    assert fold("") == ""


@pytest.fixture
def store(tmp_path):
    s = HistoryStore(tmp_path / "history.db")
    yield s
    s.close()


def test_fresh_store(store):
    assert store.fresh is True
    assert store.get("/nope") is None


def test_played_creates_and_counts(store):
    store.played("/movies/a.mkv", "Movie A", when=100.0)
    row = store.get("/movies/a.mkv")
    assert row["title"] == "Movie A"
    assert row["plays"] == 1
    # playing again bumps the count and keeps a single row (PK on path)
    store.played("/movies/a.mkv", "Movie A", when=200.0)
    assert store.get("/movies/a.mkv")["plays"] == 2


def test_set_position_and_done(store):
    store.played("/m/b.mp4", "B", when=1.0)
    store.set_position("/m/b.mp4", 60_000, 120_000)
    assert store.get("/m/b.mp4")["pos"] == 60_000
    assert store.get("/m/b.mp4")["len"] == 120_000
    # watched to the end marks done (sticky)
    store.set_position("/m/b.mp4", 119_000, 120_000, done=True)
    assert store.get("/m/b.mp4")["done"] is True


def test_recent_orders_newest_first_and_searches(store):
    store.played("/a.mkv", "Água", when=10.0)
    store.played("/b.mkv", "Boleia", when=20.0)
    # newest first (ORDER BY last DESC)
    assert [r["path"] for r in store.recent(10)] == ["/b.mkv", "/a.mkv"]
    # accent-insensitive search on the folded key
    assert [r["path"] for r in store.recent(10, query="agua")] == ["/a.mkv"]
    assert store.count() == 2


def test_remove_and_clear(store):
    store.played("/a.mkv", "A", when=1.0)
    store.played("/b.mkv", "B", when=2.0)
    store.remove("/a.mkv")
    assert store.get("/a.mkv") is None
    assert store.count() == 1
    store.clear()
    assert store.count() == 0