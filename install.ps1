# enterprise-agent-skills v1.0.1 - install ALL curated skills at pinned versions.
# Pinned on purpose: every source is owner/repo@<tag-or-full-commit-SHA>.
# No unpinned "latest" installs. Update a pin only after verifying the new
# upstream tag/commit and the skill name in its SKILL.md frontmatter.
#
# Usage:
#   .\install.ps1                 # global install (-g), non-interactive (-y)
#   .\install.ps1 -a claude-code  # extra args are passed to every `skills add`
# Requires: Node.js / npx on PATH.
[CmdletBinding()]
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)
$ErrorActionPreference = 'Continue'
if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
    Write-Error 'npx not found. Install Node.js first: https://nodejs.org'
    exit 1
}
# Skill names verified in each upstream SKILL.md at the pinned ref.
# Note: Leonxlnx/taste-skill ships skill "design-taste-frontend";
# addyosmani/agent-skills ships "code-review-and-quality" (tag has no "v");
# Kulaxyz/token-diet has no tag, so it is pinned by full commit SHA.
$Skills = @(
    @{ Source = 'gustavolima007/sql-safety-and-tuning@v1.0.0'; Skill = 'sql-safety-and-tuning' }
    @{ Source = 'mattpocock/skills@v1.3.2'; Skill = 'grill-me' }
    @{ Source = 'DietrichGebert/ponytail@v5.4.0'; Skill = 'ponytail' }
    @{ Source = 'pbakaus/impeccable@skill-v4.13.22'; Skill = 'impeccable' }
    @{ Source = 'Leonxlnx/taste-skill@v2.6.0'; Skill = 'design-taste-frontend' }
    @{ Source = 'Firzus/agent-skills@v0.1.0-alpha.3'; Skill = 'imagegen' }
    @{ Source = 'addyosmani/agent-skills@0.6.22'; Skill = 'code-review-and-quality' }
    @{ Source = 'Kulaxyz/token-diet@69919f0abcc4665b2fd99e0c887396876f9fdc6b'; Skill = 'token-diet' }
)
$Failures = @()
foreach ($Entry in $Skills) {
    Write-Host "==> npx skills add $($Entry.Source) --skill $($Entry.Skill) -g -y $ExtraArgs"
    & npx -y skills add $Entry.Source --skill $Entry.Skill -g -y @ExtraArgs
    if ($LASTEXITCODE -ne 0) {
        $Failures += "$($Entry.Source) ($($Entry.Skill))"
    }
}
if ($Failures.Count -ne 0) {
    Write-Error "Failed to install $($Failures.Count) of $($Skills.Count) skills: $($Failures -join ', ')"
    exit 1
}
Write-Host ''
Write-Host "Done: all $($Skills.Count) pinned skills installed."
Write-Host 'Verify with: npx skills list -g'
