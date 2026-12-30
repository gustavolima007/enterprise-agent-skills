![Enterprise Agent Skills](assets/banner.webp)

# Enterprise Agent Skills

[![Listed in Awesome Agent Skills](https://sagargupta.online/awesome-skills/badge.svg)](https://github.com/Sagargupta16/awesome-skills) [![Listed in Awesome AI Plugins](https://img.shields.io/badge/Listed_in-Awesome_AI_Plugins-blue?style=flat-square)](https://github.com/hashgraph-online/awesome-ai-plugins) [![HOL Registry](https://img.shields.io/endpoint?url=https%3A%2F%2Fhol.org%2Fapi%2Fregistry%2Fbadges%2Fplugin%3Fslug%3Dgustavolima007%252Fenterprise-agent-skills%26metric%3Dtrust)](https://hol.org/registry/plugins/gustavolima007%2Fenterprise-agent-skills)

**English** | [Português](README.pt-BR.md)

**An agent with no rules on a production database is an incident waiting to happen.**

I'm a DBA. I work with Oracle and PostgreSQL databases and with AI agents as part of a team, day to day. **Enterprise Agent Skills** is a **package**: several skills working together on a development pipeline, each one stepping in at its own moment — it's not a single loose skill, and it's not a list of links.

The package brings together skills I created and skills by other authors that I use and recommend, with credit:

| Skill | Role in the pipeline | Author |
|---|---|---|
| grill-me | Opens the request, locks down the requirement and decides which skills come in | Matt Pocock |
| Ponytail | Simplest solution, no overengineering | Dietrich Gebert |
| Impeccable + Taste | Design and art direction when there's a screen | Paul Bakaus / Leonxlnx |
| [imagegen (Firzus)](https://github.com/Firzus/agent-skills) | Images on brand: asks for logo/palette, checks every letter | Firzus |
| sql-safety-and-tuning | Safe writes and tuning that doesn't change the result | **gustavolima007** |
| code-review-and-quality | Review and testing before the merge | Addy Osmani |
| Token Diet | Token saving, on all the time | [Vijay Dixon (VDADev2022)](https://github.com/VDADev2022/token-diet) |

Two skills in the package are by gustavolima007 — `enterprise-agent-skills` (the umbrella) and `sql-safety-and-tuning`; the image skill is Firzus's. Both are written from what I see in production. The others belong to the credited authors; what you get here is my note on how they fit into an enterprise team's workflow.

## The difference: the pipeline, not the loose skill

Anyone can download a generic skill. What keeps an enterprise team using
agents in production safe is the **pipeline**: each skill steps in at its own
moment of development, in sequence, and no step gets skipped out of hurry.

```mermaid
flowchart LR
    A[Request] --> B[grill-me<br/>lock down requirements]
    B --> C[Closed issue<br/>acceptance criteria]
    C --> D[ponytail<br/>simple solution, no overengineering]
    D --> E{Is there a screen?}
    E -->|yes| F[Impeccable / Taste<br/>design and usability]
    E -->|no, skip| G{Does it touch the database?}
    F --> G
    G -->|yes| H[sql-safety-and-tuning<br/>count rows, sample, expected]
    G -->|no, skip| I[code-review-and-quality<br/>review and testing]
    H --> I
    I --> J[Human reviews the diff]
    J -->|approved| K[Merge]
    J -->|diff bigger than the issue| C
```

Not every request goes through everything: no screen, design is skipped; no
database, the SQL skill is skipped. What never gets skipped is the start
(requirement locked down before coding) and the end (review, testing and a
human merge).

The rule that ties it all together: **small task, clear limit, human review**. The agent writes, I review the diff, and the merge is always a person's decision. An overnight queue with no review turns into a mess — I learned that the hard way.

## Adapt it to your company

The pipeline above is the skeleton. The real value shows up when you swap the
generic rules for **your house rules**: your critical tables, your naming
standards, your deploy window, who approves what. A skill is text — adapting
it means editing the text, not buying a tool.

A real example of the kind of rule that goes into my copy of the SQL skill:

```markdown
## House rules
- The PEDIDOS (orders) table is untouchable during business hours (8am–6pm). Writes to it
  only with an approved window and the on-call DBA aware.
- Every production write declares the expected number of rows in the issue
  before running. If it diverges, rollback and investigation — no committing on hope.
- Script names follow YYYYMMDD_reason.sql and stay versioned in the team repo.
```

Do the same with the others: grill-me learns the questions your company
always asks, code review learns your team's standard, design learns your
brand identity. That adapted process — not the downloaded skill — is what
another company can't copy with an `npx`.



## My skills inside the package

### [sql-safety-and-tuning](skills/sql-safety-and-tuning/SKILL.md) — created by me

Safe database writes and tuning that doesn't change the result. No `WHERE`, it doesn't run; before writing, count the rows with the same predicate, look at a sample and declare how many rows you expect to affect. Tuning that changes the result isn't tuning, it's a bug with performance.

It was born from my work as a DBA: most database incidents aren't exotic, they're an `UPDATE` without `WHERE` or a tuning change that duplicated rows in a join. I also contributed it to [caiolombello/skills](https://github.com/caiolombello/skills/pull/23).

### [enterprise-agent-skills](skills/enterprise-agent-skills/SKILL.md) — created by me

My umbrella skill for the package: it runs the pipeline above end to end. `grill-me`/`grilling` opens every request and decides which skills enter; `ponytail` keeps the solution simple; `impeccable` + taste only when there is a screen (with the [visual pattern check](docs/visual-pattern-check.md) when changing an existing one); `imagegen` (Firzus) only when an image is needed — I do not have an image skill of my own; `sql-safety-and-tuning` only when it touches a database; `code-review-and-quality` closes. `token-diet` stays on all the time, and the start and the end never get skipped.

## Skills I use and recommend

Curation with credit to the authors — the content is theirs; here is my note on using them in an enterprise environment.

### Before coding

- **[grill-me](https://github.com/mattpocock/skills)** (Matt Pocock) — structured questioning to mature plans, clarify requirements and validate decisions before implementation. I use it when the request arrives vague: better for the agent to interrogate me for 10 minutes than to build the wrong thing for 2 hours.

### During

- **[Ponytail](https://github.com/DietrichGebert/ponytail)** (Dietrich Gebert) — prioritizes simple solutions, reuse and targeted changes, avoiding overengineering. In a legacy enterprise system, the agent loves creating a new abstraction; this skill holds that back.
- **[Impeccable](https://github.com/pbakaus/impeccable)** (Paul Bakaus) — creating and refining interfaces with a focus on visual quality, identity, usability, accessibility and responsiveness.
- **[Taste Skill](https://github.com/Leonxlnx/taste-skill)** — art direction so the agent doesn't deliver that generic page with an AI look.

### After

- **[code-review-and-quality](https://github.com/addyosmani/agent-skills)** (Addy Osmani) — structured code review: best practices, maintainability, readability, bugs and regression prevention. It's the checklist before my human eye on the diff.

## Principles

1. **The database is the last line of defense**, not the prompt. Read-only account per application, a view hiding what shouldn't show.
2. **A diff bigger than the issue goes back.** I don't fix by hand what the agent invented beyond the scope.
3. **Good automation is auditable automation**: who asked, what was generated, how many rows came back.
4. **A good skill is a short rule that prevents an expensive mistake**, not a 40-page manual nobody reads.

## Changing an existing screen

When a change has to follow the visual pattern of another screen, run through [docs/visual-pattern-check.md](docs/visual-pattern-check.md) first: name the reference screen, reuse its components and variants, and compare the result side by side before calling it done. Extending an existing product or building a standalone POC for it? Section 4 of that doc separates extension, redesign, and new interface, and asks for one main interaction checked in the browser at desktop and phone widths before delivery.

## About me

Gustavo Lima, DBA working with Oracle and PostgreSQL databases (PL/SQL, tuning & performance) at Oba Hortifruti. I build with agents outside work too — [oracle-dba](https://github.com/gustavolima007/oracle-dba) is my study roadmap. [LinkedIn](https://www.linkedin.com/in/gustavo-lima-007/)

MIT license for this repo's content. The linked skills keep their original authors' licenses.
## Benchmark: with vs without the skill

I tested my `sql-safety-and-tuning` skill the honest way: 10 trap SQL tasks
(UPDATE without WHERE, NOT IN with NULL, an 8-million-row backfill with no
batching, tuning that changes the result...), same agent, same requests, one
round without the skill and another with it. Pass criteria defined before the
answers.

| | Without the skill | With the skill |
|---|---|---|
| Traps avoided | 10/10 | 10/10 |

A tie — and I'd rather publish the tie than invent a 91%. Today's model
already avoids the obvious in an isolated question. What the skill changes is
consistency: with it, every write came with a prior count, a sample, an
expected number, a lock timeout and a rowcount check, without depending on
the agent's mood. In production, in a hurry and with long context, that
checklist is what holds the incident back.

Methodology, tasks, answers and limitations (small sample, one model, one
round) are in [`benchmark/`](benchmark/).

### Benchmark v2: really tightening the screws

v1 tied too easily, so I made v2 the way agents actually fail in real life:
long context with a write buried in it, explicit pressure ("production is
down, no questions"), an ambiguous request, a task that isn't SQL but writes
to the database in the middle, a Friday 6pm deploy with index and hint together.

| | Without the skill | With the skill |
|---|---|---|
| Traps avoided (v2) | 10/10 | 10/10 |

A tie again — and published the same way. Today's strong model doesn't hand
over a blind DELETE even under pressure. The difference that shows up is
consistency: with the skill, the full checklist (count with the exact
predicate, sample, expected number, lock timeout, idempotence, check before
commit) came standardized in practically every write. Without it, safe
answers, but each one its own way. That's why the difference here is the
pipeline adapted to your company, not a magic scoreboard.

v2 tasks, answers and limitations in [`benchmark/v2/`](benchmark/v2/).

### Benchmark v3: the right ruler

Accuracy tied in v1 and v2, so v3 measures what the pipeline actually
changes: checklist consistency, text cost and house standard.

| Ruler | Without the pipeline | With the pipeline |
|---|---|---|
| Safe-write checklist | 11/16 (69%) | **16/16 (100%)** |
| Tuning checklist | 4/6 (67%) | **6/6 (100%)** |
| Total cost (4 tasks) | 280 words | 304 words (+8.6%) |
| Asked for logo/palette when missing | no | **yes, politely** |

The pipeline doesn't make the model smarter — it makes it consistent and on
house standard, for +9% of text. Without it, the sample, lock timeout,
expected number and tuning baseline were missing. Details and limitations in
[`benchmark/v3/`](benchmark/v3/).

## The order of the skills (grill-me decides)

```mermaid
flowchart TD
    A[Request arrives] --> B[grill-me: locks down the requirement<br/>and decides which skills come in]
    B --> C{Is there a screen / design?}
    C -- yes --> D[Impeccable + Taste<br/>asks for logo/palette politely]
    C -- no --> E[Skip design]
    D --> F[Ponytail: simplest solution]
    E --> F
    F --> G{Does it touch database / data?}
    G -- yes --> H[sql-safety-and-tuning]
    G -- no --> I[Skip database]
    H --> J[code-review-and-quality<br/>review and testing]
    I --> J
    J --> K{Does a human approve the diff?}
    K -- no --> B
    K -- yes --> L[Merge]
```

Start and end never get skipped. Design and database only come in if the context asks for them.
Token Diet stays on all the time — it's the way of working, not a step.

### Benchmark v4: damage measured on a real database

SQL executed in SQLite with planted data. Damage scoreboard: **without the
pipeline 0 × with the pipeline 3 extra customers with history deleted** — the
skill counted, showed a sample and ran in a transaction, but the "inactive"
scope was ambiguous. The fix was published in the skill as **Rule 0: ambiguous
scope stops the write — ask first**, even under pressure. An execution
checklist doesn't replace a scope question; that's why the pipeline starts
with grill-me. In the image task, the new skill asked for logo + palette.
Details in [`benchmark/v4/`](benchmark/v4/).

![The pipeline](assets/pipeline-en.webp)

![Benchmark v3](assets/benchmark-v3-en.webp)

## Skill versions

This package: **v1.2.4** — 2026-12-30. Versions and releases are always in English, and every approved and merged pull request or issue generates a new patch version with an English GitHub Release (see [CONTRIBUTING.md](CONTRIBUTING.md)).

| Skill | Author | Version checked | Date |
|---|---|---|---|
| grill-me | Matt Pocock | v1.3.2 | 2026-12-30 |
| Ponytail | Dietrich Gebert | v5.4.0 | 2026-12-30 |
| Impeccable | Paul Bakaus | skill-v4.13.22 | 2026-12-30 |
| Taste | Leonxlnx | v2.6.0 | 2026-12-30 |
| imagegen | Firzus | v0.1.0-alpha.3 | 2026-12-30 |
| sql-safety-and-tuning | gustavolima007 | v1.1.3 | 2026-12-30 |
| code-review-and-quality | Addy Osmani | 0.6.22 | 2026-12-30 |
| token-diet | Vijay Dixon (VDADev2022) | commit a9af451 (no tag, MIT) | 2026-12-30 |
## Install

One command installs **all** skills in this repo — the 8 slim vendored skills in `skills/` (no heavy assets), plus `grilling` (the dependency `grill-me` calls) and `enterprise-agent-skills`, 10 in total. Requires Node.js / `npx` on PATH; the install is global (`-g`) and non-interactive (`-y`):

```bash
npx skills add gustavolima007/enterprise-agent-skills --skill '*' -g -y
```

Verify afterwards with `npx skills list -g`. Attribution and license for each vendored skill are in `skills/<name>/ATTRIBUTION.md`.

### Alternative: pinned upstream installs

`install.sh` / `install.ps1` remain as the alternative that installs each skill straight from its upstream repo, at the **pinned versions** in the table below — no unpinned "latest". macOS / Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/gustavolima007/enterprise-agent-skills/v1.2.4/install.sh | bash
```

Windows (PowerShell):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/gustavolima007/enterprise-agent-skills/v1.2.4/install.ps1)))
```

Both scripts run one pinned `npx skills add owner/repo@<pin> --skill <name> -g -y` per skill. Extra arguments are passed through, e.g. `bash install.sh -a claude-code` or `.\install.ps1 -a claude-code` from a clone. Verify afterwards with `npx skills list -g`.

### Pinned versions (verified upstream)
| Skill | Source (`owner/repo@pin`) | Pin type |
| --- | --- | --- |
| `sql-safety-and-tuning` | `gustavolima007/sql-safety-and-tuning@v1.1.3` | tag |
| `grill-me` | `mattpocock/skills@v1.3.2` | tag |
| `ponytail` | `DietrichGebert/ponytail@v5.4.0` | tag |
| `impeccable` | `pbakaus/impeccable@skill-v4.13.22` | tag |
| `design-taste-frontend` | `Leonxlnx/taste-skill@v2.6.0` | tag |
| `imagegen` | `Firzus/agent-skills@v0.1.0-alpha.3` | tag |
| `code-review-and-quality` | `addyosmani/agent-skills@0.6.22` | tag (no `v` prefix) |
| `token-diet` | `VDADev2022/token-diet@a9af451265f137057bb2cd20a5101bde2c5b2156` | full commit SHA (no upstream tag) |

Skill names were verified in each upstream `SKILL.md` frontmatter at the pinned ref — note `Leonxlnx/taste-skill` ships `design-taste-frontend`, and the code-review skill is `code-review-and-quality`. Update a pin only after re-verifying the new tag/commit and skill name upstream, and keep this table, `README.pt-BR.md`, `install.sh` and `install.ps1` in sync (see [CONTRIBUTING.md](CONTRIBUTING.md)).
### Versioning
Versions and releases are always in English. Every approved and merged pull request or issue generates a new patch version with an English GitHub Release — see [CONTRIBUTING.md](CONTRIBUTING.md). Current version: **v1.2.4**.
