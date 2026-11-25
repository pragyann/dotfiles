---
name: feature-loop
description: Build a feature end to end in any project with the full quality loop - requirements-first reasoning, building to the project's conventions, static checks, an own look in the browser, then three independent reviewers (a Claude black-box QA subagent driving the browser and API, a Codex correctness review and a Codex conventions review), repeated until clean, without committing. Use when the user says "/feature-loop", "full loop", "do the loop", or asks to build or change a feature and expects it verified.
---

# Feature loop

The user's standing way of building a feature, so they never have to repeat it. It works in any project; what is particular to one project comes from that project (step 0). Everything below applies unless the request says otherwise. The request after the command is the feature; anything not said is decided by reasoning, not by stopping to ask.

## 0. Learn the project

Before anything else, read what the project says about itself, and follow it over this skill wherever they differ:

1. `.claude/feature-loop.md` in the project root or a parent folder of the repos, if present: this project's repos, where requirements live, reference modules, branch names, how to run and sign in, and extra conventions for the reviewers.
2. `AGENTS.md` / `CLAUDE.md` in each repo, and the architecture or contributing docs they point to.
3. The README and the scripts in the package manifest, for how to type check, lint, test and run.

If a fact the loop needs is in none of these, such as how to sign in or which module to copy, work it out from the code once, and offer to add it to `.claude/feature-loop.md` so the next run does not have to.

## 1. Understand before building

- Read the requirements first: the project's specification, wiki or issue for the feature, and any open questions about it.
- Read the closest finished feature and copy its patterns: file layout, naming, docstrings, tests. Follow what most modules do, not one outlier.
- Where the user proposed an approach, weigh it against the alternatives (data model, edge cases, existing data, what similar products do) and pick the best, saying why. Disagree when there is a reason.

## 2. Decide and record

- Ask only when blocked on a decision that is genuinely the user's and changes what gets built. If the user said they are away, do not ask: take the best decision, and list every decision in the final report so it can be reversed.
- Write agreed behaviour into the project's requirements in the same session, the way that project records them. Never invent a business rule; label assumptions.

## 3. Build

- Branch as the project names branches. Follow its architecture and conventions strictly and match the surrounding code.
- For any user interface, load a design skill if one is available (such as `apple-interface-design`) and design within the project's existing components and tokens.
- Keep the change minimal: nothing added for later, and no helper, type or abstraction the neighbouring code does without.
- Add tests the way the project tests.
- Seed realistic local data for every new screen, so each state can be looked at.

## 4. Verify - loop until clean

Repeat until a full pass finds nothing:

1. **Static**: in each touched repo run the type check, the linter and the tests. Flag any failure, even an unrelated one.
2. **Running app**: run it as the project says (step 0). Never print or commit credentials; read them from the project's env files without echoing them.
3. **Own look**: open every changed screen in a new browser tab and check the populated, empty, loading, error and long-text states, a narrow phone width, keyboard focus and dialogs. Fix what looks off and look again. Close the tabs afterwards.
4. **The three reviewers** (below), in parallel. Verify each finding before acting on it, fix the real ones, rerun the static checks, and run the reviewers again on what changed.

## The three reviewers

The default set. Invoking this skill is the user's approval to start them. Each works apart from the build, so it catches what the builder missed.

| Reviewer | Runs as | Looks for |
| --- | --- | --- |
| Black-box QA | A Claude subagent (Agent tool) with the browser tools and the API | Defects a user would hit |
| Correctness | `codex exec`, read only | Bugs, regressions, security, races, missing validation, broken edge cases |
| Conventions | `codex exec`, read only | Breaks from the project's architecture and the patterns of sibling modules |

### Check they are available first

Before starting them, check each one's tool:

- **Codex**: `command -v codex` finds it.
- **Browser**: browser tools (such as `mcp__claude-in-chrome__*`) are listed or can be loaded.
- **Subagents**: the Agent tool is available.

When all are there, start them without asking. When one is missing, ask the user once, naming what is missing, with options such as: run that review as a Claude subagent instead (for a missing Codex), test through the API only (for a missing browser), do the review in this session, or skip it. Carry on with the answer, and say in the report which reviewer ran how.

### Black-box QA (Claude subagent)

Start a `general-purpose` agent in the background. Its prompt must stand alone, as it knows nothing of this session:

- What changed and which screens and endpoints to test, but not how it was built: it tests as a user, through the UI and the API, without reading the source.
- How to run and sign in (from step 0), with any test password read from the project's files and never printed.
- What to cover: every new and changed flow; create, edit, delete and reorder; each validation error; permission edges (a user without the permission, each account kind or role the change concerns); anything the requirements forbid; phone width and keyboard use; console errors.
- To check values against the data, not only that a request succeeded.
- To put back any data it changes, and to close the browser tabs it opens.
- To report each defect with steps, expected and actual, and to list what passed.

### Codex reviews

Run each as its own background command from the project root, read only, changing no files:

```
codex exec --skip-git-repo-check -s read-only "<prompt>" < /dev/null > <scratchpad>/codex-<name>.txt 2>&1
```

- `< /dev/null` stops Codex waiting on standard input.
- Start each as a separate background command without a trailing `&`, so this session is told when each one finishes. A command that backgrounds Codex itself returns at once and leaves Codex running unseen.
- Each prompt names the change under review: the uncommitted diff of each repo (`git -C <repo> diff` plus untracked files), or the branch's commits against its base once committed.
- Read only the final answer, after the last line reading `codex`.

**Correctness** (`codex-correctness.txt`): bugs, regressions, security issues, race conditions, performance problems, missing validation and broken edge cases, ranked by severity, each with file:line and a concrete failure scenario. Nothing about style or conventions.

**Conventions** (`codex-conventions.txt`): first read each repo's agent instructions and architecture docs, and the project's extra conventions from step 0. Then, for every new or changed file, name the sibling file it should look like in an existing module, taken from what most modules do rather than one outlier, and compare against it: file layout, naming of methods and functions, how entities, repositories, services and responses are built, where shared code lives, reuse of existing helpers and components, and any type, helper or abstraction the neighbours do without. Report each break with file:line, the sibling it departs from and what the sibling does. Run it again after any refactor made in response to the user, as later edits drift too.

## 5. Report

End with: what was built in each repo, every decision taken with its reason, what was verified and how (test counts, screens looked at, the QA agent's cases, each Codex review's findings and what was done about each), anything left open, and the local data seeded. Point to the requirement documents written.

## Standing rules

- **Never commit or push** until the user asks for that specific commit. They review first. When asked, follow the project's commit style, one logical change per commit, and no co-author line.
- Changes beyond the requested feature need the user's approval first, as does anything the project's instructions say to agree before editing.
- Never use the em dash; use a plain dash. Never hard-wrap markdown.
- Comments explain why, one per section, not over-commented. Names are specific. Confirm before renaming something the user named.
- Never enter, print or commit real credentials, tokens or secrets.
- Beyond the three reviewers, ask before starting anything that spawns more subagents.
