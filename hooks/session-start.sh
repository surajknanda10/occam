#!/usr/bin/env bash
# SessionStart hook: plain-text stdout is added to Claude's context at the
# start of every session, so the occam skill is loaded for any code change.
cat <<'EOF'
The occam plugin is installed. Before you write, edit, fix, refactor, rewrite or review code, load the occam skill with the Skill tool and follow it. Questions that change no code don't need it.
EOF
