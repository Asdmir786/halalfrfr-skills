# HalalFrFr Skills

**Systematic foundation. Expressive surface. Coherent full stack.**

HalalFrFr Skills is a modular Agent Skills system for building and improving production web applications with AI coding agents.

The unified package contains **77 skills**:

- 21 HalalFrFr frontend design and engineering skills
- 27 HalalFrFr full-stack skills covering product, architecture, backend, data, contracts, QA and freelance outreach
- 8 unmodified official GSAP skills, with upstream provenance and license
- 21 companion skills, including the VoltAgent design collection and five SEO and marketing packs

The system supports both new applications and existing codebases.

For substantial work, the intended operating model is:

Use `software-change-planning` to inspect the project, resolve material decisions, plan and verify work inside the authorized scope.

For clear, local work, use the direct specialist. Use `frontend-master` for ambiguous UI work and `database-master` for ambiguous database work.

## What it is designed for

- premium landing pages
- SaaS and dashboard products
- existing-product redesigns
- ground-up frontend rebuilds
- full-stack features
- PRD-driven applications
- backend architecture
- API and frontend-backend consistency
- auth and authorization
- data architecture
- responsive UI
- motion and 3D when justified
- accessibility and performance
- cross-layer QA
- guided engineering explanations when requested

## Framework strategy

Detect the project's framework, engine, tools and infrastructure from evidence. Use technology-specific specialists for their applicable stack. PostgreSQL receives dedicated schema and operations coverage. MySQL, MariaDB, SQLite and other engines use the neutral database route.

## Skills

### Full-stack core

- `software-change-planning`
- `fullstack-master` and `halalfrfr-master` are compatibility entrypoints.
- `product-specification`
- `solution-architecture`

### Contracts and product boundaries

- `fullstack-contracts`
- `auth-and-authorization`
- `validation-and-errors`

### Backend and data

- `backend-architecture`
- `data-architecture`
- `database-master`
- `postgres-operations`
- `framework-integration`

### Full-stack QA

- `fullstack-qa`

### Product direction

- `fullstack-architecture`
- `project-intake-and-docs`
- `refactor-existing-codebase`

### Platform skills

- `api-contracts`
- `auth-authorization-tenancy`
- `backend-laravel`
- `backend-nestjs`
- `postgres-data-modeling`
- `dependency-freshness`
- `observability-operations`
- `application-security`
- `testing-release-quality`

### Frontend core

- `frontend-master`
- `frontend-resource-intelligence`

### Creative direction

- `frontend-design` for visual concepts, from Anthropic
- `creative-direction` for project constraints and implementation handoff
- `design-system-web`
- `asset-direction`
- `interface-polish`

### Frontend engineering

- `frontend-architecture`
- `frontend-ui-engineering`
- `responsive-composition`
- `shadcn-integration`
- `frontend-performance`
- `frontend-accessibility`

### Frontend specialists

- `visual-reference-to-code`
- `extract-design-system`
- `redesign-existing-projects`
- `advanced-motion`
- `web-3d`
- `saas-dashboard-ux`
- `product-copy-quality`

### Visual QA

- `visual-qa`
- `ai-slop-guard`

### Official GSAP companions

- `gsap-core`
- `gsap-timeline`
- `gsap-scrolltrigger`
- `gsap-plugins`
- `gsap-utils`
- `gsap-react`
- `gsap-performance`
- `gsap-frameworks`

These complement `advanced-motion`: use HalalFrFr for choreography and medium selection, then load the relevant GSAP skill for API details. For complete video composition, preview, audio, captions, and export, use separately installed Remotion skills when available. GSAP skills do not provide a video renderer.

