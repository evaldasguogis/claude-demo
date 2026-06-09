# Demo: a hardened team setup for Claude Code

A reference for running Claude Code on a project — **any stack** — safely, across
a team, including outside contributors. Copy these files into a real app repo;
nothing here is specific to this folder.

This folder is the **application-repo** side of the setup:

```
demo/
├── CLAUDE.md                    ← project conventions + CANONICAL build/test (shared)
├── CLAUDE.local.md              ← your personal notes (gitignored)
├── .claudeignore                ← keep secrets/noise out of context
├── .env.sample / .env           ← committed template / local secrets (gitignored)
├── .gitignore .gitattributes .editorconfig
├── tools/                       ← project helper scripts (empty placeholder)
├── .devcontainer/               ← the sandbox: how Claude runs
└── .claude/
    ├── settings.json            ← shared: enables the marketplace plugin (committed)
    ├── settings.local.json      ← your personal settings (gitignored)
    ├── hooks/audit-git.sh        ← PreToolUse hook: logs every git/gh command (committed)
    ├── skills/pre-pr/           ← project-only skill (committed)
    ├── agents/pr-describer.md   ← project subagent (committed)
    └── rules/                    ← path-scoped rules: src/** and the REST layer (committed)
```

**Two layers of customization:** *committed = shared with the team* (`CLAUDE.md`,
`.claude/settings.json`, and everything under `skills/`, `agents/`, `rules/`);
*`.local` / gitignored = just you* (`CLAUDE.local.md`, `.claude/settings.local.json`).
This `.claude/` folder is what's specific to **this** project — cross-project
tooling lives in the separate marketplace repo:
**https://github.com/evaldasguogis/shared-tools-marketplace** — a Claude Code
plugin marketplace (`gh-workflow`: my-prs, review-queue, stale-branches) that
every app points at via `.claude/settings.json`.

---

## The mental model: three layers, each catching what the others miss

| Layer | Stops | How |
|---|---|---|
| **Container** | Trashing your **host** (SSH keys, AWS creds, host shell) | Only code + three scoped volumes are mounted. Nothing host-sensitive. |
| **Branch protection** | Trashing the **remote** (force-push, branch/repo deletion) | Server-side rules on GitHub. **A token is NOT a guardrail** — push access can force-push/delete unless the server forbids it. |
| **`.claudeignore`** | Secrets leaking into the **prompt** | The file path never enters context. |

Inside that box, permission prompts add little, so we turn them off
(`bypassPermissions`, baked into the image — see `.devcontainer/Dockerfile`).
**A strict sandbox is what earns the relaxed interior.**

The one thing that *doesn't* relax: the `PreToolUse` hook wired in
`.claude/settings.json` logs every `git`/`gh` command to a daily file under
`.claude/logs/` (auto-pruned after 7 days). Hooks fire regardless of permission
mode, so the **audit trail survives even with prompts off** — the guardrail the
bypass can't switch off.

> **Still getting prompts in the container?** `bypassPermissions` is silently
> refused if `disableBypassPermissionsMode: "disable"` is set *anywhere the
> session reads* (your host `~/.claude/settings.json` from step 4 is fine — it's
> a different machine; the trap is setting it inside the container or in a
> committed project settings file). Grep your settings hierarchy for it first.
>
> Note the VS Code extension is separate: it doesn't read the CLI's
> `managed-settings.json`, so it has its own bypass keys in `devcontainer.json`
> (`claudeCode.allowDangerouslySkipPermissions` + `initialPermissionMode`).

### Why Docker-in-Docker, not the host socket

`.devcontainer/devcontainer.json` gives the container Docker via the
`docker-in-docker` feature (`moby: false`) — a **nested daemon**. Containers
Claude starts live *inside* the dev container.

> ⚠️ **Never** bind-mount the host's `/var/run/docker.sock` into the container.
> That hands the AI control of the host Docker daemon — it can launch a
> privileged container mounting the host filesystem and escape. A sandbox that
> mounts `docker.sock` is not a sandbox.

---

## Setup order

1. **GitHub side (do this first, it's the load-bearing guardrail):**
   - Protect `main`/release branches: force-push **off**, deletion **off**,
     require PR review.
   - Issue a **fine-grained PAT** scoped to only the needed repos,
     `contents: write`, **no `administration`** (so it can't delete the repo).

2. **Shared marketplace** — already published at
   `github.com/evaldasguogis/shared-tools-marketplace`. It's generic dev tooling
   (no secrets), so it's public/broadly readable; new shared tooling goes there.

3. **In each application repo**, commit these files:
   `.devcontainer/`, `.claude/settings.json`, `CLAUDE.md`, `.claudeignore`,
   `.gitignore`, `.gitattributes`, `.editorconfig`, and `.env.sample`
   (the template — never the real `.env`).

4. **Each developer, one-time host guard** — add to your **host**
   `~/.claude/settings.json` so you can never accidentally yolo on bare metal:
   ```json
   { "permissions": { "disableBypassPermissionsMode": "disable" } }
   ```

5. **First run inside the container** (persists in volumes, so it's once):
   ```bash
   cp .env.sample .env   # then fill in real local values — .env is gitignored
   gh auth login         # → gh-config volume
   claude                # OAuth login → claude-data volume
   # drop your least-privilege fine-grained PAT into the git-creds volume so git
   # over https uses it (and never VS Code's host-credential forwarding):
   printf 'https://<user>:<PAT>@github.com\n' > ~/.git-creds/.git-credentials
   ```
   Shared skills install on first prompt; if the auto-prompt doesn't fire, run
   `/plugin marketplace add evaldasguogis/shared-tools-marketplace` once.

---

## What about external contributors who can't reach the marketplace?

They're fine. Plugins are **best-effort** — if the marketplace is unreachable,
the session starts normally and the skills just don't load. The reason it
*stays* fine: **canonical build/test commands live in `CLAUDE.md` and the build
files, never only in a skill.** A skill should only ever *wrap* a command that's
already documented — e.g. a `/build` skill just runs the build command already in
`CLAUDE.md`; without the skill, you (or Claude) run that command directly.
Nothing is lost but a keystroke.

---

## Escape hatch

Even in a bypass-by-default container you can get prompts back: press
**Shift+Tab** mid-session to cycle out of bypass into a prompting mode. Works in
both the CLI and the VS Code extension — no wrapper needed.

---

## Verify it works

The marketplace is live and CI-validated. To confirm the plugin loads, run
`claude` in a repo that commits the `.claude/settings.json` from here, then
`/plugin` and check `gh-workflow` (my-prs / review-queue / stale-branches)
appears with no errors. To add it ad hoc in any repo:
`/plugin marketplace add evaldasguogis/shared-tools-marketplace`.
