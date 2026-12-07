# Repo guidelines

Generic working rules for a repository worked on by people and AI agents
together. They cover how code is written, how agents are used, and how a
change gets from an idea to production. They describe no specific system:
each repo adds its own architecture, owners and commands in its own files.

Where a repo's own rules disagree with this file, the repo wins. Where two
rules in the repo disagree, stop and ask.

---

## 1. Principles

1. **One source of truth per fact.** A value, list or decision lives in one
   place; everything else derives from it or links to it. Copies drift.
2. **Small, reviewable changes.** One concern per change set. A refactor, a
   reformat, a dependency bump and a feature are four change sets.
3. **Prove, don't assert.** "It works" means a command ran and its output says
   so. A reviewer's "looks safe" is a lead, not a proof.
4. **Reversible first.** Prefer the change that can be rolled back. Anything
   destructive or outward-facing needs an explicit, per-action yes.
5. **Never worse than the baseline.** Every change leaves the checks, tests and
   docs at least as good as it found them.
6. **Write it down.** Decisions, findings and handoffs go into files, not only
   into a chat or someone's head.

## 2. Coding guidelines

### 2.1 Structure

- Follow the existing pattern before inventing a new one. A new pattern needs
  a reason, written down where the next reader will find it.
- Keep modules small and single-purpose. A file that needs a table of
  contents is probably two files.
- Separate **what** (data, configuration, inventory) from **how** (logic,
  modules, scripts). Logic reads data; it never hard-codes it.
- No dead code, commented-out blocks or unused options. Git keeps history.
- Name things for what they are, not how they were built. Prefer full words to
  abbreviations; be consistent with the names already in the repo.

### 2.2 Correctness and safety

- Validate inputs at the boundary; fail early with a clear message that says
  what was expected and what was found.
- Scripts: `set -euo pipefail` (or the language equivalent), quote variables,
  no silent `|| true` without a comment saying why.
- Make operations idempotent: running them twice gives the same result as
  running them once.
- Pin dependencies (lock files, digests, exact versions). Upgrades are their
  own change set, with the changelog read.
- Handle the failure path on purpose: timeouts, retries with limits, and a
  defined state when something half-finishes.

### 2.3 Secrets

- No secret, token, password, private key or certificate in the repo, in code,
  in logs, on the command line or in tool output. Pass them by environment
  variable, file or stdin.
- Printing a secret counts as leaking it. Check "set / unset" or its length,
  never its value.
- Secrets never go to external services: web search, chat tools, tickets,
  pastebins, issue trackers, telemetry, unapproved git remotes.
- If something leaks: stop, say what and where, and let the owner rotate it.
  Do not quietly clean up.

### 2.4 Comments and documentation

- Comment the **why**, not the what. The code says what it does.
- Keep comments short (one or two lines). Longer reasoning goes into the docs,
  linked from the code.
- Record decisions in a "Decisions" section of the relevant docs page: the
  context, the choice, the alternatives rejected. Link it from the code.
- Docs change in the same change set as the code they describe. A stale doc is
  a defect.
- Runbooks give exact commands and the expected output for each step.

### 2.5 Formatting and checks

- One formatter per language, enforced by a check. Mass reformats are their own
  change set.
- Lint and static checks run locally and in CI with the same configuration.
- A new check is committed **before** the changes it judges, so it is not
  written to fit them.
- Ratchet, don't reset: existing violations may be baselined, new ones are
  fixed. Only the owner accepts a baseline increase.

### 2.6 Tests

- Every behaviour change comes with a test that fails without it.
- Tests are fast, deterministic and independent of each other and of the
  network, unless they are explicitly integration tests.
- Test the failure paths, not only the happy path.

## 3. Development process

### 3.1 Flow of a change

```
1. FRAME     restate the goal, list affected paths and their owners,
             risks and stop conditions. Owner: "go" or adjust.
2. PLAN      split into independent lanes; write a brief per lane.
3. BUILD     author works in its own branch or worktree, local checks only.
4. REVIEW    owner of each touched path + an independent reviewer;
             acceptance check against what was asked.
5. PRESENT   summary, review verdicts, open questions, next steps.
6. COMMIT    the owner (a human) commits.
7. ROLL OUT  one step at a time, each step approved.
8. VERIFY    check the real system, record the result.
9. DOCUMENT  update docs and the status log.
```

A task is **done** when it is verified and documented, not when it merged or
applied.

Small changes (a typo, one line, no rollout) may skip PLAN and use a single
reviewer.

### 3.2 Ownership

- Every path has one owner: the one who drafts changes to it and is the first
  reviewer of anyone else's change there.
- Sensitive areas (security, credentials, networking, data deletion) need two
  keys: the owner plus a security reviewer.
- The author never gives the only review.
- A human approves and commits everything.

### 3.3 Review

- Reviewers get the diff and the brief, **not** the author's own summary, so
  they are not anchored on it.
- Each finding has a severity and a `file:line`:

  | severity | meaning | effect |
  | --- | --- | --- |
  | **block** | wrong, unsafe, destructive, leaks a secret | must be fixed before it goes on |
  | **fix** | a real defect that is not dangerous | fixed now, or explicitly deferred to the TODO list |
  | **note** | style, idea, follow-up | optional |

- A verdict (`approve`, `approve with fixes`, `reject`) plus one line on what
  the reviewer did **not** check.
