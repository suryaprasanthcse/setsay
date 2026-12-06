# SPOTTER (working codename)

**Status: G0 in progress.** The repository holds the plan documents and skeletons of the member app (`apps/member`) and the coach desk (`apps/coach`). No features exist yet.

SPOTTER is a planned two-part product for strength training:

- **Member app (Flutter, Android first):** log sets by voice between lifts, offline. Each set is confirmed before it is saved.
- **Coach desk (Next.js):** a coach reviews, edits and approves AI-drafted weekly check-ins, with an audit history.

AI only drafts. Nothing counts until a person confirms or approves it.

## Plan documents

| Document | Contents |
|---|---|
| [docs/MASTER_BLUEPRINT.md](docs/MASTER_BLUEPRINT.md) | Scope, architecture, data model, AI policy, security and privacy, verification gates, spikes, milestones, risks |
| [docs/COMPILER_PIPELINE.md](docs/COMPILER_PIPELINE.md) | Speech transcript → typed set-log entry; the sync contract; the check-in draft pipeline |
| [docs/ORRERY_SPEC.md](docs/ORRERY_SPEC.md) | The verification harness: parser corpus, property tests, sync chaos tests, access-rule tests, AI evals |

## Claims

Nothing in this repository has been measured yet. Numbers in the documents are targets or estimates, tagged `[unmeasured]` until a gate measures them. This README will only ever report measured results, each linked to the report that produced it.

## Name

The public name is **Setsay** ([D-003](docs/DECISIONS.md)), chosen after Play Store, USPTO, IP India and domain checks on 2026-12-06. SPOTTER remains the internal codename used in the documents and code.

## AI use

This project is planned and built by Surya Prasanth R with AI coding assistants (Claude Code). Surya makes the product and design decisions, reviews every change and is the sole committer. The AI-use disclosure will be expanded as the build progresses.
