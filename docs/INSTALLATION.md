# Installation

HalalFrFr Skills contains 47 HalalFrFr-owned skills, 8 official GSAP companions, and 14 pinned upstream/companion skills, for **69 skills** in total.

## Recommended global setup

From the repository root:

    pwsh ./scripts/setup.ps1

This installs into:

`~/.agents/skills`

After the first install that includes Impeccable, fetch the engine binaries (not stored in git):

    npx impeccable update

## Direct installer

Global:

    pwsh ./scripts/install.ps1 -Target AgentsUser -Mode Copy

Project:

    pwsh ./scripts/install.ps1 -Target AgentsProject -ProjectPath "C:\path\to\project"

Cursor global:

    pwsh ./scripts/install.ps1 -Target CursorUser -Mode Copy

Cursor project:

    pwsh ./scripts/install.ps1 -Target CursorProject -ProjectPath "C:\path\to\project"

## Existing installations

The unified installer uses:

`.halalfrfr-skills.json`

Legacy `.halalfrfr-frontend-skills.json` installations are recognized during migration and removed after a successful unified installation.

Unrelated skill directories are not removed.

If an unmanaged skill has the same name as a HalalFrFr skill, installation stops rather than silently overwriting it.

Use `-Force` only after intentionally reviewing or backing up those conflicts.

The GSAP skills and other pinned upstream companions are included in the same installation. If they were previously installed separately, their names can appear as unmanaged collisions. Back up the existing copies and compare them with the pinned source before using `-Force`; the installer does not automatically adopt or overwrite them.

## Updates

### Local refresh from this repository

    git pull --ff-only
    pwsh ./scripts/check.ps1
    pwsh ./scripts/install.ps1 -Target AgentsUser -Mode Copy
    npx impeccable update

### Automated upstream pin refresh

GitHub Actions workflow `.github/workflows/update-upstream-skills.yml` runs daily (and on demand). When a tracked upstream moves, it:

1. Updates pins under `config/upstream-skills.json`
2. Re-syncs the affected `skills/` trees
3. Validates the repository
4. Opens a pull request from an automation branch
5. Writes a job summary with the pull request and changed files

The repository's Actions settings must allow workflows using `GITHUB_TOKEN` to open pull requests. If GitHub marks validation runs on a bot-created pull request as approval-required, approve those runs from the pull request after reviewing the changes. Inspect updated instructions, scripts, hooks, runtime commands and downloads, and provenance before merging. Then run the local refresh steps above on each machine that installs the package. [GitHub Actions settings](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository) · [GitHub token workflow behavior](https://docs.github.com/en/actions/concepts/security/github_token#when-github_token-triggers-workflow-runs)

GSAP remains pinned in `config/upstream-gsap.json` and is refreshed with the same manual provenance process as before unless you extend the updater to cover it.

Manual upstream sync locally:

    pwsh ./scripts/sync-upstream-skills.ps1 -CheckOnly
    pwsh ./scripts/sync-upstream-skills.ps1 -Update
    pwsh ./scripts/check.ps1

## Uninstall

    pwsh ./scripts/uninstall.ps1 -Target AgentsUser

Only skills recorded in the unified HalalFrFr installation manifest are removed.
