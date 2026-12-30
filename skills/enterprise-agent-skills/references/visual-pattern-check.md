# Visual pattern check

Use before delivering any screen change. Goal: the new/changed screen looks
like it was always part of the app — same components, spacing, and behavior as
its sibling screens, on desktop and on a phone. This file ships inside the
`enterprise-agent-skills` skill (`references/`), so it is available wherever
the skill is installed.

## 1. Before you start — name the reference

- [ ] Search for a similar existing screen **before editing** and record it as
      the reference (route or file path). A screen without a named reference
      is a screen that will be reworked.
- [ ] Inventory the components and tokens that screen uses (table, filters,
      pagination, buttons, spacing, typography) and reuse them. A new
      component needs a reason the existing ones cannot cover.
- [ ] List the components it uses: table, filter bar, pagination, cards,
      buttons, form fields, dialogs.
- [ ] Note its breakpoints: how it behaves desktop → tablet → phone.

## 2. While you code — reuse, don't reinvent

- [ ] Same table component as the reference (not a hand-rolled `<table>`).
- [ ] Same filter/pagination pattern; same button variants and labels style.
- [ ] Selectors use the project's select component — never the browser's
      native `<select>` menu if the reference uses a custom one.
- [ ] Spacing/typography from the design tokens, no magic numbers.
- [ ] Loading, empty, and error states exist and match the reference.

## 3. Before delivering — side-by-side

- [ ] Open reference and new screen side-by-side at desktop width: headers,
      spacing, column alignment, and actions match.
- [ ] Same comparison at phone width: no horizontal page scroll, table scrolls
      inside its container, actions reachable, text not truncated mid-word.
- [ ] Intermediate width (half-screen / split window, ~900px): the table
      scrolls horizontally inside its container — never the page, never a
      silently cut-off column.
- [ ] Open the controls — menus, selects, date pickers, modals, tooltips — on
      desktop **and** phone: no viewport overflow, nothing hidden behind other
      elements, nothing untappable. Keyboard: tab order reaches every control
      and focus is visible.
- [ ] Exercise the main interaction (filter, sort, paginate, submit) at both
      widths, validating each action through to its result — not only that
      the screen loads. Navigate away and back: filters/state and the result
      are what the user expects on return. Console clean.
- [ ] If anything differs from the reference on purpose, say so in the
      delivery note and why.

## 4. When there is no sibling screen

A genuinely new kind of screen still follows the design system's tokens
(spacing scale, colors, type ramp) and the app shell's layout. State in the
delivery note that no reference existed and which tokens/components were
used, so the next screen can use this one as its reference.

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
