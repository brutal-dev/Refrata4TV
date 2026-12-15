"""Backend slice S1f: subtitle text parsing (RF-19).

``subparse.py`` reads SRT/WebVTT and ASS/SSA into (start_ms, end_ms, text) cues,
drops styling tags (ASS overrides, HTML-ish), keeps line breaks, and bounds
size/count so hostile files only yield fewer cues. Encoding fallbacks included.
Pure logic.
"""
from refrata.subparse import decode, parse, parse_ass, parse_srt_vtt, to_srt


def test_srt_single_cue_strips_tags():
    srt = "1\n00:00:01,000 --> 00:00:04,000\nHello <i>world</i>\n\n"
    assert parse_srt_vtt(srt) == [(1000, 4000, "Hello world")]


def test_parse_sorts_cues_by_start():
    srt = ("1\n00:00:02,000 --> 00:00:03,000\nB\n\n"
           "2\n00:00:00,500 --> 00:00:01,000\nA\n\n")
    cues = parse(srt.encode("utf-8"), "x.srt")
    assert [c[2] for c in cues] == ["A", "B"]


def test_vtt_hours_and_milliseconds():
    vtt = "WEBVTT\n\n00:01:02.500 --> 00:01:04.000\nLine\n"
    assert parse_srt_vtt(vtt) == [(62500, 64000, "Line")]


def test_ass_dialogue_strips_overrides_and_newlines():
    ass = ("[Script Info]\nTitle: x\n\n[Events]\n"
           "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
           "Dialogue: 0,0:00:01.00,0:00:02.00,Default,,0,0,0,,{\\an8}Hi\\Nthere\n")
    assert parse_ass(ass) == [(1000, 2000, "Hi\nthere")]


def test_decode_fallbacks():
    # "café" as explicit UTF-8 bytes (c a f 0xC3 0xA9) — not .encode("utf-8"),
    # which linters flag and a locale default would make non-deterministic.
    assert decode(b"caf\xc3\xa9") == "café"
    assert decode("hi".encode("utf-16")) == "hi"          # BOM detected
    assert decode(b"caf\xe9", "cp1252") == "café"          # fallback encoding


def test_to_srt_roundtrip():
    cues = [(1000, 2000, "Hi")]
    srt = to_srt(cues)
    assert "00:00:01,000 --> 00:00:02,000" in srt
    assert parse_srt_vtt(srt) == cues