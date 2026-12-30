# Contributing
## Versioning and releases (Gustavo's rule)
- **Versions and releases are always in English.** Tag names, release titles and release notes must be written in English, even when the change was discussed in Portuguese.
- **Every approved and merged pull request or issue generates a new patch version** (for example, `v1.0.1` after `v1.0.0`), published as a GitHub Release in English.
- Do not batch merged work into a later release: merge, bump the patch version, update the version references in `README.md` and `README.pt-BR.md`, and publish the English release.
- Only the maintainer may approve a minor or major bump instead of a patch bump; the English-release rule still applies.
## Pinned upstream skills
- `install.sh` and `install.ps1` install **pinned** upstream versions only: `owner/repo@<tag>` or `owner/repo@<full-commit-SHA>` when upstream has no tag. Never install unpinned "latest".
- Before changing a pin, verify upstream: the repository, the tag/commit exists, and the skill name in the `SKILL.md` frontmatter at that exact ref (folder name and skill name can differ, e.g. `Leonxlnx/taste-skill` ships `design-taste-frontend`).
- Keep the pin table in `README.md` and `README.pt-BR.md` in sync with both installers in the same change.
## Pull requests
- Keep `README.md` (English) and `README.pt-BR.md` (Portuguese) in sync.
- Describe what was verified (upstream refs, skill names, installer syntax) in the pull request.
