<p align="center">
  <img src="docs/assets/social-preview.png" alt="Personal OS Skeleton" width="100%">
</p>

<h1 align="center">Personal OS Skeleton</h1>

<p align="center">
  A privacy-safe, forkable <strong>Personal OS</strong> for Claude Code, Codex and Antigravity. Plain markdown files plus agents that plan your day, keep your notes and track your study.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat" alt="License: MIT">
  <img src="https://img.shields.io/badge/works%20with-Claude%20Code%20%7C%20Codex%20%7C%20Antigravity-orange?style=flat" alt="Works with Claude Code, Codex and Antigravity">
  <img src="https://img.shields.io/badge/privacy-scan--core%20%2B%20pre--push%20%2B%20CI-green?style=flat" alt="Privacy: scan-core + pre-push + CI">
  <img src="https://img.shields.io/badge/status-forkable%20skeleton-lightgrey?style=flat" alt="Status: forkable skeleton">
</p>

---

## Why this exists

I run my own life from a private version of this repo. To publish it, I had to remove my name, family and employer, and make sure a fork can never leak them.

My own checks were not enough. An independent review, run against my real data, found 3 leaks they missed:

1. The scanner skipped binary files.
2. One code path failed open: if the scanner crashed, the push went ahead.
3. My name was inside a commit message template.

All 3 are now blocked by three separate gates: a regex scanner (`scan-core.sh`), a pre-push hook that fails closed, and an opt-in CI workflow. You can fork this repo, fill it with your life, and push it without leaking what you put in.

---

## Feature overview

| Capability | What you get |
|------------|-------------|
| **Plain markdown** | Every task, note and plan is a `.md` file. No app, no lock-in, works in any editor |
| **Multi-agent orchestrator** | Master orchestrator, then domain leads, then specialists |
| **Focus modes** | `/focus [domains/combo]` activates one or more domains at once (`decide`, `deep-work`, `full`, ...) |
| **`make init` + `/init-os`** | One command to hook up git and one slash command to personalise domains, goals, and rules |
| **Privacy shipped** | Scanner + fail-closed pre-push hook + opt-in CI workflow: three independent gates |
| **Semantic memory (optional)** | Postgres + Qdrant recall by meaning. Off by default; plain files work without it |

---

## What is this?

A structured markdown workspace that turns Claude Code into your personal second brain and daily ops hub. It covers three domains out of the box (daily ops, second brain, study), wires them together with agents and slash commands, and includes tooling to keep your private fork private.

The skeleton gives you:

- Domain folders with `_index.md` files that agents read before touching full files
- A `system/` layer for cross-domain config (rules, behavior log, active context, pipelines)
- A library of skills invokable as `/slash-commands` inside Claude Code
- A `_templates/` directory with ready-made domain, agent, and skill scaffolds
- Privacy tooling: PII scanner, pre-push hook, shareable-fork wrapper

---

## Works with your agent

One set of files serves every tool. Edit `AGENTS.md` and `.agents/skills/` only.

| Tool | Instructions | Skills | Run a command |
|------|--------------|--------|---------------|
| Claude Code | `CLAUDE.md` imports `AGENTS.md` | `.claude/skills` is a symlink to `.agents/skills` | `/morning` |
| Codex | `AGENTS.md` | `.agents/skills` | `$morning` |
| Antigravity | `AGENTS.md` | `.agents/skills` | `/morning` |

Other tools that read `AGENTS.md` (Cursor, Copilot, ...) get the instructions too.

> **Windows:** `.claude/skills` is a symlink. Enable Developer Mode and clone with `git clone -c core.symlinks=true ...`.

---

## Quickstart

```bash
# 1. Clone (or fork) and initialise
git clone https://github.com/thakkarsagar12/personal-os-skeleton my-personal-os
cd my-personal-os
make init          # runs setup.sh: installs git hook, checks deps

# 2. Open your agent in the folder
claude             # or: codex / agy

# 3. Personalise
# Inside your agent, run (Codex: use $ instead of /):
/init-os           # guided setup: fills in your name, domains, goal
# Then start your first day:
/morning           # daily briefing
/capture [text]    # quick-capture anything
/evening           # end-of-day review
```

---

## Privacy stance

**This skeleton ships zero personal data.** Your fork is yours. Keep it that way.

Before publishing or sharing your fork, run:

```bash
make scan          # PII scan + shareable-fork check
```

See [`PRIVACY.md`](PRIVACY.md) for the full discipline.

---

## Documentation

| Doc | What it covers |
|-----|----------------|
| [`docs/GETTING-STARTED.md`](docs/GETTING-STARTED.md) | First-run walkthrough, prerequisites, initial config |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Domain layout, agent pipeline, system/ layer |
| [`docs/EXTENDING.md`](docs/EXTENDING.md) | Adding domains, agents, skills, slash commands |
| [`docs/RECOMMENDED-TOOLING.md`](docs/RECOMMENDED-TOOLING.md) | MCP integrations, optional infra (calendar, email, memory DB) |
| [`docs/CUSTOMIZING.md`](docs/CUSTOMIZING.md) | Adapting rules, routines, focus combos to your workflow |
| [`PRIVACY.md`](PRIVACY.md) | Allowlist philosophy, claude-mem hazard, `make scan` discipline |

---

## Key slash commands (once personalised)

| Command | Purpose |
|---------|---------|
| `/morning` | Daily briefing: tasks, calendar, habits |
| `/evening` | End-of-day review |
| `/capture [text]` | Quick-capture to `second-brain/inbox/` |
| `/task [...]` | Task management: add, list, done, next |
| `/focus [domain]` | Activate one or more domains |
| `/backlinks [entity]` | Show files referencing an entity |
| `/lint` | Knowledge-base audit: orphans, stale dates |
| `/weekly-review` | Weekly summary: wins, misses, patterns |

---

## Repository layout

```
.
├── AGENTS.md                  # agent instructions for every tool (customise this)
├── CLAUDE.md                  # one line: imports AGENTS.md for Claude Code
├── .agents/skills/            # skills (slash commands) for every tool
├── Makefile                   # init / doctor / scan / test / help
├── setup.sh                   # first-run setup
├── daily-ops/                 # tasks, habits, routines, reviews
├── second-brain/              # capture, notes, ideas, reading
├── study/                     # study tracks, roadmaps, notes
├── system/                    # cross-domain config and rules
├── _templates/                # scaffolds for new domains/agents/skills
├── docs/                      # full documentation
├── scripts/                   # privacy scanner, doctor, shareable-fork wrapper
└── tests/                     # hermetic test suite (run: make test)
```

---

## Requirements

- One agent CLI: Claude Code, Codex or Antigravity
- `bash`, `git`, `python3` (3.10 or newer recommended)
- Optional: Docker (for memory DB), MCP servers (calendar, email, etc.)

See [`docs/RECOMMENDED-TOOLING.md`](docs/RECOMMENDED-TOOLING.md) for the full optional stack.

---

## License

MIT, see [`LICENSE`](LICENSE). Put your own name in `LICENSE` before you publish your fork.
