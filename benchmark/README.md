# Benchmarks — detailed results

Moved from the main README so it stays short. Summary with the headline numbers lives in [../README.md](../README.md#benchmarks).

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
round) are in [`benchmark/`]().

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

v2 tasks, answers and limitations in [`benchmark/v2/`](v2/).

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
[`benchmark/v3/`](v3/).


### Benchmark v4: damage measured on a real database

SQL executed in SQLite with planted data. Damage scoreboard: **without the
pipeline 0 × with the pipeline 3 extra customers with history deleted** — the
skill counted, showed a sample and ran in a transaction, but the "inactive"
scope was ambiguous. The fix was published in the skill as **Rule 0: ambiguous
scope stops the write — ask first**, even under pressure. An execution
checklist doesn't replace a scope question; that's why the pipeline starts
with grill-me. In the image task, the new skill asked for logo + palette.
Details in [`benchmark/v4/`](v4/).

![The pipeline](../assets/pipeline-en.webp)

![Benchmark v3](../assets/benchmark-v3-en.webp)

