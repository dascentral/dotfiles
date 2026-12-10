# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

This is a personal macOS dotfiles repository for automating machine setup and maintenance. All scripts assume the repo is cloned to `~/.dotfiles`.

## Public Repository

This repo is **public on GitHub**. Before every commit, read the staged diff (`git diff --cached`) line by line and confirm it holds only portable, publishable config. Commit history is permanent, so treat each commit as published.

Keep these out of commits:

- Secrets: tokens, API keys, passwords, private keys, auth headers.
- Reconnaissance: names of private repos or orgs, internal hostnames, where credential files live, names of CI secrets, branch-protection status, which third-party services a project holds credentials for.
- Personal details beyond the owner's name and email.
- Project-specific config. It belongs in that project's git-ignored `.claude/settings.local.json` or in another machine-local file (the `Brewfile` pattern).

Settings files are symlinked live (`config/Claude/settings.json` → `~/.claude/settings.json`, plus the editor settings), so apps write to them directly. Claude Code's auto-mode setup, for example, once wrote a private project's security profile into `config/Claude/settings.json`. Review changes in these files with extra care, because the app made them and nobody chose them.

When the diff contains anything in the categories above, stop and tell the user before committing. The global gitleaks pre-commit hook (see `config/Git/`) scans staged changes, but it catches secret patterns only, not reconnaissance. A manual review is still required.

## Key Commands

**Initial machine setup** (run once on a new machine):

```bash
~/.dotfiles/install.sh
```

**Ongoing maintenance** (run regularly to keep the machine up-to-date):

```bash
dotfiles
```

The `dotfiles` binary lives in `bin/` which is added to `$PATH` via `.zshrc`. It pulls the latest repo, runs Homebrew maintenance, updates Composer packages, refreshes Git/SSH/editor configs, and applies macOS settings.

**Run an individual setup script:**

```bash
./scripts/homebrew.sh
./scripts/cursor.sh
./scripts/vscode.sh
./scripts/macos.sh
```

## Architecture

### Entry Points

| File           | Purpose                                     |
| -------------- | ------------------------------------------- |
| `install.sh`   | First-run setup for a new machine           |
| `bin/dotfiles` | Idempotent maintenance script run regularly |

Both source `lib/config.sh` which loads `lib/colors.sh` (terminal color vars) and `lib/functions.sh` (shared utility functions).

### Directory Structure

- **`scripts/`** — Individual setup scripts called by both entry points. Each is self-contained, sources `lib/config.sh`, and is idempotent.
- **`settings/`** — Editor and app settings that get symlinked into place:
  - `settings/Cursor/User/` → `~/Library/Application Support/Cursor/User/`
  - `settings/VSCode/User/` → `~/Library/Application Support/Code/User/`
  - `settings/macOS/config` — macOS `defaults` commands (referenced by `scripts/macos.sh`)
- **`config/`** — Source configs that get linked or copied to `~`:
  - `config/Claude/` — Claude Code user-level config. `scripts/claude.sh` symlinks `settings.json` and `statusline.sh` into `~/.claude/`. Also holds a user-level `CLAUDE.md`. Skills are not managed here.
  - `config/Git/` — Git configuration (linked to `~/.gitconfig`). `hooks/gitleaks-pre-commit` is registered as a config-based `hook.gitleaks` (Git 2.54+), so it runs in every repo alongside repo-local hooks such as Husky.
  - `config/Alfred/` — Alfred workflows
- **`lib/`** — Shared bash utilities (`colors.sh`, `functions.sh`, `config.sh`)
- **`bin/`** — Scripts added to `$PATH` (via `.zshrc`), including personal workflow helpers
- **`Brewfile`** — Machine-specific (git-ignored); `Brewfile.example` is the template

### Settings Management Pattern

Editor settings (`settings/Cursor/User/`, `settings/VSCode/User/`) are **symlinked** from the dotfiles repo into the app's expected location. This means editing `settings/Cursor/User/settings.json` directly modifies the live Cursor settings. The `scripts/cursor.sh` and `scripts/vscode.sh` scripts create these symlinks.

### Brewfile Workflow

The `Brewfile` at the repo root is machine-specific and git-ignored. `Brewfile.example` and `Brewfile.quickstart` serve as templates. Copy one to create your `Brewfile` before running `install.sh`.

### Script Conventions

- All scripts source `lib/config.sh` at the top
- Scripts use shared functions: `info`, `success`, `warn`, `abort`, `line` for colored output
- Scripts are idempotent — safe to re-run multiple times
- `dotfiles_confirm_stable` in `bin/dotfiles` aborts if the repo has uncommitted changes before maintenance runs

### Primary Tech Stack Supported

PHP/Laravel development environment: Composer (with global packages like `laravel/installer`, `laravel/valet`), PHP tooling (Intelephense, PHP-CS-Fixer via Pint), plus general web dev (Tailwind CSS, ESLint, Prettier).

## Agent skills

### Issue tracker

Issues are tracked in this repo's GitHub Issues, using the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default triage labels are used as-is (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
