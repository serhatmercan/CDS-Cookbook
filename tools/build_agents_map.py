"""Build ai/AGENTS.md, the entry file for AI assistants, from the README.

The cookbook has no rules of its own: its recipes follow the CDS rules of
CDSGuide and the ABAP rules of ABAPGuide. ai/AGENTS.md therefore holds a
fixed text (where the rules are, and the labels an assistant must respect)
and a generated map from topics to recipes.

The map has one line per row of two README tables:
- "Pattern Categories": the mechanism, then the recipe paths;
- "Repository Map": the path, then its contents.
A path is a backticked token that starts with a recipe folder (Standard/,
Custom/, Extension/, AMDP/, Util/). "**" stands for a whole folder and
"<MODULE>" for any module folder. A path that does not exist is an input
error.

--check fails if ai/AGENTS.md is not the file this script would write.

Usage (from any folder; Python 3.10 or later):
    python tools/build_agents_map.py            write ai/AGENTS.md
    python tools/build_agents_map.py --check    exit 1 if ai/AGENTS.md is not current
    python tools/build_agents_map.py --stdout   print the file instead of writing it

Exit codes: 0 success; 1 --check found a difference, or an input error (a
missing table, a row without a path, a path that does not exist), reported
on stderr; 2 invalid command-line arguments (argparse).
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
README = ROOT / "README.md"
OUTPUT = ROOT / "ai" / "AGENTS.md"
REPOSITORY = "https://github.com/serhatmercan/CDS-Cookbook"
CDSGUIDE = "https://github.com/serhatmercan/CDSGuide"
ABAPGUIDE = "https://github.com/serhatmercan/ABAPGuide"
FOLDERS = ("Standard/", "Custom/", "Extension/", "AMDP/", "Util/")

HEADER = (
    "# CDS-Cookbook — entry file for AI assistants\n"
    "\n"
    "CDS-Cookbook is a library of CDS and AMDP recipes for lookup. A recipe is a pattern to adapt, "
    "not code to paste.\n"
    "\n"
    f"Generated from the tables \"Pattern Categories\" and \"Repository Map\" of `README.md` of "
    f"CDS-Cookbook ({REPOSITORY}) by `tools/build_agents_map.py`; do not edit by hand.\n"
    "\n"
    "## 1 Rules\n"
    "\n"
    "This file has no rules of its own. CDS sources in the recipes follow the CDS rules of "
    f"CDSGuide ({CDSGUIDE}); import CDSGuide's `ai/AGENTS.md` next to this file and cite its "
    "rules by number (CDS Rule 7.1). ABAP and AMDP code follows the ABAP rules of ABAPGuide "
    f"({ABAPGUIDE}), in ABAPGuide's `ai/AGENTS.md`.\n"
)

MAP_HEADER = (
    "\n## 2 Where to look\n"
    "\n"
    "Paths are relative to the root of CDS-Cookbook. In a project that imports this file, read "
    "them under `../CDS-Cookbook/` when the cookbook is cloned next to the project, or under "
    f"{REPOSITORY}/blob/master/. `**` stands for a whole folder, `<MODULE>` for any module folder.\n"
)

LABELS = (
    "\n## 3 Labels to respect\n"
    "\n"
    "Read the header of a recipe before you use it.\n"
    "\n"
    "- `CLASSIC BUT STILL RELEVANT`: classic `define view` and `extend view` recipes are kept on "
    "purpose for on-premise systems. Do not rewrite them into view-entity syntax for style. "
    "For new work, follow CDSGuide: view entities are the default.\n"
    "- `VERSION-DEPENDENT: <feature>`: the feature depends on the release. Check the named "
    "feature in the target system before you reuse the recipe. `P_` and `R_` artifacts always "
    "carry this section.\n"
    "- `// configuration` (`-- configuration` in SQLScript): the literal is an organisational or "
    "Customizing value of one installation. Replace it with a value of the target system; "
    "never copy it as it is.\n"
    "- `Activation`: says where the recipe was activated, which stand-ins it needed, or why it "
    "was not activated. A recipe that was not activated needs the named objects or fields first.\n"
    "- `ZZ_*` fields are placeholders for append fields on SAP tables; the target system needs "
    "its own appends.\n"
    "- `CDSGuide`: names the CDS rule and the CDSGuide chapter that explain the trap the recipe "
    "avoids. Read them before you change the recipe.\n"
    "- No DCL roles ship with the recipes. `#CHECK` restricts nothing until a DCL role exists.\n"
)

TABLES = (
    ("Pattern Categories", "By mechanism"),
    ("Repository Map", "By folder"),
)
TICKED = re.compile(r"`([^`]+)`")


def table_rows(text: str, section: str) -> list[list[str]]:
    """Return the cells of the body rows of the first table under "## <section>"."""
    rows: list[list[str]] = []
    inside = False
    for raw in text.splitlines():
        heading = re.match(r"^## (.*)$", raw)
        if heading:
            if inside:
                break
            inside = heading.group(1).strip() == section
            continue
        if inside and raw.startswith("|"):
            rows.append([cell.strip() for cell in raw.strip().strip("|").split("|")])
    if len(rows) < 3:
        raise SystemExit(f'error: README has no "{section}" table')
    return rows[2:]  # without the header row and the separator row


def path_exists(path: str) -> bool:
    """True if a map path names an existing file or folder."""
    pattern = path.rstrip("/").replace("<MODULE>", "*")
    if pattern.endswith("/**"):
        pattern = pattern[:-3]
    if "*" in pattern:
        return any(ROOT.glob(pattern))
    return (ROOT / pattern).exists()


def map_lines(text: str, section: str) -> list[str]:
    """Return one line per table row; fail on a row without a path or with a missing path."""
    lines: list[str] = []
    for cells in table_rows(text, section):
        if len(cells) != 2:
            raise SystemExit(f'error: README "{section}" row without two cells: {cells}')
        topic, where = cells
        paths = [tok for cell in cells for tok in TICKED.findall(cell) if tok.startswith(FOLDERS)]
        if not paths:
            raise SystemExit(f'error: README "{section}" row without a path: {cells}')
        for path in paths:
            if not path_exists(path):
                raise SystemExit(f'error: README "{section}" names a missing path: {path}')
        lines.append(f"- {topic}: {where}\n")
    return lines


def build() -> str:
    readme = README.read_text(encoding="utf-8")
    out = [HEADER, MAP_HEADER]
    for section, title in TABLES:
        out.append(f"\n### {title}\n\n")
        out.extend(map_lines(readme, section))
    out.append(LABELS)
    return "".join(out)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--check", action="store_true", help="exit 1 if ai/AGENTS.md is not current")
    group.add_argument("--stdout", action="store_true", help="print instead of writing ai/AGENTS.md")
    args = parser.parse_args()

    data = build().encode("utf-8")
    if args.stdout:
        sys.stdout.buffer.write(data)
        return 0
    if args.check:
        if OUTPUT.exists() and OUTPUT.read_bytes() == data:
            print("ai/AGENTS.md is current; every path in the map exists.")
            return 0
        print("ai/AGENTS.md is not current; run python tools/build_agents_map.py", file=sys.stderr)
        return 1
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_bytes(data)
    print(f"Wrote {OUTPUT.relative_to(ROOT).as_posix()} ({len(data)} bytes).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
