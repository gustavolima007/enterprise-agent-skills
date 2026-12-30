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
