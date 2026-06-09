---
name: pre-pr
description: Tidy the diff and run this project's checks before opening a pull request. Use when asked to prep a PR, verify changes, or check before pushing.
---

Prep the branch for a clean PR.

## 1. Tidy the diff — drop accidental no-op changes

Common slip: a file got edited, the edit turned out unnecessary, but a stray
blank line or whitespace change is left behind — pure noise in the PR.

- Find files whose **entire** change is whitespace/blank-line only — they show
  up in the normal diff but vanish once whitespace and blank lines are ignored:
  ```bash
  comm -23 <(git diff --name-only | sort) \
           <(git diff -w --ignore-blank-lines --name-only | sort)
  ```
  Add `--cached` to both `git diff` calls to check staged changes too.
- Show that list to the user. Each such file's whole change is noise, so restore
  it: `git restore <file>` (reverts it to HEAD). Files that also have real
  changes won't appear in this list, so this won't touch genuine work.
- Then catch leftover whitespace errors (trailing spaces, blank line at EOF) in
  the *remaining* real changes with `git diff --check`, and fix what it reports.

## 2. Run the canonical checks (from CLAUDE.md)

1. Run the build, test, and lint commands documented in `CLAUDE.md`.
2. Report pass/fail per step, with the relevant output on any failure.
3. Do NOT say "ready to PR" unless every step passed **and** the diff is tidy.
