# Visual pattern check — before delivering any screen

Enterprise apps already have a pattern: the other screens. A new or changed
screen must look like it belongs to the same app, on desktop and on a phone.
This file ships inside the `enterprise-agent-skills` skill (`references/`), so
it is available wherever the skill is installed.

## 1. At the request

- [ ] Search for a similar existing screen (same kind of listing/form/detail)
      **before editing** and record it as the reference (route or file path).
      None found? Say so explicitly — do not invent a pattern silently.
- [ ] Inventory the components and tokens that screen uses (table, filters,
      pagination, buttons, spacing, typography) and reuse them. A new
      component needs a reason the existing ones cannot cover.
- [ ] Reproduce the request on a desktop-width window AND a phone-width
      window. Note what actually breaks, not what you assume.
- [ ] If the pattern is ambiguous (two siblings look different), ask which one
      is the reference instead of picking silently.

## 2. In the code

- [ ] Reuse the reference screen's components (table, filters, pagination,
      cards, buttons). A hand-rolled table where a component exists is the
      usual cause of "looks different on my screen".
- [ ] Tables scroll horizontally **inside their container** — never the page,
      never a silently cut-off column. Test an intermediate width too
      (half-screen / split window, ~900px), not only full desktop and phone.
- [ ] Long content (names, descriptions, codes) tested with realistic worst
      case, not just short seed data.
- [ ] Selectors/menus use the design system's component, not the browser's
      native menu where the system has its own (native menus ignore the app's
      theme and break visual parity). Check the reference screen first.
- [ ] Loading, empty, error and no-permission states exist and match the
      reference's treatment.

## 3. Before delivering

- [ ] Side-by-side: open the reference screen and the changed screen at the
      same widths — desktop and phone — and compare headers, spacing, type,
      buttons, table density and alignment (numbers right, text left).
- [ ] There and back: navigate away and return; filters/state and the result
      are what the user expects on return.
- [ ] Open the controls — menus, selects, date pickers, modals, tooltips — on
      desktop **and** phone: no viewport overflow, nothing hidden behind other
      elements, nothing untappable. Keyboard: tab order reaches every control
      and focus is visible.
- [ ] Exercise the main interaction (filter, sort, paginate, submit) at both
      widths, validating each action through to its result — not only that
      the screen loads. Console clean.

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
