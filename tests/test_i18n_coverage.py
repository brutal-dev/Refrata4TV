"""QA (step 6): i18n coverage for RNF-09 — all 14 upstream languages.

Guards the repo-level invariants the QA layout gate depends on: every language
declared in ``i18n.LANGUAGES`` has a locale file, every file is valid JSON, and
every entry is a non-empty translation string or a plural-form dict (Qt plural
rules: one/few/many/other). The layout gate itself (no overflow/truncation at
10-foot scale on frames 02–23, per language) is a manual/device test —
script M-15 in ``docs/06-testes.md`` — and is NOT automatable here.
"""
import json

from refrata.i18n import CODES, I18N_DIR, LANGUAGES, SOURCE

_PLURAL_FORMS = {"one", "few", "many", "other"}


def test_fourteen_languages_declared():
    assert len(LANGUAGES) == 14          # RNF-09: all 14 upstream languages
    assert len(set(CODES)) == 14         # no duplicates
    assert SOURCE == "pt"                # pt-BR is the source language


def test_every_language_has_a_locale_file():
    for code in CODES:
        path = I18N_DIR / f"{code}.json"
        assert path.is_file(), f"missing locale file for {code}"


def test_locale_entries_are_strings_or_plural_dicts():
    for code in CODES:
        data = json.loads((I18N_DIR / f"{code}.json").read_text(encoding="utf-8"))
        assert isinstance(data, dict) and data, f"{code}: empty locale file"
        for key, value in data.items():
            assert isinstance(key, str) and key, f"{code}: bad source key {key!r}"
            if isinstance(value, dict):                       # plural entry
                assert value, f"{code}: empty plural entry for {key!r}"
                forms = set(value)
                assert forms <= _PLURAL_FORMS, f"{code}: bad plural forms for {key!r}: {forms}"
                for form, text in value.items():
                    assert isinstance(text, str) and text, f"{code}: empty {form!r} for {key!r}"
            else:
                assert isinstance(value, str) and value, f"{code}: bad value for {key!r}"