Source: [GreenSock's official GSAP skills](https://github.com/greensock/gsap-skills). The pinned revision and content hashes are recorded in `config/upstream-gsap.json`; see `third-party/gsap-skills/NOTICE.md`.

### Upstream companions

- `impeccable` (engine binaries are not committed; run `npx impeccable update` after install)
- `prisma-cli`, `prisma-client-api`, `prisma-orm-setup`, `prisma-database-setup`
- `vercel-react-best-practices`, `vercel-composition-patterns`, `web-design-guidelines`, `writing-guidelines`
- `shadcn`
- `code-simplifier` uses the bundled Anthropic Code Simplifier plugin through a separate Codex entrypoint
- Seeded helpers: `security-review`, `skill-scanner`, `find-bugs`

### Design reference companion

- [`awesome-design-md`](skills/awesome-design-md/SKILL.md) bundles all 134 VoltAgent design references for offline use. Use it when a brief asks for a named brand reference or design inspiration.

### Freelance outreach

Use [freelance-outreach](skills/freelance-outreach/SKILL.md) to draft or review an individual website repair enquiry. It bundles [17 writing and sales workflows](skills/freelance-outreach/references/index.md) and a [Gong research note](skills/freelance-outreach/references/gong.md). Drafting and critique work offline. The pack does not include Clay tools or a sending service.

### SEO and marketing companions

- `marketing-skills` for site architecture, schema, and marketing workflows
- `claude-seo` for technical, local, ecommerce, and migration audits
- `geo-seo-claude` for AI search readiness audits
- `openaeo` for measuring AI mentions, citations, and recommendations
- `ryze-open-seo` for SEO data and exports, with optional live data through Ryze

These Codex adapters include 116 upstream workflow definitions at pinned revisions.

Pins and fingerprints live in `config/upstream-skills.json`. Notices and licenses live under `third-party/<source>/`.

A scheduled GitHub Action (`.github/workflows/update-upstream-skills.yml`) checks tracked sources and pushes validated changes directly to `main`. It tracks the two Anthropic package directories independently. The design reference, SEO, and marketing snapshots are reviewed manually. Refresh local installs with `git pull --ff-only` and `pwsh ./scripts/setup.ps1`.

## Installation

Clone:

    git clone https://github.com/Asdmir786/halalfrfr-skills.git
    cd halalfrfr-skills

Recommended global installation:

    pwsh ./scripts/setup.ps1

The default installs all 77 skills into:

`~/.agents/skills`

On Windows, enable optional background updates after setup with `pwsh ./scripts/windows/auto-update.ps1`. It checks GitHub at sign-in and every 15 minutes while you are signed in. See the [Windows scheduler setup](docs/INSTALLATION.md#windows-background-updates).

For explicit installation targets:

    pwsh ./scripts/install.ps1 -Target AgentsUser -Mode Copy

Project-only:

    pwsh ./scripts/install.ps1 -Target AgentsProject -ProjectPath "C:\path\to\project"

Cursor-specific targets remain available through `install.ps1`.

## Existing skills

The installer manages only HalalFrFr skill names recorded by its manifest.

Unrelated skills are preserved.

Unmanaged same-name collisions are blocked unless `-Force` is explicitly supplied.

## Resource intelligence

The frontend resource-intelligence layer contains the curated implementation, UX, motion, component, 3D, design, and QA resource catalog used by the frontend specialists.

Resources inform decisions; they are not blindly injected into every task.

## Documentation

See:

- [Generated skill registry](docs/SKILL-REGISTRY.md)
- `docs/ARCHITECTURE.md`
- `docs/INSTALLATION.md`
- `docs/RESOURCE_POLICY.md`
- `docs/fullstack/FULLSTACK_BLUEPRINT.md`
- `docs/fullstack/APPROVAL_PROTOCOL.md`
- `docs/fullstack/DOCUMENTATION_STANDARD.md`
- `docs/fullstack/FRAMEWORK_STRATEGY.md`

## Development

Synchronize generated files:

    pwsh ./scripts/sync-all.ps1

Run the complete repository checks:

    pwsh ./scripts/check.ps1

## License

MIT. See `LICENSE` and `NOTICE.md`. The official GSAP skills retain GreenSock's MIT license in `third-party/gsap-skills/LICENSE`.
