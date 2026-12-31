---
name: enterprise-agent-skills
description: Umbrella skill for the enterprise pipeline — grill-me/grilling opens and picks which skills enter, ponytail keeps it simple, design/image/database skills only when the context asks, code review closes. Start and end never get skipped; token-diet always on.
---

# Enterprise Agent Skills (umbrella)

> Author: gustavolima007. License: MIT. Canonical repo: https://github.com/gustavolima007/enterprise-agent-skills

This is the umbrella skill of the package: it does not replace the other skills, it runs them as a pipeline, each one stepping in at its own moment. The rule that ties it all together: small task, clear limit, human review. The agent writes, a human reviews the diff, and the merge is always a human decision.

## The pipeline

1. **Open with `grill-me` / `grilling` — never skip the start.** Lock down the requirement before any code: what is being asked, acceptance criteria, limits and what is out of scope. This opening step decides which of the skills below enter this request; the rest stay out.
2. **`ponytail` for the solution.** Simplest solution that works, reuse what exists, no overengineering, diff no bigger than the issue.
3. **Only if there is a screen: `impeccable` + taste (`design-taste-frontend`).** Design and art direction so the result does not look like a generic AI page. When changing an existing screen, also run the visual pattern check in [references/visual-pattern-check.md](references/visual-pattern-check.md) (installed with this skill) first — before editing, search for a similar screen, record it as the reference, and inventory the components/tokens to reuse: name the reference screen, reuse its components and variants, and compare the result side by side with it. For an extension or a standalone POC in an existing product, first classify it — extension, redesign, or new interface — and follow section 4 of that checklist: start from a representative screen, reuse its components, tokens, spacing, and states (reproduce them inside the artifact when it is standalone), implement directly once the reference is settled, and before delivery exercise one main interaction in the browser at desktop and phone widths, with controls open (menus, selects, modals, tooltips) on desktop and phone, at an intermediate width (tables scroll inside their container, never the page), and going there and back to the result. Check the data against its source: origin, duplicates, and total + sample versus the source. Record the reference screen and the states checked.
4. **Only if an image is needed: `imagegen` (Firzus).** Images on brand: ask for logo/palette/brand book when missing, and check every letter of generated text. There is no home-grown image skill in this package; image generation is the skill by Firzus.
5. **Only if it touches a database: `sql-safety-and-tuning`.** No `WHERE`, it does not run; before writing, count the rows with the same predicate, look at a sample and declare the expected result. Ambiguous scope stops the write: ask first, even under pressure. Verify the target environment before proposing SQL/PL/SQL (columns/types, real signatures, object validity, remote dependencies) and, for anything slow, trace performance browser to source before tuning — both steps live in that skill.
6. **Close with `code-review-and-quality` — never skip the end.** Structured review and testing before the merge: correctness, readability, bugs and regressions. A diff bigger than the issue goes back. Validate each action through to its result (not just that the screen loads), separating what was simulated from what was checked in homologation. Final performance check: trace browser to source, filters/pagination/cache/export, numbers classified as limit/estimate/measurement, tuning only with equal results (see `sql-safety-and-tuning`). Deliver separating real / simulated / pending, and classify any rework as agent failure, requested correction, or new requirement.

## Always on

- **`token-diet` stays on the whole time**, in every step above: say it once, do not repeat context, keep answers as short as the task allows.
- **Start and end never get skipped.** `grill-me`/`grilling` opens every request and `code-review-and-quality` closes it, however small. The middle steps (screen, image, database) only enter when the context asks for them, as decided at the opening.
- **Before delivering, run the pre-submission checklist** in `references/pre-submission-checklist.md`: requirement and scope, code and diff, screen or image work, database syntax and safety, review and testing, and delivery. Every item is checked, marked not applicable with a reason, or listed as pending.
