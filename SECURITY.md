# Security policy

## Supported versions

Only the latest release gets fixes.

## What occam contains

- `skills/occam/SKILL.md`: plain-text instructions an AI coding agent reads. It runs no code.
- `evals/`: test cases. Each case's `scaffold.sh` creates a small throwaway project, and runs only when you pass `--scaffold` to `claude plugin eval`. The scripts use no network and no secrets.

## Reporting a problem

Please report security problems privately, not in a public issue. On GitHub, open the repository's **Security** tab and choose **Report a vulnerability**.

Include what you found, how to reproduce it, and what it affects. You should get a first reply within 7 days.

Examples of what to report:

- Wording in the skill that could lead an agent to leak secrets, run unsafe commands, or ignore a user's instructions.
- A scaffold script that reaches outside its working folder or the network.
