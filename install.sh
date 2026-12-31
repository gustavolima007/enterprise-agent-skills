#!/usr/bin/env bash
# enterprise-agent-skills v1.1.0 - install ALL curated skills at pinned versions.
# Pinned on purpose: every source is owner/repo@<tag-or-full-commit-SHA>.
# No unpinned "latest" installs. Update a pin only after verifying the new
# upstream tag/commit and the skill name in its SKILL.md frontmatter.
#
# Usage:
#   ./install.sh                 # global install (-g), non-interactive (-y)
#   ./install.sh -a claude-code  # extra args are passed to every `skills add`
# Requires: Node.js / npx on PATH.
set -uo pipefail

if ! command -v npx >/dev/null 2>&1; then
  echo "error: npx not found. Install Node.js first: https://nodejs.org" >&2
  exit 1
fi

# Format: "<owner/repo@pin> <skill-name>"
# Skill names verified in each upstream SKILL.md at the pinned ref.
# Note: Leonxlnx/taste-skill ships skill "design-taste-frontend";
# addyosmani/agent-skills ships "code-review-and-quality" (tag has no "v");
# VDADev2022/token-diet has no tag (MIT, Vijay Dixon), so it is pinned by full commit SHA.
SKILLS=(
  "gustavolima007/sql-safety-and-tuning@v1.2.11 sql-safety-and-tuning"
  "mattpocock/skills@v1.3.2 grill-me"
  "DietrichGebert/ponytail@v5.4.0 ponytail"
  "pbakaus/impeccable@skill-v4.13.22 impeccable"
  "Leonxlnx/taste-skill@v2.6.0 design-taste-frontend"
  "Firzus/agent-skills@v0.1.0-alpha.3 imagegen"
  "addyosmani/agent-skills@0.6.22 code-review-and-quality"
  "VDADev2022/token-diet@a9af451265f137057bb2cd20a5101bde2c5b2156 token-diet"
)

failures=()
for entry in "${SKILLS[@]}"; do
  source="${entry%% *}"
  skill="${entry##* }"
  echo "==> npx skills add ${source} --skill ${skill} -g -y $*"
  if ! npx -y skills add "${source}" --skill "${skill}" -g -y "$@"; then
    failures+=("${source} (${skill})")
  fi
done

if [ "${#failures[@]}" -ne 0 ]; then
  echo "" >&2
  echo "Failed to install ${#failures[@]} of ${#SKILLS[@]} skills:" >&2
  printf '  - %s\n' "${failures[@]}" >&2
  exit 1
fi

echo ""
echo "Done: all ${#SKILLS[@]} pinned skills installed."
echo "Verify with: npx skills list -g"
