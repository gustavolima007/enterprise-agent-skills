# Visual pattern check

When a screen has to look like the other screens of the same app. This file
ships inside the `enterprise-agent-skills` skill (`references/`), so it is
available wherever the skill is installed.

## 1. Before you start — name the reference

- [ ] Search for a similar existing screen **before editing** and record it as
      the reference (route or file path). A screen without a named reference
      is a screen that will be reworked.
- [ ] Inventory the components and tokens that screen uses and reuse them. A
      new component needs a reason the existing ones cannot cover.
- [ ] Pick the existing screen that plays the same role (list, form, detail,
      dashboard) in the same app, and write down which one it is.
- [ ] Note its components: table, filter bar, selector, pagination, buttons,
      spacing, typography.
- [ ] No sibling screen? Say so explicitly and use the app's shell/layout
      components; do not invent a pattern silently.

## 2. While you code — reuse, don't reinvent

- [ ] Same table component, same filter pattern, same pagination.
- [ ] Selector: use the project's selector component, never a native
      `<select>` whose menu the browser draws (it breaks the pattern and
      cannot be styled or tested like the rest).
- [ ] Headers, toolbars, and action placement in the same spots as the
      reference.
- [ ] Design tokens only — no hardcoded colors/spacing that drift from the
      reference.

## 3. Before delivering — side by side

- [ ] Reference screen and yours, side by side, desktop width: headers,
      spacing, table, filters, buttons match.
- [ ] Same at phone width: nothing overflows, table scrolls inside its
      container, actions reachable.
- [ ] Intermediate width (half-screen / split window, ~900px): the table
      scrolls horizontally inside its container — never the page, never a
      silently cut-off column.
- [ ] Open the controls — menus, selects, date pickers, modals, tooltips — on
      desktop **and** phone: no viewport overflow, nothing hidden behind other
      elements, nothing untappable. Keyboard: tab order reaches every control
      and focus is visible.
- [ ] Main interaction exercised at both widths (filter, sort, paginate,
      submit), validating each action through to its result — not only that
      the screen loads. Navigate away and back: filters/state and the result
      are what the user expects on return.
- [ ] Record in the delivery note: reference screen used, widths checked.

## 4. Extensions and proofs of concept

- [ ] A browser extension/POC that injects UI into the host app reuses the
      host's own components and tokens; a foreign-looking overlay is a
      pattern break even if it works.
- [ ] A POC that will become a screen is judged by this same checklist —
      "it's just a POC" is how pattern debt starts.

## 5. Data validation

- [ ] Origin: every number/row on screen traces to a known source (endpoint,
      query, file). Mock/seed data is labelled as such, never presented as real.
- [ ] Duplicates: check for duplicated rows/records (join fan-out, repeated
      keys) with realistic data volume.
- [ ] Total + sample versus the source: the displayed total and a spot-checked
      sample match the source of truth (database/report) for the same filters.
      A mismatch is a finding to report, not to round away.

## 6. Delivery note

Record the reference screen and the states checked, separating explicitly:

- **Real**: checked against the real application/data (say which environment).
- **Simulated**: mock data, stubs, or a local stand-in — and what that leaves
  unverified. Simulated is not homologation.
- **Pending**: what still needs checking, by whom, and what blocks it.

When rework happens, classify it so the loop improves: **agent failure**
(the check above was skipped or done wrong), **requested correction** (the
reviewer changed a previous decision), or **new requirement** (scope that did
not exist before). Only the first kind should shrink over time.
