# TrafficTwin AI — Team Roadmap

Step-by-step roadmap and live progress tracker for the TrafficTwin AI team, with copy-ready AI-agent prompts for every task.

**Open it:** https://gayashan-indrasankha.github.io/traffictwin-roadmap/

The official task status is in Jira (project TA). This page is for team communication.

## How it works

- `backlog.json` holds the tasks (copied from the main repository's `docs/planning/backlog.json`).
- `roadmap_template.html` is the page; `build_roadmap.py` puts the two together.
- Every push to `main` runs `.github/workflows/pages.yml`, which builds the page and deploys it to GitHub Pages.
- Ticks are shared live through Supabase. The project URL and anon key come from the repository variables `SUPABASE_URL` and `SUPABASE_ANON_KEY`. The anon key is meant to be public: the database only allows reading ticks, and writing them through `set_tick`, which checks the team passcode (`supabase/schema.sql`).

## Update the tasks

1. Copy the new `backlog.json` from the main repository here.
2. Commit and push to `main`. The site updates in about a minute.

## Build locally

```
python build_roadmap.py --out _site/index.html
```

Without the Supabase variables, ticks are saved in the browser only.
