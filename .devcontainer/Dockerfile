FROM mcr.microsoft.com/devcontainers/universal:2

# Optional: remove a stale Yarn APT repo whose expired GPG key can abort
# docker-in-docker's apt-get update. Keep only if your build trips on it.
RUN rm -f /etc/apt/sources.list.d/yarn.list

# Zero-prompt config for the Claude Code CLI, CONTAINER-ONLY. `bypassPermissions`
# suppresses every permission prompt on its own (an `allow` list would be a no-op
# under bypass, so there isn't one). The VS Code extension is handled separately,
# in devcontainer.json — it doesn't read this file.
# CONTAINER-ONLY because it lives at /etc/claude-code/ — baked into the image,
# never committed, not on the ~/.claude volume — so it applies here and ONLY here
# and can never leak to a bare-metal host run. Being a settings file (not a
# wrapper) it also survives CLI auto-updates.
# Caveat: the `rm -rf /` and `rm -rf ~` circuit breakers still prompt — an
# intentional guard against model error that settings.json can't disable (only a hook can).
RUN mkdir -p /etc/claude-code \
 && printf '%s\n' '{"permissions":{"defaultMode":"bypassPermissions"}}' \
      > /etc/claude-code/managed-settings.json

# Escape hatch when you want prompts back despite the bypass default: press
# Shift+Tab mid-session to cycle out of bypass into a prompting mode. Works in
# both the CLI and the VS Code extension — no wrapper needed.
