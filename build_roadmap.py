"""Build the team roadmap page from backlog.json and roadmap_template.html.

    python build_roadmap.py [--out PATH]

Live team ticks:
  * SUPABASE_URL and SUPABASE_ANON_KEY set in the environment -> ticks are shared
    through Supabase (the GitHub Pages site).
  * Not set -> ticks use the claude.ai artifact database when hosted there,
    otherwise this browser only.
"""
import argparse
import json
import os
from pathlib import Path

HERE = Path(__file__).resolve().parent
ap = argparse.ArgumentParser()
ap.add_argument("--out", default=str(HERE / "ROADMAP.html"))
args = ap.parse_args()

backlog = json.loads((HERE / "backlog.json").read_text(encoding="utf-8"))
template = (HERE / "roadmap_template.html").read_text(encoding="utf-8")

url = os.environ.get("SUPABASE_URL", "").strip()
key = os.environ.get("SUPABASE_ANON_KEY", "").strip()
config = {"supabaseUrl": url, "supabaseKey": key} if url and key else {}


def embed(obj):
    # Safe inside <script type="application/json">.
    return json.dumps(obj, ensure_ascii=False).replace("</", "<\\/")


for marker in ("/*__BACKLOG__*/", "/*__CONFIG__*/"):
    if template.count(marker) != 1:
        raise SystemExit(f"Template must contain {marker} exactly once.")
html = template.replace("/*__BACKLOG__*/", embed(backlog)).replace("/*__CONFIG__*/", embed(config))

out = Path(args.out)
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(html, encoding="utf-8")
mode = "Supabase live ticks" if config else "claude.ai or browser-only ticks"
print(f"Wrote {out} ({len(backlog['tasks'])} tasks, {mode})")
