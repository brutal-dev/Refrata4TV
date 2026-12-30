"""Regression lock for the W-FIX-4a search slot name (2026-12-23).

`Library.__init__` binds `self.search` to the MediaFilter proxy model (the Videos
screen's filter). A QML-exposed slot named `search` is shadowed by that instance
attribute — calling it raises "'MediaFilter' object is not callable". The search
overlay therefore calls `findByTitle`; this test locks both halves so the collision
can never silently return.
"""
from __future__ import annotations

from refrata.library import Library, MediaFilter
from refrata.settings import Settings


def test_search_attribute_is_the_proxy_not_a_slot(qapp):
    lib = Library(Settings())
    assert isinstance(lib.search, MediaFilter), (
        "self.search must stay the MediaFilter proxy model (Videos screen filter)"
    )
    assert not callable(lib.search), (
        "a callable lib.search would shadow the proxy again — use findByTitle from QML"
    )


def test_find_by_title_slot_callable(qapp):
    lib = Library(Settings())
    assert lib.findByTitle("") == [], "empty query must return no matches"
    assert lib.findByTitle("zzqxq-never-matches") == []
