"""Backend slice S1e: playlist readers (RF-10 streams).

``playlists.py`` flattens M3U/M3U8, PLS and XSPF into playable paths/URLs for
libVLC, with encoding fallbacks, HLS-manifest detection, XSPF DTD (billion-laughs)
rejection and a UNC/network-path safety filter (a remote list must not point at
``\\\\attacker\\share``). Pure logic + temp files.
"""
import os

from refrata.playlists import is_playlist, read_playlist


def test_is_playlist():
    assert is_playlist("a.m3u") is True
    assert is_playlist("a.M3U8") is True
    assert is_playlist("a.pls") is True
    assert is_playlist("a.xspf") is True
    assert is_playlist("a.mkv") is False


def test_m3u_resolves_relative_and_skips_comments(tmp_path):
    (tmp_path / "b.mkv").write_text("x")           # exists -> passes the existence filter
    (tmp_path / "list.m3u").write_text("#comment\nb.mkv\n\n", encoding="utf-8")
    expected = os.path.normpath(str(tmp_path / "b.mkv"))
    assert read_playlist(str(tmp_path / "list.m3u")) == [expected]


def test_hls_manifest_is_itself_playable(tmp_path):
    p = tmp_path / "stream.m3u8"
    p.write_text("#EXTM3U\n#EXT-X-VERSION:3\n", encoding="utf-8")
    # an HLS manifest is media, not a list -> returns the path itself
    assert read_playlist(str(p)) == [str(p)]


def test_pls_orders_by_index(tmp_path):
    (tmp_path / "a.mp3").write_text("x")
    (tmp_path / "b.mp3").write_text("x")
    p = tmp_path / "l.pls"
    p.write_text("[playlist]\nFile2=b.mp3\nFile1=a.mp3\n", encoding="utf-8")
    items = read_playlist(str(p))
    assert [os.path.basename(i) for i in items] == ["a.mp3", "b.mp3"]   # sorted by File index


def test_network_urls_pass_without_existing(tmp_path):
    p = tmp_path / "net.m3u"
    p.write_text("http://example.com/a.mp3\nhttps://example.com/b.m3u8\n", encoding="utf-8")
    assert read_playlist(str(p)) == ["http://example.com/a.mp3", "https://example.com/b.m3u8"]


def test_xspf_rejects_dtd(tmp_path):
    p = tmp_path / "evil.xspf"
    p.write_text(
        '<?xml version="1.0"?><!DOCTYPE xspf [<!ENTITY e "boom">]><playlist></playlist>',
        encoding="utf-8",
    )
    assert read_playlist(str(p)) == []