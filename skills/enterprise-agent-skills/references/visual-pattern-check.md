# Visual pattern check

When a screen has to look like the other screens of the same app. This file
ships inside the `enterprise-agent-skills` skill (`references/`), so it is
available wherever the skill is installed.

## 1. At the request

- [ ] Search for a similar existing screen **before editing** and record it as
      the reference (route or file path). A screen without a named reference
      is a screen that will be reworked.
- [ ] Inventory the components and tokens that screen uses and reuse them. A
      new component needs a reason the existing ones cannot cover.
- [ ] Identify the reference screen: the existing screen closest to the one
      being built/changed (same flow, same kind of data).
- [ ] Open it at desktop width and at phone width. Note its components:
      header, filter bar, table/grid, selector, buttons, pagination.
- [ ] If there is no reference screen, say so explicitly — then the design
      system defaults apply, and that is a decision, not an accident.

## 2. In the code

- [ ] Reuse the reference screen's components (table, filters, pagination,
      cards, buttons). A hand-rolled table where a component exists is the
      usual cause of "looks different on my screen".
- [ ] Selectors/menus use the design system's component, not the browser's
      native menu where the system has its own (native menus ignore the app's
      theme and break visual parity). Check the reference screen first.
- [ ] Tables scroll horizontally **inside their container** — never the page,
      never a silently cut-off column. Test an intermediate width too
      (half-screen / split window, ~900px), not only full desktop and phone.
- [ ] Spacing, typography, and colors come from the same tokens as the
      reference; no one-off values.

## 3. Before delivering

- [ ] Side-by-side: reference screen and yours, same width, desktop.
- [ ] Side-by-side at phone width: nothing overflows, table scrolls inside
      its container, actions reachable.
- [ ] Open the controls — menus, selects, date pickers, modals, tooltips — on
      desktop **and** phone: no viewport overflow, nothing hidden behind other
      elements, nothing untappable. Keyboard: tab order reaches every control
      and focus is visible.
- [ ] Exercise the main interaction (filter, sort, paginate, submit) at both
      widths, validating each action through to its result — not only that
      the screen loads. Navigate away and back: filters/state and the result
      are what the user expects on return. Console clean.
- [ ] Record in the delivery note: reference screen used, widths checked.

## 4. When the pattern does not exist yet

Extensions and proofs of concept are where pattern debt is born: the POC
invents its own look, ships, and becomes the reference nobody chose. If a POC
or extension screen will be seen by users, run this same check with the host
app's closest screen as reference — or label it clearly as a throwaway in the
delivery note.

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
