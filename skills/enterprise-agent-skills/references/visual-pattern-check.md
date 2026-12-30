# Visual pattern check

Run this before delivering any screen change. It exists because visual rework
("the table overflows on my screen", "this doesn't look like the other screens")
is the most common kind of rework in enterprise front-ends, and almost all of
it is preventable by comparing against what already exists. This file ships
inside the `enterprise-agent-skills` skill (`references/`), so it is available
wherever the skill is installed.

## 1. Reference screen first

- [ ] Before editing, search for a similar existing screen (same kind of
      listing/form/detail) and record it as the reference (route or file path)
      in the delivery note. No reference found? Say so explicitly — do not
      invent a pattern silently.
- [ ] Inventory the components and tokens that screen uses (table, filters,
      pagination, buttons, spacing, typography) and reuse them. A new
      component needs a reason the existing ones cannot cover.
- [ ] Header, filters, actions, table and footer follow the reference's
      structure and order, unless the task explicitly changes them.

## 2. Table behavior

- [ ] At desktop width, columns match the reference: same density, alignment
      (numbers right, text left), truncation with tooltip where the reference
      truncates.
- [ ] At an intermediate width (half-screen / split window, ~900px), the table
      scrolls horizontally **inside its container** — the page itself never
      scrolls sideways, and no column is silently cut off.
- [ ] On phone width, the table follows whatever the reference does (scroll,
      cards, or priority columns) — not a new invention.
- [ ] Long content (names, descriptions, codes) tested with realistic worst
      case, not just short seed data.

## 3. States and controls

- [ ] Loading, empty, error and no-permission states exist and match the
      reference's treatment.
- [ ] Filters, sorting and pagination actually work — click them, don't just
      render them. Validate each action through to its result, not only that
      the screen loads.
- [ ] Open the controls — menus, selects, date pickers, modals, tooltips — on
      desktop **and** phone: they must not overflow the viewport, hide behind
      other elements, or become untappable.
- [ ] Side-by-side, there and back: compare the changed screen with the
      reference on desktop and phone, navigate away and return, and confirm
      the result (filters/state) is what the user expects on return.
- [ ] Keyboard: tab order reaches every control; focus is visible.

## 4. When there is no sibling screen

A genuinely new kind of screen still follows the design system's tokens
(spacing scale, colors, type ramp) and the app shell's layout. State in the
delivery note that no reference existed and which tokens/components were used,
so the next screen can use this one as its reference.

## 5. Data validation

- [ ] Origin: every number/row on screen traces to a known source (endpoint,
      query, file). Mock/seed data is labelled as such, never presented as real.
- [ ] Duplicates: check for duplicated rows/records (join fan-out, repeated
      keys) with realistic data volume.
- [ ] Total + sample versus the source: the displayed total and a spot-checked
      sample match the source of truth (database/report) for the same filters.
      A mismatch is a finding to report, not to round away.

## 6. Delivery note

Separate, explicitly:

- **Real**: checked against the real application/data (say which environment).
- **Simulated**: mock data, stubs, or a local stand-in — and what that leaves
  unverified. Simulated is not homologation.
- **Pending**: what still needs checking, by whom, and what blocks it.

When rework happens, classify it so the loop improves: **agent failure**
(the check above was skipped or done wrong), **requested correction** (the
reviewer changed a previous decision), or **new requirement** (scope that did
not exist before). Only the first kind should shrink over time.
