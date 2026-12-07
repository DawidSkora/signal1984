#!/usr/bin/env python3
"""Static project checks that need no Godot binary. Exit code 1 on any error.

1. code      - every .gd in src/ and tests/ is <= 200 lines
2. english   - no Polish diacritics in repo content (English-first game)
3. settings  - project.godot keeps Quest 2 invariants (Mobile, MSAA 2x, OpenXR)
4. canon     - src/resources/days/*.tres match the GDD resource register (section 8)
5. variables - story variable table in CLAUDE.md matches GDD section 5
6. addons    - plugins are installed (warning only)
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
GDD = ROOT / "docs" / "GAME_DESIGN_DOCUMENT.md"
POLISH = re.compile(r"[\u0105\u0107\u0119\u0142\u0144\u00f3\u015b\u017a\u017c\u0104\u0106\u0118\u0141\u0143\u00d3\u015a\u0179\u017b]")
ENGLISH_GLOBS = ["docs/**/*", "src/**/*", "scenes/**/*", "tests/**/*", ".claude/**/*",
                 "tools/**/*", "CLAUDE.md", "SETUP.md", ".cursorrules", "README.md"]
TEXT_EXT = {".md", ".gd", ".tres", ".tscn", ".cfg", ".json", ".py", ".sh", ".dtl", ".dch", ""}
REQUIRED_SETTINGS = {
    'renderer/rendering_method="mobile"': "renderer must be Mobile",
    "anti_aliasing/quality/msaa_3d=1": "MSAA 3D must be 2x",
    "openxr/enabled=true": "OpenXR must be enabled",
    "shaders/enabled=true": "XR shaders must be enabled",
}
ADDONS = ["godot-xr-tools", "dialogic", "godotopenxrvendors", "gut"]

errors: list[str] = []
warnings: list[str] = []


def check_code() -> None:
    for p in list(ROOT.glob("src/**/*.gd")) + list(ROOT.glob("tests/**/*.gd")):
        n = len(p.read_text(encoding="utf-8").splitlines())
        if n > 200:
            errors.append(f"code: {p.relative_to(ROOT)} has {n} lines (> 200)")


def check_english() -> None:
    seen: set[pathlib.Path] = set()
    for pattern in ENGLISH_GLOBS:
        for p in ROOT.glob(pattern):
            if p in seen or not p.is_file() or p.suffix not in TEXT_EXT:
                continue
            seen.add(p)
            for i, line in enumerate(p.read_text(encoding="utf-8", errors="ignore").splitlines(), 1):
                if POLISH.search(line):
                    errors.append(f"english: {p.relative_to(ROOT)}:{i} contains Polish characters")
                    break


def check_settings() -> None:
    text = (ROOT / "project.godot").read_text(encoding="utf-8")
    for needle, msg in REQUIRED_SETTINGS.items():
        if needle not in text:
            errors.append(f"settings: {msg} ({needle} missing in project.godot)")
    if "forward_plus" in text:
        errors.append("settings: Forward+ renderer is forbidden")


def gdd_section(number: int) -> str:
    text = GDD.read_text(encoding="utf-8")
    m = re.search(rf"^## {number}\..*?(?=^## \d+\.|\Z)", text, re.S | re.M)
    return m.group(0) if m else ""


def tres_value(text: str, key: str) -> str:
    m = re.search(rf"^{key} = &?\"?([^\"\n]*)\"?$", text, re.M)
    return m.group(1) if m else ""


def check_canon() -> None:
    register = gdd_section(8)
    rows = re.findall(r"^\|\s*(\d+)\s*\|\s*([\d.]+)\s*\|\s*`(\w+)`\s*\|\s*`(\w+)`", register, re.M)
    if not rows:
        errors.append("canon: GDD section 8 resource register not found or unparsable")
        return
    for day, mhz, task, tape in rows:
        path = ROOT / "src" / "resources" / "days" / f"day_{int(day):02d}.tres"
        if not path.exists():
            continue  # days are created milestone by milestone
        text = path.read_text(encoding="utf-8")
        expected = {"target_frequency_mhz": mhz, "maintenance_task_id": task, "tape_id": tape,
                    "radio_timeline_id": f"day{int(day):02d}_radio"}
        for key, want in expected.items():
            got = tres_value(text, key)
            same = abs(float(got) - float(want)) < 1e-6 if key == "target_frequency_mhz" and got else got == want
            if not same:
                errors.append(f"canon: {path.name} {key}={got!r}, GDD says {want!r}")


def variable_names(text: str) -> set[str]:
    return set(re.findall(r"^\|\s*`(\w+)`\s*\|\s*(?:int|bool|float|String)\b", text, re.M))


def check_variables() -> None:
    gdd_vars = variable_names(gdd_section(5))
    claude_vars = variable_names((ROOT / "CLAUDE.md").read_text(encoding="utf-8"))
    if not gdd_vars:
        errors.append("variables: no variable table found in GDD section 5")
    elif gdd_vars != claude_vars:
        errors.append(f"variables: GDD vs CLAUDE.md mismatch: only GDD={sorted(gdd_vars - claude_vars)}, "
                      f"only CLAUDE.md={sorted(claude_vars - gdd_vars)}")


def check_addons() -> None:
    for name in ADDONS:
        if not (ROOT / "addons" / name).is_dir():
            warnings.append(f"addons: addons/{name} not installed (see SETUP.md)")


def main() -> int:
    for check in (check_code, check_english, check_settings, check_canon, check_variables, check_addons):
        check()
    for w in warnings:
        print(f"WARN  {w}")
    for e in errors:
        print(f"FAIL  {e}")
    print(f"static checks: {len(errors)} error(s), {len(warnings)} warning(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
