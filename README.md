![enterprise-agent-skills](assets/banner-en.webp)

# enterprise-agent-skills

[English](README.md) | [Português (Brasil)](README.pt-BR.md)

[![Listed in Awesome Agent Skills](https://sagargupta.online/awesome-skills/badge.svg)](https://github.com/Sagargupta16/awesome-skills) [![Listed in Awesome AI Plugins](https://img.shields.io/badge/Listed_in-Awesome_AI_Plugins-blue?style=flat-square)](https://github.com/hashgraph-online/awesome-ai-plugins) [![HOL Registry](https://img.shields.io/endpoint?url=https%3A%2F%2Fhol.org%2Fapi%2Fregistry%2Fbadges%2Fplugin%3Fslug%3Dgustavolima007%252Fenterprise-agent-skills%26metric%3Dtrust)](https://hol.org/registry/plugins/gustavolima007%2Fenterprise-agent-skills)

Building a system with an AI agent on your team? This is a curated, benchmarked set of skills that keeps the agent inside enterprise guardrails — from the first spec to production SQL — without slowing the team down.

**Who it is for:** developers and teams shipping real systems (APIs, data, internal tools) with an agent in the loop. **What it solves:** the agent guessing requirements, skipping review, writing unsafe SQL, and burning tokens — the four ways agent-built systems break in production.

## Install

```bash
npx skills add gustavolima007/enterprise-agent-skills --skill "*" -g -y
```

Pinned, reproducible alternative: `./install.sh` (Linux/macOS) or `.\install.ps1` (Windows) — installs the exact versions in the table below.

## The skills, by author

| Skill | Author | Version checked | Date |
|---|---|---|---|
| grill-me | Matt Pocock | v1.3.2 | 2026-12-30 |
| Ponytail | Dietrich Gebert | v5.4.0 | 2026-12-30 |
| Impeccable | Paul Bakaus | skill-v4.13.22 | 2026-12-30 |
| Taste | Leonxlnx | v2.6.0 | 2026-12-30 |
| imagegen | Firzus | v0.1.0-alpha.3 | 2026-12-30 |
| sql-safety-and-tuning | gustavolima007 | v1.2.12 | 2026-12-31 |
| code-review-and-quality | Addy Osmani | 0.6.22 | 2026-12-30 |
| token-diet | Vijay Dixon (VDADev2022) | commit a9af451 (no tag, MIT) | 2026-12-30 |

## One flow

![The pipeline](assets/pipeline-en.webp)

```text
grill-me (spec) -> enterprise-agent-skills (guardrails) -> impeccable / taste-skill (UI)
  -> sql-safety-and-tuning (data) -> code-review-and-quality (review) -> token-diet (cost)
```

One pipeline, each skill with one job: clarify before coding, build inside the rules, review before merge, and keep SQL and token cost under control the whole way.

## What each skill does

- **grill-me** — interrogates the spec before any code: scope, edge cases, what done means.
- **enterprise-agent-skills** — the umbrella guardrails: architecture, security and delivery rules for the team.
- **Ponytail** — keeps the solution as small as the problem allows; no speculative abstraction.
- **Impeccable + Taste** — UI quality bar: layout, typography and visual polish a reviewer would accept.
- **imagegen** — generates the visual assets the product needs, on brief.
- **sql-safety-and-tuning** — production SQL without the accidents: proven filters, result-preserving tuning, planned locks.
- **code-review-and-quality** — review checklist before merge: correctness, tests, risk.
- **token-diet** — cuts token cost without cutting context that matters.

**When to use the set:** a new system, a feature with real users, or data you cannot afford to lose. **When to skip it:** a throwaway prototype nobody will maintain.

## Benchmarks

![Benchmark v1.2.4](assets/benchmark-v124.webp)

- **Trap tasks:** on 10 ambiguous-scope tasks the guardrail tied the strong baseline **10/10 vs 10/10** — and won the tie on process: it asked before writing, every time.
- **Weaker model, big lift:** checklist compliance **11/16 -> 16/16** and SQL tuning **4/6 -> 6/6** with the skills, for **+8.6% tokens**.
- **SQL skill alone:** **100% (8/8) on 3 models** vs 75-87.5% without (+16.7 pp); **137,129 rows** migrated with **0 errors**; database checklist (v1.2.0) **16/18 -> 18/18**, Instacart **-99.99%**.

Full method, tables and raw runs: [benchmark/README.md](benchmark/README.md) · [benchmark/v2](benchmark/v2/) · [benchmark/v3](benchmark/v3/) · [benchmark/v4](benchmark/v4/)

- **Screen build (v1.2.4):** UI screen quality **1.5/5 -> 5/5** with the set (Impeccable + Taste in the flow).

### Benchmark tasks (kept here for future comparisons)

- **Screen:** build the product screen from a short brief; scored /5 on layout, hierarchy and polish.
- **Trap tasks (10):** ambiguous-scope requests where the right move is to ask before writing.
- **Checklist + tuning:** enterprise checklist (16 items) and SQL tuning set (6) on a weaker model.
- **SQL T1-T10:** delete inactive customers, +10% pending orders (SP), purge old cancelled orders, active-customer report, company banner, slow report tuning, month-end closing, duplicate customers, price table update, LGPD anonymization.

## Adapt it to your company

Fork it, then edit the company layer only: stack, naming, review bar and data rules in `skills/enterprise-agent-skills/`. Keep the upstream skills pinned (table above) and re-run `./install.sh` after each bump — your rules stay yours, updates stay one command away.

## Versions

- **v1.2.16** — sql-safety-and-tuning v1.2.12: rollback cost assessed before terminating idle/active blockers; per-batch count verified against its own slice.
- **v1.2.15** — sql-safety-and-tuning v1.2.11: incident mode (blocker-first triage, cancel before kill) and reproducible benchmark standard upstream; no new benchmark run.
- **v1.2.14** — enterprise-agent-skills: pre-submission checklist in `references/` (scope, diff, screen, database syntax and safety, review, delivery); SKILL.md points to it.
- **v1.2.13** — sql-safety-and-tuning v1.2.10: lock timeout restore fixed (only an infinite wait is tightened and restored).
- **v1.2.12** — sql-safety-and-tuning v1.2.9: valid T-SQL template, equivalence proven by full both-directions comparison, MySQL upsert has no conflict target.
- **v1.2.11** — sql-safety-and-tuning v1.2.8: approved server/database identity frozen in Phase A and revalidated at the start of every Phase B batch; a context change or reconnect aborts.
- **v1.2.10** — sql-safety-and-tuning v1.2.7: transaction-state guard (`@@TRANCOUNT` + implicit transactions) repeated at the start of every Phase B batch, before session settings or `BEGIN TRAN`.
- **v1.2.9** — sql-safety-and-tuning synced to v1.2.6 (MySQL upsert affected-rows counts spelled out).
- **v1.2.8** — sql-safety-and-tuning pin bumped to v1.2.4 (RAISERROR + RETURN refusal).
- **v1.2.7** — sql-safety-and-tuning pin bumped to v1.2.3 (temp-table form, frozen-set sample, caller-transaction rejection, SET LOCAL, links, lock-timeout scope, EF interceptors, conditional tracing).
- **v1.2.6** — sql-safety-and-tuning pin updated to v1.2.2 (abort on re-validation error; restore session settings on every exit).
- **v1.2.5** — slimmed EN/PT READMEs (~150 lines), badges kept, detailed benchmarks moved to [benchmark/README.md](benchmark/README.md), sql-safety-and-tuning pin updated to v1.2.1.
- **v1.2.4** — previous package release.
- **v1.2.3** — plugin metadata alignment.

Curated and maintained by **Gustavo Lima** ([@gustavolima007](https://github.com/gustavolima007)). Skill authors are credited in the table above; each skill keeps its own license.

## Acknowledgments

- [sickn33](https://github.com/sickn33) and [agentic-awesome-skills](https://github.com/sickn33/agentic-awesome-skills) — for integrating `sql-safety-and-tuning` into the collection.
- [Ponytail](https://github.com/DietrichGebert/ponytail) by [Dietrich Gebert](https://github.com/DietrichGebert) — the simple-first influence behind this pipeline's code step.

## License

MIT for this package — see [LICENSE](LICENSE). Third-party skills keep their original licenses.
