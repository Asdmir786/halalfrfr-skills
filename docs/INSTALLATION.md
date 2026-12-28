# Installation

HalalFrFr Skills contains 47 HalalFrFr-owned skills, 8 official GSAP companions, and 21 pinned upstream/companion skills, for **76 skills** in total.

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
4. Pushes the validated changes directly to `main`
5. Writes a job summary with the commit and changed files

The updater runs `pwsh ./scripts/check.ps1` before publishing. Its `GITHUB_TOKEN` push does not trigger a separate validation run. If `main` advances during the update, the push fails and a fresh run can validate against the new commit. Review changes to upstream instructions, scripts, hooks, runtime commands, downloads, and provenance before refreshing a local installation. [GitHub token workflow behavior](https://docs.github.com/en/actions/concepts/security/github_token#when-github_token-triggers-workflow-runs)

The design reference, SEO, and marketing companions use manually reviewed source snapshots with their pins in `config/upstream-skills.json`. Live Ryze data uses a separate connector and account.

GSAP remains pinned in `config/upstream-gsap.json` and is refreshed with the same manual provenance process as before unless you extend the updater to cover it.

Manual upstream sync locally:

    pwsh ./scripts/sync-upstream-skills.ps1 -CheckOnly
    pwsh ./scripts/sync-upstream-skills.ps1 -Update
    pwsh ./scripts/check.ps1

### Refresh the two Anthropic packages

The scheduled updater tracks the last commit that changed each Anthropic package directory. You can run the same check locally:

    pwsh ./scripts/sync-upstream-skills.ps1 -CheckOnly -Only anthropic-frontend-design,code-simplifier
    pwsh ./scripts/sync-upstream-skills.ps1 -Update -Only anthropic-frontend-design,code-simplifier
    pwsh ./scripts/check.ps1

The sync refreshes the official frontend skill and the Code Simplifier plugin snapshot inside its references. The publish workflow rejects edits to `skills/creative-direction/` or the Code Simplifier adapter during an upstream refresh. Edit those HalalFrFr files as regular repository changes.

### Windows background updates

From a checkout of this repository, run these commands with Git for Windows, PowerShell 7, and Windows Script Host available. If the global copy is already installed, run only the second command.

    pwsh ./scripts/setup.ps1
    pwsh ./scripts/windows/auto-update.ps1

GitHub Actions publishes validated changes to this repository. The Windows task downloads those published snapshots and refreshes the current user's managed skills in `~/.agents/skills`. It checks now, at sign-in, and every 15 minutes while the user is signed in. Unchanged checks stay in the background. When skills change, a Command Prompt lists the added, updated, and removed skills. The initial check can refresh the installation once to record its GitHub revision.

The task uses the current Windows account. Rerun the installer to update the scheduler itself. See `%LOCALAPPDATA%\HalalFrFrSkillsUpdater\update.log` for checks and errors, and `last-update.txt` in the same directory for the latest change report.

To stop background updates, run:

    pwsh ./scripts/windows/auto-update.ps1 -Remove

This unregisters the task and keeps the installed skills and logs.

## Uninstall

    pwsh ./scripts/uninstall.ps1 -Target AgentsUser

Only skills recorded in the unified HalalFrFr installation manifest are removed.
