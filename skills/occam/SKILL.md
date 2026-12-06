---
name: occam
description: Use when about to write, edit, fix, refactor, rewrite, simplify or review code in any language or repository, including small one-file changes. Gives the rules for making the smallest correct change and proving it works.
---

# occam

The simplest change that fully solves the request wins. Every extra line is a line someone must read, test and maintain.

Minimum means the least code for each thing asked, never fewer things. If the request has three parts, all three get done.

## 1. Size the task first

- **Small and clear** (one file, and the request has only one reading: a rename or a typo): do it, look for the project's tests and run them (search before deciding there are none), and report with the three labels from section 9, one short sentence each. No plan, no questions.
- **A bug fix is never in this group**, even a one-line one: follow section 6.
- **Anything else**: go on to section 2.

## 2. Think before writing

- State your assumptions in one or two lines.
- If the request can be read in ways that change what you would build (format, scope, where it goes), ask one specific question before building. If you cannot ask, say which reading you chose and build only that one. Options or flags for the other readings (other formats, filters, destinations) count as building them too.
- If the standard library or code already in the repository does the job, say so and use it.
- If a simpler approach than the one requested exists, say so before building.

## 3. Reuse before you write

Before adding a function, helper or block of logic:

1. Search the repository for code that already does it, by name and by behaviour (grep for key calls and literals, not just names).
2. Check the standard library.
3. If it exists, import it and call it.

If the same logic already appears twice and you need it a third time, extract one shared function and call it. Don't paste a third copy. Two copies are fine: don't merge existing code just because you are editing both places.

## 4. Write the minimum

- Do every part of the request. If you cannot finish a part, say so in the report's **Not done** line. Never leave a stub, a TODO or placeholder code in place of something you were asked to build.
- Nothing beyond what was asked: no extra features, options, flags, settings, environment variables or config files.
- No abstraction (class, base class, factory, registry, wrapper) for code that is used once.
- No error handling, input checks, logging or custom exceptions for situations that cannot happen. Trust inputs your own code already guarantees; validate only at real boundaries such as user input, files and the network.
- Before you finish, ask: would a senior engineer call this overcomplicated? If 200 lines could be 50, rewrite it.

## 5. Change only what the task needs

- Every changed line must trace to the request.
- Don't reformat, rename, reorder, re-comment or "improve" code next to your change, even where you would write it differently.
- Match the existing style: quotes, naming, spacing, patterns.
- Remove imports, variables and functions that your change made unused.
- Leave dead code that was already there. Mention it in your report instead of deleting it.

## 6. Bugs: reproduce first

1. Write a test that reproduces the bug. If the project has no tests, create a small test file next to the code (for example `test_<name>.py`) and keep it.
2. Run it and watch it fail.
3. Fix the code.
4. Run it and watch it pass, then run the rest of the suite.

## 7. Rewrites and refactors: pin the behaviour

1. Make sure tests cover the current behaviour and pass before you start. Add tests if they are missing.
2. Keep public names and signatures unless asked to change them.
3. Rewrite.
4. Run the same tests, unchanged. Never edit a test to make it pass.
5. Report the line count before and after.

## 8. Prove it

- For anything bigger than a section 1 task, write a short plan where every step has a check:
  `1. <step> -> check: <command or observable result>`
- Run the checks. Never report done on a check you didn't run.
- Before reporting, re-read the request and confirm every part of it is done.

## 9. Report

Your final message is exactly these three labelled lines, with no summary before them. For a small task, one short sentence each:

- **Changed:** what you changed, file by file.
- **Verified:** the command you ran and its result.
- **Not done / noticed:** anything skipped or assumed, and anything you noticed outside the task, such as unrelated dead code. Write "nothing" if there is nothing.

## Red flags: stop and re-read the rule

| Thought | Rule |
|---|---|
| "While I'm here, I'll tidy this up." | 5: change only what the task needs |
| "Someone might need this option later." | 4: nothing beyond what was asked |
| "The code I'm reusing takes these parameters, so I'll expose them all as options." | 4: making a choice configurable is not choosing |
| "The main part is done; the rest is minor." | 4: do every part of the request |
| "I'll leave a TODO for that bit." | 4: no stubs in place of asked work |
| "What if this is None?" (your own code guarantees it isn't) | 4: no checks for impossible cases |
| "It's quicker to write my own than to search." | 3: search first |
| "I'll paste it here too, it's only a few lines." | 3: the third copy gets extracted |
| "The fix is obvious, a test is overkill." | 6: reproduce first |
| "There are no tests here, so running the program is enough." | 6: create a test file |
| "The test must be wrong, I'll adjust it." | 7: never edit a test to pass |
| "It looks right, no need to run it." | 8: prove it |
| "I'll go with the most likely meaning." (the readings change what gets built) | 2: ask, or say which reading you chose |
| "This dead code is clutter, I'll delete it." | 5: mention it, don't delete it |
