"""Backend slice S0/S1: the Android packaging meets the RNF-07 platform floor.

RNF-07 (docs/01-requisitos.md): min API 24, target API 34. The phase-0 skeleton
had ``minSdk 23``; this guards the correction to 24.
"""
import re
from pathlib import Path

GRADLE = Path(__file__).resolve().parents[1] / "packaging" / "android" / "app" / "build.gradle"


def _gradle() -> str:
    assert GRADLE.exists(), f"missing {GRADLE}"
    return GRADLE.read_text(encoding="utf-8")


def test_min_sdk_is_24():
    match = re.search(r"minSdk\s+(\d+)", _gradle())
    assert match, "minSdk not found in app/build.gradle"
    assert int(match.group(1)) == 24, "RNF-07 requires min API 24"


def test_target_sdk_is_34():
    match = re.search(r"targetSdk\s+(\d+)", _gradle())
    assert match, "targetSdk not found in app/build.gradle"
    assert int(match.group(1)) == 34, "RNF-07 requires target API 34"