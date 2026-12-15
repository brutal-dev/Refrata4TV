"""QA (step 6): TV manifest invariants — RF-01, RNF-07, LGPD.

Repo-level acceptance checks that do not need a build: the manifest must
declare the leanback launcher (Android TV app row) and NOT require touch
(D-pad only, RNF-07); app data must not be cloud-backed-up (watch history is
personal data — LGPD table in docs/01-requisitos.md §7). The install/launch
experience itself is manual script M-01 in docs/06-testes.md.
"""
import xml.etree.ElementTree as ET
from pathlib import Path

_MANIFEST = (Path(__file__).resolve().parents[1]
             / "packaging" / "android" / "app" / "src" / "main" / "AndroidManifest.xml")
_NS = "{http://schemas.android.com/apk/res/android}"


def _root():
    return ET.parse(_MANIFEST).getroot()


def test_leanback_required_and_touch_optional():
    root = _root()
    features = {f.get(f"{_NS}name"): f.get(f"{_NS}required") for f in root.findall("uses-feature")}
    assert features.get("android.software.leanback") == "true"      # RF-01/RNF-07
    assert features.get("android.hardware.touchscreen") == "false"  # D-pad only


def test_leanback_launcher_category_declared():
    root = _root()
    categories = set()
    for intent in root.iter("intent-filter"):
        actions = {a.get(f"{_NS}name") for a in intent.findall("action")}
        if "android.intent.action.MAIN" in actions:
            categories |= {c.get(f"{_NS}name") for c in intent.findall("category")}
    assert "android.intent.category.LEANBACK_LAUNCHER" in categories


def test_app_data_not_backed_up():
    root = _root()
    app = root.find("application")
    assert app is not None
    # allowBackup=false: history.db/settings (personal data) must not ride
    # along in cloud backups (LGPD, docs/01-requisitos.md §7).
    assert app.get(f"{_NS}allowBackup") == "false"
