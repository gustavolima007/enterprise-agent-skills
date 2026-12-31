# Pre-submission checklist

Run this checklist before delivering any change for review or merge. Every item is either checked, marked not applicable with a reason, or listed as pending — never silently skipped.

## Requirement and scope

- [ ] The change solves the confirmed requirement, not an assumed one; ambiguous scope was clarified or is flagged as an assumption.
- [ ] Nothing outside the agreed scope was changed; extra findings are reported, not fixed silently.
- [ ] Existing behavior that must not change is identified and preserved.

## Code and diff

- [ ] The simplest solution that works was chosen; no speculative abstraction, dead code, or commented-out blocks.
- [ ] The diff was read end to end by its author: every hunk is intentional, formatting matches the surrounding code, and no debug or temporary code remains.
- [ ] Names, error handling, and logging follow the conventions already in the codebase.
- [ ] No secret, credential, or personal data appears in code, comments, or commit messages.

## Screen or image work (when applicable)

- [ ] The rendered result was compared against the approved pattern using `visual-pattern-check.md` in this folder.
- [ ] Layout, spacing, typography, and states (empty, loading, error) match the pattern or the deviation is explained.

## Database syntax and safety (when SQL or PL/SQL is involved)

- [ ] Syntax was verified against the target environment before proposing the statement — not from memory: column names and types, real object signatures, object validity, and remote dependencies were confirmed in the target database.
- [ ] Every `UPDATE`/`DELETE` has a `WHERE`; a statement without one is not run and not proposed as runnable.
- [ ] Affected-row count was checked with the same predicate, with a sample of the affected rows and the expected result stated before execution.
- [ ] Ambiguous scope (which rows, which environment, which period) stops the work until clarified.
- [ ] Tuning claims show the same result set before and after; performance numbers are classified as measured, estimated, or pending.
- [ ] Destructive or hard-to-reverse operations have explicit human approval and a stated rollback path.

## Review and testing

- [ ] Tests covering the change were run and pass; failures unrelated to the change are identified as such.
- [ ] Edge cases from the requirement (empty, boundary, invalid input) were exercised or are listed as untested.
- [ ] The change was reviewed as a whole, not only file by file.

## Delivery

- [ ] The summary states what is real, what is simulated, and what is still pending.
- [ ] Any rework is classified (requirement change, defect, or misunderstanding) so the cause is visible.
- [ ] Merge and production execution stay with the human owner; the agent delivers for review.
