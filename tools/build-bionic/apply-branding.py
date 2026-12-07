#!/usr/bin/env python3
"""Apply EXELYN AGENT branding to an upstream opencode source tree.

Idempotent: safe to run on every build, including a tree that was already
branded. Only touches user-facing TUI strings and the wordmark; provider IDs,
config roots and every other upstream identifier stay untouched.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

LOGO_BLOCK = '''export const logo = {
  left: [
    "                             ",
    "█▀▀▀ █__█ █▀▀▀ █___ █__█ █__█",
    "█___ _██_ █___ █___ _██_ ██_█",
    "▀▀▀▀ █__█ ▀▀▀▀ ▀▀▀▀ _██_ █_██",
  ],
  right: [
    "                        ",
    "_██_ █▀▀▀ █▀▀▀ █__█ ▀▀▀▀",
    "█__█ █_▀█ █___ ██_█ _██_",
    "█▀▀█ ▀▀▀▀ ▀▀▀▀ █_██ _██_",
  ],
}
'''

REPLACEMENTS: list[tuple[str, str, str]] = [
    ("packages/tui/src/util/presentation.ts",
     "`opencode -s ${input.session.sessionID}`",
     "`exelyn -s ${input.session.sessionID}`"),
    ("packages/tui/src/util/presentation.ts",
     "${bold}opencode${reset}",
     "${bold}exelyn${reset}"),
    ("packages/tui/src/util/error.ts",
     "Try: `opencode models` to list available models",
     "Try: `exelyn models` to list available models"),
    ("packages/tui/src/mini/splash.ts",
     "`opencode mini -s ${meta.session_id}`",
     "`exelyn mini -s ${meta.session_id}`"),
    ("packages/tui/src/component/dialog-pair.tsx",
     "Run `opencode service set hostname 0.0.0.0`",
     "Run `exelyn service set hostname 0.0.0.0`"),
    ("packages/tui/src/component/dialog-update.tsx",
     "Restart closes OpenCode, then run opencode to use the new version.",
     "Restart closes EXELYN AGENT, then run exelyn to use the new version."),
    ("packages/tui/src/app.tsx",
     'setTerminalTitle(renderer, "OpenCode")',
     'setTerminalTitle(renderer, "EXELYN AGENT")'),
    ("packages/tui/src/app.tsx",
     'title: "Update OpenCode"',
     'title: "Update EXELYN AGENT"'),
    ("packages/tui/src/mini/footer.prompt.tsx",
     'description: "close OpenCode"',
     'description: "close EXELYN AGENT"'),
    ("packages/tui/src/util/error-details.ts",
     "Investigate why this OpenCode component failed",
     "Investigate why this EXELYN AGENT component failed"),
    ("packages/tui/src/util/error-details.ts",
     "global OpenCode configuration",
     "global EXELYN AGENT configuration"),
    ("packages/tui/src/component/logo.tsx",
     "dimensions().width < 44",
     "dimensions().width < 56"),
    ("packages/tui/src/component/logo.tsx",
     "<For each={logo.right}>",
     "<For each={logo.right.slice(1)}>"),
]


def brand_logo(root: Path) -> str | None:
    path = root / "packages/tui/src/logo.ts"
    if not path.is_file():
        return None
    text = path.read_text(encoding="utf-8")
    new, count = re.subn(r"export const logo = \{.*?\n\}\n", LOGO_BLOCK, text, count=1, flags=re.S)
    if count == 0:
        return "logo.ts: pattern not found (upstream layout changed?)"
    if new != text:
        path.write_text(new, encoding="utf-8")
        return "logo.ts: wordmark replaced"
    return "logo.ts: already branded"


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    if not (root / "packages").is_dir():
        print(f"branding: {root} has no packages/ directory; skipped", file=sys.stderr)
        return 1

    logo = brand_logo(root)
    if logo:
        print(f"branding: {logo}")

    changed = 0
    for rel, old, new in REPLACEMENTS:
        path = root / rel
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8")
        if old not in text:
            continue
        path.write_text(text.replace(old, new), encoding="utf-8")
        changed += 1

    print(f"branding: {changed} user-facing string replacement(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
