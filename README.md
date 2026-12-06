<h1 align="center">occam</h1>

<p align="center">
  <b>Occam's razor for AI coding agents.</b><br>
  No extra code, no repeated code, no stray edits, and every change checked.
</p>

<p align="center">
  <a href="https://github.com/surajknanda10/occam/releases"><img alt="Latest release" src="https://img.shields.io/github/v/release/surajknanda10/occam"></a>
  <img alt="Claude Code plugin" src="https://img.shields.io/badge/Claude%20Code-plugin-D97757">
  <img alt="13 eval cases" src="https://img.shields.io/badge/evals-13%20cases-1f6f43">
</p>

<p align="center">
  <a href="#the-problem">The Problem</a> ·
  <a href="#the-fix">The Fix</a> ·
  <a href="#install">Install</a> ·
  <a href="#results">Results</a>
</p>

occam is a plugin that makes your coding agent write the smallest change that fully does the job, then prove it works. It is built and measured on Claude Code. It is inspired by Andrej Karpathy's notes on how coding agents go wrong, and its effect is measured, not assumed.

## The Problem

AI coding agents are fast, but they often:

- **Assume instead of asking.** They pick one meaning of your request and run with it.
- **Write more than you need.** Extra options, extra layers, and new code for things that already exist.
- **Change what you didn't ask for.** Nearby code gets reformatted, "improved" or deleted.

## The Fix

| The problem | What occam makes the agent do |
|---|---|
| **Assumes instead of asking** | Say what it assumes, and ask when your request could mean two things |
| **Writes more than you need** | Use what your code or the standard library already has, then write the least code for what you asked |
| **Changes what you didn't ask for** | Touch only what the task needs, and tell you about other unused code instead of deleting it |

It also has to **prove its work**: for a bug it first writes a test that fails, and it runs the checks before it says "done".

> [!NOTE]
> **Minimum means the least code for each thing you ask for, never fewer things.** Ask for three changes and you get all three.

## Install

```text
/plugin marketplace add surajknanda10/occam
/plugin install occam@surajknanda
```

On Claude Code 2.1.275 or later, one line does both: `/plugin install occam --marketplace surajknanda10/occam`

> [!TIP]
> Install the plugin rather than copying the skill. In Claude Code its startup hook loads occam in every session.

<details>
<summary><b>Other ways to use it</b></summary>

<br>

- **Plain skill, no hook:** copy `skills/occam/` into `~/.claude/skills/` (all your projects) or into a project's `.claude/skills/`. Claude then loads it only when it decides the task matches. In our test on Claude Sonnet 5.5 that was 18 of 36 runs.
- **Other agents:** any agent that reads the Agent Skills format can use the same `skills/occam/` folder.

</details>

### Codex, Copilot and Grok Build

| Tool | How to install | Tested so far |
|---|---|---|
| **Codex** | `codex plugin marketplace add surajknanda10/occam`<br>`codex plugin add occam@surajknanda`<br>Then approve the startup hook with `/hooks` | Install and startup hook; real sessions with the skill |
| **Copilot CLI** | `copilot plugin marketplace add surajknanda10/occam`<br>`copilot plugin install occam@surajknanda` | Install, startup hook and two real sessions: both wrote the test, and without occam neither did |
| **Grok Build** app (formerly Cursor) | **Customize** → **From GitHub Repository** → this repository's address | Not yet |
| **Grok Build** terminal | `grok plugin marketplace add surajknanda10/occam`<br>`grok plugin install occam --trust`<br>The startup message does not reach the model here | Not yet |

> [!IMPORTANT]
> **On Codex, add one line to your project's `AGENTS.md`:** `When you change code, add and run tests to verify it, including a failing test first for a bug.` The Codex model we tested has a built-in rule not to add or run tests unless asked, which otherwise overrides occam's test-first rule.

## Results

Each model got 12 coding tasks, 3 times each, so 36 tries. **A try counts only if it passed every check.**

| Model | Without occam | With occam |
|---|:---:|:---:|
| Claude Sonnet 5.5 | 23 of 36 | **35 of 36** |
| Claude Haiku 5.5 | 23 of 36 | **35 of 36** |
| Claude Opus 5.5 | 28 of 36 | **35 of 36** |

With occam, each model missed once: Sonnet and Opus combined code nobody asked them to combine, and Haiku added options nobody asked for.

These are 12 small Python projects, tested in November 2026, so read the numbers as results on this test set, not as a guarantee.