- Reviewers report; they do not fix. A reviewer who edits is an author.
- At most two rounds: review, then a re-check of the fixes only. A third round
  is the owner's decision.
- Two reviewers disagree: both positions go to the owner, with a
  recommendation. No vote.

### 3.4 Acceptance

Separate from code review, someone checks that the **right thing** was built:

- a scope table: each requested item done / partial / missing, with `file:line`;
- every change that was not asked for;
- the local checks and tests, run by the checker;
- whether the tests actually prove the requested behaviour.

### 3.5 Working on real systems

- Every command that touches a real system (even read-only: plans, queries,
  remote reads) is shown first, with what it does and what success looks like.
- Run exactly what was approved. Any change to it is approved again.
- One step at a time. No batching a plan with its apply.
- Read the whole output, not only a filtered summary. Save output that decides
  something.
- **Hard stops** (stop, keep the output, report, propose read-only next
  checks):
  - anything destroys, replaces or recreates a resource;
  - any error or warning the runbook did not predict;
  - state and code disagree;
  - a runbook assumption does not match the repo;
  - two reviewers disagree on safety.
- Stopping means stopping, not "fix it and continue".

### 3.6 Branches and commits

- Work on a branch, never directly on the main branch.
- One change set per commit; the message says why, not only what.
- Commit before deploying anything that builds from the repo.
- No history rewriting on shared branches.

## 4. Agent guidelines

### 4.1 Roles

- **Lead** (the main session): plans, splits work, briefs agents, integrates
  results, runs approved commands, reports to the human. Only the lead talks to
  the human and to real systems.
- **Specialists** (subagents): author or review changes in their area, with
  local tools only.
- **Reviewer and acceptance agents**: own no code and edit nothing, on purpose.
- **Planner**: keeps the roadmap and TODO list in step with the work; writes no
  code.

### 4.2 Permissions

| tier | what | who | approval |
| --- | --- | --- | --- |
| read | read files, `git log/diff/status` | everyone | none |
| local write | edit own paths in own worktree, local builds and checks | authors, lead | review of the diff |
| remote read | plans, queries, read-only remote checks | lead only | per command |
| remote change | apply, deploy, restart, write to a remote store | lead only | per command, named explicitly |
| owner only | commit, push, merge, secrets, credentials, deletion guards | human | — |

- A subagent never goes above local write.
- A yes covers one command, once. It does not carry over to the next command
  or to a subagent.
- Enforce the tiers in tool settings (deny, then ask, then allow), not only in
  prose. Keep allow-rules narrow: no wildcard that covers a remote command.
- If a command is refused, say so and ask. Never reach the same effect another
  way (another tool, a wrapper script, a subagent, disabling a sandbox).

### 4.3 Briefs and reports

Agents cannot talk to each other. Every handoff is a file, so the whole
conversation can be read afterwards.

**Brief** (lead to agent):

```
Goal          one sentence: the outcome, not the method
Paths         what you may edit; what you may only read
Context       facts already established, links to docs
Ruled out     what was tried or decided already
Constraints   tier, no secrets, no remote systems, repo rules apply
Done when     the checks to pass and the report to write
Model         which model and why
```

**Report** (agent to lead):

```
Summary       three lines at most
Changed       file:line list, with why for each
Verified      commands run and their result
Not verified  what could not be checked, and why
Risks         what could be destroyed, restarted or locked out
Questions     each answerable with yes/no or a value
```

- The brief is the context. An agent that needs more asks in Questions and
  stops; it never invents facts.
- A handoff between agents is always report, then lead, then a new brief.

### 4.4 Running agents

- **Parallel by default**: start every independent lane in one go: authors
  whose paths do not overlap, every review, read-only research. Serial are only
  remote steps, human answers, and lanes that need another lane's output.
- Authors work in an isolated worktree; reviewers and planners do not need one.
- Don't spawn an agent for a lookup you can do in a few tool calls. Don't run a
  check yourself that you already delegated.
- Pick the model by what a miss costs: the strongest model for security,
  credentials, destructive or novel work; a mid model for reviews and
  pattern-following changes; a small model only for mechanical edits a check
  will catch, and never as a reviewer.
- Heavy local jobs (large builds, full checks) take a lock so parallel agents
  queue instead of exhausting the machine.
- Never copy the repo wholesale for scratch work (it copies secrets); use a
  worktree or an export without secret files.

### 4.5 Questions and decisions

- Open questions go in one numbered file, each answerable with yes/no or a
  value, marked open/answered with a date. Ask from that file, in one batch.
- Answers are copied into a decisions file.
- Lessons that cost time go into persistent notes, one fact per note.

## 5. Where things are written

| what | where | lifetime |
| --- | --- | --- |
| how we work | a process file at the repo root | permanent |
| what code and docs look like | a structure file at the repo root | permanent |
| how a system works | `docs/` | permanent |
| how to do the next thing (steps, expected output) | `docs/next/` | until done, then folded into `docs/` |
| features, order, status | a roadmap file | permanent, history moved out |
| open work and deferred findings | a TODO file | until done |
| current status | a status log, updated each session | latest entry; older in git |
| task working files (briefs, reports, reviews, saved output) | a git-ignored work folder per task | deleted after the task is logged |
| what the next session needs | a handoff file in the work folder | until read |

Nothing someone needs tomorrow lives only in a chat or a scratchpad.
