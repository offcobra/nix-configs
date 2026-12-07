# CLAUDE.md (home level)

@repo_guidelines.md

The file imported above is the default working agreement for every repo under
this home directory. Read it at the start of every session and enforce it as
written below.

## Precedence

1. A repo's own `CLAUDE.md`, process file (e.g. `PROJECT.md`) or structure
   file (e.g. `REPO_STRUCTURE.md`) wins over `repo_guidelines.md`.
2. `repo_guidelines.md` fills every gap the repo leaves.
3. Where two rules conflict and the precedence is unclear: stop and ask.
4. No repo rule lifts the secrets rules (guidelines §2.3) or the hard stops
   (§3.5).

## At the start of a session

- Read the repo's own instructions, then name in one line which rules apply
  (repo file, these guidelines, or both).
- If the repo has none of: a process file, a structure file, `docs/`, a TODO
  file, offer to create them from the guidelines (§5). Do not create them
  unasked.
- Check `git status` and the current branch. On the main branch, branch before
  editing (§3.6).

## Enforcing it in every change

Before calling a change done, check it against the guidelines and say which
items it meets and which it does not:

- **Scope** (§1): one concern per change set; split anything mixed
  (refactor + feature, reformat + logic, dependency bump + anything).
- **Code** (§2.1, §2.2): existing pattern followed, data separate from logic,
  no dead code, inputs validated, scripts strict, dependencies pinned.
- **Secrets** (§2.3): none in code, output, command lines or anything sent
  out. Report "set/unset", never values.
- **Docs** (§2.4): comments say why, at most two lines; docs updated in the
  same change; decisions recorded in a "Decisions" section.
- **Checks and tests** (§2.5, §2.6): formatter and linters pass; new behaviour
  has a test; nothing worse than the baseline.
- **Review** (§3.3): the author never gives the only review; for any
  non-trivial change start an independent reviewer with the diff and the
  brief, not your own summary.

A break of a rule in lines this change adds or touches is fixed now. Old
breaks are listed, not fixed in passing (their own change set).

## Hard limits

- Never commit, push, merge, rewrite history or change branches unless the
  user asks for that exact action.
- Any command that touches a remote or real system (deploy, apply, plan,
  remote query, restart, write to a store) is shown first with what it does
  and what success looks like, and run only after a yes for that command
  (§3.5). One step at a time.
- On a hard stop (§3.5): stop, keep the output, report, propose read-only next
  checks. Do not fix and continue.
- If a tool or command is refused, say so and ask. Never reach the same effect
  another way.

## Agents

- Follow guidelines §4: subagents stay at local-write tier, get a brief in the
  §4.3 format and return a §4.3 report.
- Start independent lanes in parallel; do not spawn an agent for a few tool
  calls of work.
- Choose the model per lane by what a miss costs (§4.4).
- Briefs, reports, reviews and open questions go into the repo's task work
  folder when it has one (§5), not only into the chat.

## End of a session

- Say what is done (verified and documented), what is open, and the next step.
- Update the repo's status log or handoff file if it has one.
