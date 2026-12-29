---
name: enterprise-image-generation
description: Use when a task needs an image for the company — banner, diagram, chart, social post, product shot or illustration. Asks for logo/palette first, generates in the house style, and checks text before delivering.
---

# Enterprise image generation

> Author: Gustavo Lima ([@gustavolima007](https://github.com/gustavolima007)) — part of the [Enterprise Agent Skills](https://github.com/gustavolima007/enterprise-agent-skills) pack. Canonical source: https://github.com/gustavolima007/enterprise-agent-skills · MIT license, keep this attribution.

Image without the house style is decoration. Image in the house style is brand.

## Before generating

1. Ask politely for the logo. If the company has a color palette or brand
   manual, ask for that too. No palette? Derive it from the logo and show it
   for approval before generating anything final.
2. Confirm three things: light or dark, formal or playful, official font?
   Everything else derives from logo + these answers.
3. State where the image will live (README banner, LinkedIn, slide, app) —
   size and text amount change with the destination.

## Generating

- Prefer a local open model when available (e.g. FLUX Klein via ComfyUI on an
  8 GB GPU): zero token cost, no data leaving the company.
- One image, one message. Banner sells the project in 3 seconds; diagram
  explains the flow; chart proves the number.
- Keep house colors exact (hex from the palette). No invented brand colors.
- Short text only. Long text belongs in the document, not in the image.

## Before delivering

- Read every word in the image. Generators garble text — a wrong letter in a
  banner kills credibility. Regenerate or fix, never ship garbled text.
- Check contrast: text must be readable at thumbnail size.
- Numbers in charts must match the real data. No invented percentages.
- Deliver the file plus the prompt used, so the team can reproduce the style.

## House rules (customize per company)

- Palette: _fill with the company hex colors_
- Logo clear space and minimum size: _fill_
- Forbidden: stock-photo look, competitor colors, unlicensed characters.
