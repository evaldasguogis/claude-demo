# Personal notes for this project (gitignored — never shared with the team)

This file is YOURS. Claude loads it alongside `CLAUDE.md`, but it's in
`.gitignore`, so it never gets committed. Use it for things only you care about:

- Scratch reminders, local URLs, your own test accounts.
- Personal style: e.g. "I prefer terse answers — skip the preamble."
- Personal shortcuts: e.g. "When I say 'ship it', run `/pre-pr` first."

## GitHub fine-grained PAT — permissions for this dev container

The token I drop into the `git-creds` volume (for `git` over https + the
`gh-workflow` PR skills). Goal: **least privilege** — push/pull and help with
PRs, but it must NOT carry my branch-protection bypass power. Interim: using the
`gh auth login` OAuth token (full power) until this PAT is approved.

**Repository access:**
- **All repositories** in the `Nastel` org — needed for the org-wide skills
  (`my-prs`, `review-queue` search `--owner Nastel`). This is what triggers
  org-owner **approval**.
- A narrower selection only shows PRs in those repos (incomplete results).
  `stale-branches` is current-repo-only, so it's fine with just one repo.

**Permissions:**
- **Contents: Read and write** — git push/pull/clone + branch deletes (`stale-branches`).
- **Pull requests: Read and write** — Read is all the 3 skills need; Write for
  when I actually open/comment on PRs.
- **Checks: Read** (+ **Commit statuses: Read**) — CI status (`statusCheckRollup`)
  in `my-prs`; without it that column is just empty.
- **Metadata: Read** — mandatory, auto-included.
- **Administration: DO NOT GRANT.** This is the whole point — it gates repo
  settings and branch-protection bypass. Omitting it keeps the token from
  carrying my bypass power.

Set an **expiration**. When it lands, swap ONLY the `~/.git-creds/.git-credentials`
file — nothing else changes.
