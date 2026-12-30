# Visual pattern check

When a screen has to look like another one, "follow the same pattern" is easy to say and easy to get subtly wrong: a slightly different color, buttons with different heights, a selector that opens the native menu instead of the app's. This checklist is how we avoid that. It covers three moments: pinning down the request, writing the code, and reviewing the result.

## 1. Before you start: name the reference

- [ ] Write down which screen is the reference. Not "the usual pattern" — an actual screen.
- [ ] List the elements that have to match it: header, buttons, selectors, modals, spacing, colors.
- [ ] If something is intentionally different, say so now, not in review.

## 2. While you code: reuse, don't reinvent

- [ ] Open the reference screen's code and find the component and visual variant it uses.
- [ ] Use that same component and variant. If you think you need a new one, first check whether the existing one already covers the case.
- [ ] If the screen has its own configuration for this — a theme value, a per-screen setting — check that value before hardcoding anything.

## 3. After you code: compare side by side

- [ ] Open both screens in the browser and compare the headers directly.
- [ ] Open every modal and selector you touched and check they look and behave like the reference's.
- [ ] Check alignment and button heights, keyboard focus, and how it fits on a phone-sized screen.

If something doesn't match, fix it before calling the work done. "Close enough" is how the drift starts.

## 4. Extensions and standalone POCs in an existing product

Classify the work before designing anything:

- **Extension** — a new screen or feature inside an existing product. It inherits the product's patterns; it is not a chance to invent a new look.
- **Redesign** — changing the look or behaviour of an existing screen. The reference is the approved direction, and every deliberate departure from the current screen is named up front.
- **New interface** — no existing product pattern to inherit. The design skills lead, and the reference is whatever direction was agreed for the new surface.

For an extension or a standalone POC:

- [ ] Start from a representative screen of the product — one that already shows the header, controls, and states the new work needs — and name it as the reference (section 1).
- [ ] Reuse that screen's components, tokens, spacing, and states. When the product code is available, copy from the code, not from memory or a screenshot alone.
- [ ] A standalone POC (for example, a single HTML file) cannot import the app's components, so reproduce the patterns inside the artifact itself: the same tokens, spacing, and selector/option/loading states, taken from the reference screen.
- [ ] Once the classification and reference are settled, implement directly. Ask only about a decision that would change the result — scope, reference, or behaviour — not about pattern choices the reference already answers.
- [ ] Before delivery, open the result in the browser and exercise at least one main interaction at desktop and phone widths: open the selector, choose an option, watch the loading or selected state, and compare against the reference.
- [ ] In the delivery note, record the reference screen and the states you checked. If a state could not be checked, say so instead of implying it was.

