#!/usr/bin/env bash
# Session-start hook: asks the agent to load the occam skill before it changes code.
# Claude Code and Codex read plain text. Copilot CLI and the Grok Build agents window
# read JSON, each under its own key.
msg="The occam plugin is installed. Before you write, edit, fix, refactor, rewrite or review code, load the occam skill and follow it. Questions that change no code don't need it."
# msg goes into JSON unescaped: keep it free of double quotes and backslashes.
if [ "${1:-}" = cursor ]; then
  printf '{"additional_context":"%s"}\n' "$msg"
elif [ -n "${COPILOT_HOOK_DIR:-}${COPILOT_PLUGIN_ROOT:-}" ]; then
  printf '{"additionalContext":"%s"}\n' "$msg"
else
  printf '%s\n' "$msg"
fi
