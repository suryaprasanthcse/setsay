# The Orrery — SPOTTER's Verification Harness

*Specification of the checks that decide whether a SPOTTER release ships*

| Field | Value |
|---|---|
| Status | Planning notes, written 2026-12-06. No code exists. The commands below name checks the build will create. |
| Parent document | [MASTER_BLUEPRINT.md](MASTER_BLUEPRINT.md) |
| Companion | [COMPILER_PIPELINE.md](COMPILER_PIPELINE.md) — the pipeline and contracts these checks test |
| Gates served | G1–G12 (MASTER_BLUEPRINT.md §10). G0 is recorded by hand in `reports/g0/G0.md`. |

> **Evidence tags.** `[docs]` — stated in official documentation, read on 2026-12-06; every `[docs]` tag links to its page, and §19 lists them all. `[code]` — observed by reading source code. So far `[code]` items come from Surya's voice-agents repository (its Groq pacer and token ledger), read on 2026-12-06; the spikes and the build will add more. `[unmeasured]` — a target, estimate, hypothesis or behaviour not yet measured in this project. Untagged statements are design decisions of this project.

## Contents

1. Purpose and the orbits
2. Ground truth and discrepancy policy
3. Oracles
4. Conventions: commands, seeds, exit codes, reports
5. Parser corpus and accuracy gate (G1)
6. Parser property tests (G2)
7. Sync chaos tester (G3)
8. Access-rule tests (G4)
9. Migration replay and old-release compatibility (G5)
10. Member app interface checks (G6)
11. Device checklist on the Mi 11X (G7)
12. Release checks (G8)
13. Coach desk checks (G9)
14. AI evals (G10)
15. Privacy, store and Play checks (G11, G12)
16. Artifacts and reports
17. Interfaces with other components
18. Risks and limitations
19. References

---

## 1. Purpose and the orbits

The Orrery turns SPOTTER's claims (COMPILER_PIPELINE.md §1) into checks. Each check has a fixed input, an oracle, a pass criterion, a command that reproduces it, and a defined `[unmeasured]` report. Its parts are called orbits:

| Orbit | Job | Checks | Gates | When it runs |
|---|---|---|---|---|
| Parser | Corpus accuracy; generated properties | C-P1, C-P2 | G1, G2 | Smoke on every pull request; full nightly and on release candidates |
| Sync | Chaos over the outbox, push and pull | C-S1, C-S2 | G3 | Smoke on every pull request; full nightly and on release candidates |
| Access | Policy matrix, catalog, Realtime visibility | C-A1, C-A2, C-A3 | G4 | Every pull request |
| History | Local and server migrations; old clients | C-M1, C-M2, C-M3 | G5 | Pull requests that touch a schema; nightly |
| Surface | Widgets, accessibility, screenshots, end-to-end, coach desk | C-U1–C-U3, C-W1–C-W3 | G6, G9 | Every pull request; end-to-end nightly and per release |
| Device | The Mi 11X checklist | C-D1 | G7 | Each release candidate |
| Release | Artifacts and distribution | C-R1 | G8 | Each release tag |
| AI | Fallback and draft evals; production edit distance | C-AI1, C-AI2, C-AI3 | G10 | Before a flag is switched on; on any prompt, model, limit or price change; weekly report |
| Privacy and store | Deletion, export, scans, checklist, Play closed test | C-PR1–C-PR4, C-PL1 | G11, G12 | Each release; the Play milestone |

---

## 2. Ground truth and discrepancy policy

When sources disagree, they rank as follows:

1. **The human label** for what an utterance means (§5.3).
2. **The specification** (COMPILER_PIPELINE.md) for what the system must do: grammar, refusals, the sync contract, the conflict rule.
3. **The reference model O-RM** (§3), an executable reading of COMPILER_PIPELINE.md §13 used as the chaos oracle.
4. **The implementation.**

| Disagreement | Classification | Action |
|---|---|---|
| Parser ≠ label, on an in-scope item | Parser defect | Counts against G1; fixed, or explained in the report |
| Label ≠ specification | Label defect or a gap in the spec | The human lead decides. A label changes only in a new corpus version; otherwise the spec changes |
| Implementation ≠ O-RM | Sync defect | Blocking. Minimise (§7.6) and add a regression trace |
| O-RM ≠ specification | Model defect | Fix the model and re-run |
| Same input, different output on repeated runs | Determinism defect | Blocking (property P10 for the parser; seed replay for chaos) |
| Emulator passes, the Mi 11X fails | Device divergence | The device result wins. Record it in `reports/g7/` and add a probe |

---

## 3. Oracles

| Oracle | What it is | Used by |
|---|---|---|
| O-L | Human labels in the corpus (§5.3) | C-P1, C-AI1 |
| O-G | The generator's source IR for each rendered utterance (§6.1) | C-P2 |
| O-RM | Reference model of the sync contract: an in-memory implementation of push, pull, the base rule, the conflict rule and tombstones, written from COMPILER_PIPELINE.md §13 without reference to `spotter_sync` or the SQL functions | C-S1, C-S2 |
| O-PM | The policy matrix (§8.1) | C-A1 |
| O-CAT | Queries over the Postgres catalog (§8.2) | C-A2 |
| O-F | Weekly facts (COMPILER_PIPELINE.md §14.2) | C-AI2, number check |
| O-H | Human scores against a fixed rubric (§14.2) | C-AI2 |
| O-DEV | The Mi 11X running the release-candidate build | C-D1 |

O-RM is written by a different session from the one that writes `spotter_sync` (MASTER_BLUEPRINT.md §12.1), so the two are independent readings of one specification.

---

## 4. Conventions: commands, seeds, exit codes, reports

### 4.1 Commands

- `orrery` is the harness's Dart command-line tool in `orrery/`. It runs through `tool/orrery` on Linux and macOS (CI) and `tool/orrery.ps1` on Windows. Every Orrery check is `orrery <check> [options]`.
- pgTAP runs through `supabase test db` [`[docs]`](https://supabase.com/docs/guides/local-development/testing/overview).
- Flutter tests, Patrol, Vitest and Playwright run through their own runners.

### 4.2 Seeds and determinism

- Every generated input comes from a seed, and the seed is written into the report.
- A failing case is reproduced with `--seed <seed> --case <n>`.
- CI uses a fixed seed on every pull request plus one random seed, and records both.

### 4.3 Exit codes

| Code | Meaning |
|---|---|
| 0 | Pass, or not applicable with a recorded reason |
| 1 | Fail |
| 2 | `[unmeasured]`: the check could not run, or its inputs were missing |

### 4.4 Report format

Each check writes JSON to `reports/<gate>/<check>-<version or short SHA>.json` and a Markdown summary beside it:

```json
{
  "gate": "G1",
  "check": "C-P1",
  "status": "pass",
  "reason": null,
  "commit": "<sha>",
  "versions": { "spotter_parser": "0.1.0", "corpus": "v1", "flutter": "<x>", "dart": "<x>" },
  "inputs": { "corpus_test_sha256": "<hash>", "seed": 20261206 },
  "metrics": {},
  "thresholds": {},
  "failures": [],
  "started_at": "<utc>",
  "finished_at": "<utc>"
}
```

`status` is one of `pass`, `fail`, `unmeasured` or `not-applicable`.

**An `[unmeasured]` report** has `status: "unmeasured"`, exit code 2, a `reason` code and a `needed` field saying what is missing:

```json
{
  "gate": "G7",
  "check": "C-D1",
  "status": "unmeasured",
  "reason": "device-not-attached",
  "needed": "Mi 11X over USB, running the v0.1.0-rc.1 build",
  "commit": "<sha>",
  "metrics": {},
  "exit_code": 2
}
```

| Reason code | Meaning |
|---|---|
| `missing-input` | A required input file or tag is absent or fails its hash |
| `empty-split` | The input exists but is below its minimum size |
| `device-not-attached` | No Mi 11X on USB or wireless debugging |
| `stack-not-running` | The local Supabase stack or an emulator didn't start |
| `budget-would-exceed-cap` | The worst-case token sum is above `--cap-tokens`, the planned requests exceed the day's allowance, or a paid run's worst-case cost is above `--cap-usd` |
| `provider-limit-reached` | A provider's daily limit stopped a run part-way; it can be resumed |
| `credentials-unavailable` | A needed token or key isn't in the environment |
| `adapter-missing` | The code under test doesn't build, or its entry point is missing |

An `[unmeasured]` check never counts as a pass, and a gate with one has not passed. No report contains personal data.

---

## 5. Parser corpus and accuracy gate (G1)

### 5.1 Item format

`corpus/parser/v<N>/items.jsonl` holds one item per line:

```json
{
  "id": "pc-0001",
  "text": "bench three sets of eight at eighty kilo",
  "source": "S-A",
  "tags": ["indian-english", "words", "kilo-singular"],
  "expected": {
    "status": "parsed",
    "exercise": "bench_press",
    "groups": [
      { "sets": 3, "reps": 8,
        "load": { "kind": "external", "grams": 80000, "unit_entered": "kg" },
        "effort": null, "each_side": false }
    ]
  },
  "notes": ""
}
```

A refusal item sets `expected.status` to `"refused"` and `expected.refusal` to a code from COMPILER_PIPELINE.md §12.

### 5.2 Sources

| Source | What it is | Personal data | v1 minimum |
|---|---|---|---|
| S-A | Phrasings written by Surya from COMPILER_PIPELINE.md §4–6, covering every rule and synonym | None | 60 |
| S-B | Phrasings typed by consenting testers into a form — text only, never audio — with names removed | None kept | 0 in v1 |
| S-C | Transcripts from the Mi 11X recognizer during S1, of Surya's own speech | None | 30 |
| S-D | Adversarial and out-of-scope items: refusals, recognizer confusions, non-English numerals, ranges, durations | None | 30 |
| Total | | | 150 |

Composition minimums for v1, across both splits:

- at least 30 items tagged `indian-english`;
- at least 25 refusal items;
- at least 15 items with recognizer confusions;
- at least 10 multi-group (pyramid) items;
- at least 10 bodyweight items.

### 5.3 Labels

1. Surya labels each item against COMPILER_PIPELINE.md, writing what the specification says the result should be, not what the parser outputs.
2. A verifier session reviews every label against the spec and flags doubts. It never edits labels.
3. Surya resolves each flag and records the resolution in `corpus/parser/v<N>/LABEL_LOG.md`.
4. Items are labelled before the parser runs on them. Items written after a failure go into the dev split only.

### 5.4 Splits and freezing

- Splits are stratified by source and tag: 60 % dev, 40 % test.
- `MANIFEST.json` records the SHA-256 of the test file. Any change to the test split makes a new corpus version, and every report states the version and hash.
- Parser work may use the dev split freely. The test split is only ever scored.

### 5.5 Metrics

Let I be the in-scope test items (`expected.status = parsed`) and R the refusal test items. For a field f, let I_f be the items in I whose label includes f. Loads are compared in grams and RPE in tenths. A predicted refusal on an item in I counts as wrong on every field of that item.

| Metric | Definition |
|---|---|
| Field accuracy, acc_f | \|{ i ∈ I_f : predicted f = labelled f }\| ÷ \|I_f\|, for f ∈ {exercise, sets, reps, load, effort, each_side} |
| Entry exact match, EM | \|{ i ∈ I : same number of groups and every field equal }\| ÷ \|I\| |
| High-confidence error rate, HCER | (fields across I predicted at high confidence and wrong) ÷ (fields across I predicted at high confidence) |
| High-confidence load errors, HCLE | Number of items in I with a wrong load predicted at high confidence |
| Refusal recall, RR | \|{ i ∈ R : predicted refused, any code }\| ÷ \|R\|. Code agreement is reported, not gated |
| False-refusal rate, FRR | \|{ i ∈ I : predicted refused }\| ÷ \|I\| |
| Per-tag EM | EM over the items with that tag, for every tag with at least 10 test items |

### 5.6 Gate G1

| Metric | Threshold |
|---|---|
| EM | ≥ 0.90 `[unmeasured]` |
| acc_sets, acc_reps | ≥ 0.97 `[unmeasured]` |
| acc_load | ≥ 0.95 `[unmeasured]` |
| HCER | ≤ 0.005 `[unmeasured]` |
| HCLE | 0 |
| RR | ≥ 0.95 `[unmeasured]` |
| FRR | ≤ 0.05 `[unmeasured]` |
| EM on tag `indian-english` | ≥ 0.85 `[unmeasured]` |

The thresholds are about fields, not people: G1 says how the parser does on this corpus, and is never quoted as real-world accuracy.

### 5.7 Check card C-P1

| Field | Value |
|---|---|
| Input | The `corpus/parser/v1` test split, verified against `MANIFEST.json` |
| Oracle | O-L |
| Pass criterion | Every §5.6 threshold met |
| Reproduce | `orrery parser-eval --corpus corpus/parser/v1 --split test` |
| `[unmeasured]` report | `missing-input` (corpus absent or hash mismatch); `empty-split` (test split under 60 items, or any §5.2 minimum unmet); `adapter-missing` (the parser doesn't build) |

---

## 6. Parser property tests (G2)

### 6.1 Generator

- Draws a random IR within the bounds of COMPILER_PIPELINE.md §6.3: an exercise from the catalog, 1–3 groups, sets, reps, load kind and value, effort, each-side.
- Renders it through at least 40 surface templates, each marked unambiguous or ambiguous, combined with:
  - number spelling (digits, words, mixed);
  - unit synonyms;
  - inserted fillers;
  - case and punctuation noise.
- The source IR is the oracle O-G.

### 6.2 Properties

| Property | Statement |
|---|---|
| P1 Totality | For arbitrary Unicode strings of 0–500 characters, `parse` returns a result or a named refusal, never throws, and takes at most 20 ms at the 99th percentile on the CI runner `[unmeasured]` |
| P2 Round trip | For unambiguous templates, parse(render(ir)) = ir |
| P3 Visible ambiguity | For ambiguous templates, every ambiguous slot has confidence medium or low |
| P4 Fillers | Inserting fillers between tokens doesn't change the result |
| P5 Case and punctuation | Changing case, or adding commas and full stops, doesn't change the result |
| P6 Digits and words | Rendering numbers as digits or as words gives the same result |
| P7 Unit synonyms | Every synonym of a unit gives the same result |
| P8 Bounds | No result carries a value outside the bounds; rendering an out-of-range IR gives `out-of-range` |
| P9 Corrections | "X ⟨corr⟩ Y" for the same slot gives Y |
| P10 Determinism | The same input gives byte-identical canonical JSON |
| P11 Confidence monotonicity | Adding an explicit keyword to a slot never lowers its confidence; removing a unit never raises load confidence |

### 6.3 Volume and shrinking

- Every pull request: 10,000 cases per property. Nightly: 1,000,000 cases in total `[unmeasured: duration]`.
- A failure is shrunk to a minimal input and appended to `corpus/parser/regressions.jsonl`. The regression file runs on every pull request and never enters the test split.

### 6.4 Check card C-P2

| Field | Value |
|---|---|
| Input | Seeded generator output, plus `corpus/parser/regressions.jsonl` |
| Oracle | O-G and the property statements |
| Pass criterion | 0 failures; the P1 time bound met |
| Reproduce | `orrery parser-props --cases 10000 --seed <seed>`; one case with `--seed <seed> --case <n>` |
| `[unmeasured]` report | `missing-input` (the generator can't load its templates); `adapter-missing` (the parser doesn't build) |

---

## 7. Sync chaos tester (G3)

### 7.1 Systems under test

- **Memory mode (C-S1).** `spotter_sync` clients with in-memory stores talk through a fault-injecting transport to O-RM acting as the server. Fast; tests the client.
- **Postgres mode (C-S2).** The same clients talk through the faulty transport to the real `sync_push_v1` and `sync_pull_v1` on a local Supabase stack started with `supabase start` [`[docs]`](https://supabase.com/docs/guides/local-development/testing/overview). Writers run concurrently, and coach actors generate, approve and send check-ins. Slower; tests the server and I4.

### 7.2 Scenario model

- Members: 1–3. Devices per member: 1–3. Coaches: 0–2.
- Member operations: log a set; edit a set; delete a set; undo within the window; go offline; come online; kill the app; restart it; skew the clock by up to ±10 minutes; push; pull.
- Coach operations, in Postgres mode: generate, edit, approve, send and reject drafts.
- Scenario length: 20–200 operations.

### 7.3 Fault model

Fault rates are drawn per scenario from these ranges, so some scenarios are calm and some hostile.

| Fault | Effect | Rate |
|---|---|---|
| Drop request | The server never sees it | 0–20 % of messages |
| Drop response | The server applied it; the client never hears | 0–20 % of messages |
| Duplicate | Delivered twice | 0–10 % of messages |
| Reorder | Delivered after a later message | 0–10 % of messages |
| Delay | Held for 0–30 s of simulated time | 0–30 % of messages |
| Die mid-batch | The connection drops while the server is inside the transaction (nothing commits), or after commit and before the response (everything commits) | 0–5 % of pushes |
| App kill | The client stops at a random instruction boundary, including inside the Save transaction, which Drift then rolls back | 0–5 % of operations |

### 7.4 Invariants

After each scenario the network heals, and every device pushes and pulls until no operation is pending and `has_more` is false (quiescence). Then:

- **I1 — No confirmed set is lost.** For every confirmed Save (COMPILER_PIPELINE.md §13.1) whose entity was not later deleted by a confirmed delete: the server's current state contains the entity, and every device of that member shows it, with the version the conflict rule picks.
- **I2 — Retries never duplicate.** The server holds at most one version per `op_id`; every confirmed Save created exactly one entity; no device shows two entities for one Save.
- **I3 — Deleted stays deleted.** Once a tombstone for entity e is applied on the server at `server_seq` t, no later server state shows e as current, and no device shows e as current after any pull whose cursor passed t.
- **I4 — A member never sees an unapproved draft.** At every observation point — each pull response, each Realtime message, and the local store of each of the member's devices — nothing from `checkin_drafts` appears, and every delivered check-in has a `checkin.sent` audit event. Postgres mode only.

Also checked:

- Cursors never move backwards.
- No gaps: for each device, the set of `server_seq` values it has pulled in its scope equals the server's set up to its cursor.

### 7.5 Volume

| Run | Memory-mode scenarios | Postgres-mode scenarios |
|---|---|---|
| Every pull request (smoke) | 500 | 0 |
| Nightly | 10,000 | 200 |
| Release candidate | 10,000 × 3 seeds | 200 |

Durations are `[unmeasured]`.

### 7.6 Minimisation and regressions

A violation saves the scenario's seed and event trace. Delta debugging then removes operations and faults for as long as the violation persists. The minimal trace goes to `corpus/sync/regressions/` and is replayed on every pull request.

### 7.7 Check cards

**C-S1 — memory mode**

| Field | Value |
|---|---|
| Input | Seeded scenarios, plus every trace in `corpus/sync/regressions/` |
| Oracle | O-RM, with I1–I3 and the cursor checks |
| Pass criterion | 0 violations |
| Reproduce | `orrery sync-chaos --mode memory --scenarios 10000 --seed <seed>`; replay one trace with `--trace <file>` |
| `[unmeasured]` report | `adapter-missing` (`spotter_sync` or O-RM doesn't build) |

**C-S2 — Postgres mode**

| Field | Value |
|---|---|
| Input | Seeded scenarios with concurrent writers and coach actors, against the migrated local stack |
| Oracle | O-RM, with I1–I4, the cursor checks and the gap check |
| Pass criterion | 0 violations |
| Reproduce | `supabase start`, then `orrery sync-chaos --mode postgres --scenarios 200 --seed <seed>` |
| `[unmeasured]` report | `stack-not-running` |

---

## 8. Access-rule tests (G4)

### 8.1 Policy matrix

`supabase/tests/policy_matrix.yaml` lists, for each role and each table, view and function, which operations are allowed and which rows are visible. `orrery access-gen` turns it into `supabase/tests/010_policy_matrix.test.sql`, which is committed; `supabase test db` runs it [`[docs]`](https://supabase.com/docs/guides/local-development/testing/overview).

Roles: `anon`; `member_a`; `member_b`; `coach_c`, linked to member_a; `coach_d`, unlinked; `demo_coach`, linked only to synthetic members; `reviewer`, a member over synthetic data.

Representative rows:

| Role | Relation | select | insert | update | delete |
|---|---|---|---|---|---|
| member_a | `set_versions` | own rows | only through `sync_push_v1` | none | none |
| member_a | `checkin_drafts` | no rows | none | none | none |
| member_a | `checkins_delivered` | own rows | none | none | none |
| coach_c | `set_versions` | member_a's rows | none | none | none |
| coach_c | `checkin_drafts` | member_a's drafts | new versions for member_a's drafts | none | none |
| coach_c | `send_checkin` | — | may call it for member_a's approved drafts only | — | — |
| coach_d | every member-scoped relation | no rows | none | none | none |
| anon | every table | no rows | none | none | none |
| any role | `audit_events` | per MASTER_BLUEPRINT.md §7.2 | only through definer functions and triggers | none | none |

### 8.2 Catalog checks

pgTAP assertions over the Postgres catalog, in `supabase/tests/000_catalog.test.sql`:

- Every table in an exposed schema has RLS enabled [`[docs]`](https://supabase.com/docs/guides/database/postgres/row-level-security).
- `anon` has no grants on member-scoped tables.
- Every view has `security_invoker = true`, because views bypass RLS by default [`[docs]`](https://supabase.com/docs/guides/database/postgres/row-level-security).
- The `SECURITY DEFINER` functions are exactly the allowlist — `sync_push_v1`, `send_checkin`, the audit trigger function, and the export and deletion helpers — each with a fixed `search_path`.
- No role has direct INSERT on `set_versions`, `checkins_delivered` or `audit_events`.
- No policy for a member role exists on `checkin_drafts`.
- The Realtime publication contains exactly `set_versions`, `checkin_drafts` and `checkins_delivered` (MASTER_BLUEPRINT.md §9.1).

### 8.3 Realtime visibility

A script using the Supabase JavaScript client subscribes as member_a, coach_c and coach_d while a coach generates, edits, approves and sends a draft. Realtime should deliver INSERT and UPDATE events only to roles that can read the row [`[docs]`](https://supabase.com/docs/guides/realtime/postgres-changes).

### 8.4 Check cards

**C-A1 — policy matrix**

| Field | Value |
|---|---|
| Input | `policy_matrix.yaml`, the generated pgTAP file, seed users and rows |
| Oracle | O-PM |
| Pass criterion | Every matrix case passes |
| Reproduce | `supabase start`, then `supabase test db` |
| `[unmeasured]` report | `stack-not-running`; `missing-input` if the generated file is older than the matrix |

**C-A2 — catalog**

| Field | Value |
|---|---|
| Input | The database after all migrations |
| Oracle | O-CAT |
| Pass criterion | 0 violations of §8.2 |
| Reproduce | `supabase test db` (runs `000_catalog.test.sql`) |
| `[unmeasured]` report | `stack-not-running` |

**C-A3 — Realtime visibility**

| Field | Value |
|---|---|
| Input | The §8.3 script, seeded users, one full draft lifecycle |
| Oracle | Expected deliveries per role: member_a receives only the `checkins_delivered` insert after the send; coach_c receives draft events for member_a; coach_d receives nothing |
| Pass criterion | Deliveries match exactly |
| Reproduce | `orrery realtime-check` |
| `[unmeasured]` report | `stack-not-running`; `credentials-unavailable` |

---

## 9. Migration replay and old-release compatibility (G5)

### 9.1 C-M1 — local (Drift) migrations

- Every Drift schema version is exported. From the exported files, drift generates old versions of the database for testing. A test opens a database at an old version (`verifier.startAt`) and migrates it with the app's own migration code (`verifier.migrateAndValidate`) [`[docs]`](https://drift.simonbinder.eu/migrations/tests/).
- Data checks: each old version is filled from `corpus/history/local_v<N>.json` before migrating. After migrating, row counts and per-row field checksums must match the expected transformation.

| Field | Value |
|---|---|
| Input | Schema dumps; local history fixtures |
| Oracle | drift's schema validation; expected checksums |
| Pass criterion | Every version migrates and validates |
| Reproduce | `flutter test test/database/migration_test.dart`, in `apps/member` |
| `[unmeasured]` report | `missing-input` (a schema version without a dump or fixture) |

### 9.2 C-M2 — server migration replay

- `supabase db reset` applies every migration to an empty database.
- For each history fixture `corpus/history/server_v<N>.sql` — a synthetic member history written at schema version N — apply migrations up to N, load the fixture, apply the remaining migrations, then run the invariant queries:
  - no version lost;
  - `server_seq` strictly increasing;
  - every entity's current version unchanged by migration;
  - every tombstone still a tombstone;
  - every delivered check-in still has its audit event.

| Field | Value |
|---|---|
| Input | Migrations; server history fixtures |
| Oracle | The invariant queries |
| Pass criterion | Every query holds for every fixture |
| Reproduce | `orrery migration-replay` |
| `[unmeasured]` report | `stack-not-running`; `missing-input` (a schema version with no fixture) |

### 9.3 C-M3 — old-release compatibility

- For the previous release tag T, check out `packages/spotter_sync` at T into a temporary worktree. Run its scripted client — log, edit, delete, queue offline, retry — against the current schema on a local stack.
- Repeat for every older tag whose build is at or above `min_supported_build`.
- For a build below the minimum: every call returns `upgrade_required`, and the database shows zero writes from it.
- For the first release there is no earlier tag, and the report is `not-applicable` with that reason.

| Field | Value |
|---|---|
| Input | Release tags; the scripted scenarios |
| Oracle | I1–I3 over the scripts; the old client parses every response; version-gate behaviour |
| Pass criterion | All three hold for every tested tag |
| Reproduce | `orrery compat --from-tag <T>` |
| `[unmeasured]` report | `missing-input` (tag not found); `stack-not-running` |

---

## 10. Member app interface checks (G6)

### 10.1 C-U1 — widget states and accessibility

- Every screen is tested in each state that applies to it: loading, empty, data, error, offline, permission denied, upgrade required.
- Each state is checked with `meetsGuideline` against `androidTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline` [`[docs]`](https://api.flutter.dev/flutter/flutter_test/meetsGuideline.html).

| Field | Value |
|---|---|
| Input | Widget tests with fixture data |
| Oracle | Flutter's matchers and the expected widget trees |
| Pass criterion | Every test and guideline check passes |
| Reproduce | `flutter test`, in `apps/member` |
| `[unmeasured]` report | `adapter-missing` (the app doesn't build) |

### 10.2 C-U2 — screenshots (goldens)

- Each screen state in light and dark themes, at text scales 1.0 and 2.0, at two phone sizes: 360 × 800 dp and 412 × 915 dp.
- Goldens are generated only on the Linux CI runner, so fonts and rendering match.
- Updating goldens needs a pull request labelled `goldens`, with the human lead reviewing every changed image.

| Field | Value |
|---|---|
| Input | Golden tests and the committed golden images |
| Oracle | The committed images |
| Pass criterion | 0 diffs |
| Reproduce | `flutter test --tags golden`, on the Linux runner |
| `[unmeasured]` report | `missing-input` (goldens absent or generated on another platform) |

### 10.3 C-U3 — end to end with Patrol

- Patrol drives native permission dialogs and notifications [`[docs]`](https://patrol.leancode.co/).
- The suites run on Android emulators at API 33 and API 36, using the emulator action on Ubuntu runners with KVM enabled, as its README recommends [`[docs]`](https://github.com/ReactiveCircus/android-emulator-runner).
- Scenarios:
  - grant and deny the microphone;
  - grant and deny notifications;
  - log a set through an injected fake recognizer;
  - go offline and come back online against a local Supabase stack;
  - edge-to-edge layout and back behaviour at API 36 (probes P-18, P-19).

| Field | Value |
|---|---|
| Input | Patrol suites; both emulator images; the local stack |
| Oracle | Expected screens and stored rows after each step |
| Pass criterion | Every scenario passes at both API levels |
| Reproduce | CI job `e2e-android`, or `patrol test` against a running emulator |
| `[unmeasured]` report | `stack-not-running` (an emulator or the stack didn't start) |

---

## 11. Device checklist on the Mi 11X (G7)

The template is `orrery/templates/device_checklist.md`; each release's filled copy is `reports/g7/<version>.md`. Screenshots go in `reports/g7/<version>/` and show synthetic data only.

| Item | Check |
|---|---|
| D1 | Install from Firebase App Distribution or the GitHub APK on MIUI, including the "install unknown apps" permission |
| D2 | First run: consent screens; 18+ confirmation; sign-in with an emailed code |
| D3 | Airplane mode: hold to talk → on-device transcript → card → Save |
| D4 | Microphone denied: manual entry works |
| D5 | Rest-timer notifications: both the grant and the deny paths |
| D6 | Kill the app during the undo window, then reopen: the set exists and its operation is sent |
| D7 | Reboot with operations queued, then reopen: everything syncs |
| D8 | Battery saver on and autostart off: operations sync on the next open |
| D9 | 24 hours offline with at least 20 sets, then reconnect: all synced; the server count matches; no duplicates |
| D10 | Edit the same set on the phone and on an emulator: history shows both; the winner follows the conflict rule |
| D11 | Delete with undo, then delete without undo: the set is gone on the server |
| D12 | Export: the file opens and contains the sets |
| D13 | Delete the account: signed out; an operator script finds 0 rows; a receipt exists |
| D14 | TalkBack on the confirm card: labels and low-confidence marks are announced |
| D15 | Largest font and display size: no clipped controls |
| D16 | Parse 1,000 corpus items on the phone: p99 ≤ 5 ms `[unmeasured]` |

**Check card C-D1**

| Field | Value |
|---|---|
| Input | The release-candidate build; the checklist template |
| Oracle | O-DEV and each item's expected result |
| Pass criterion | Every item PASS, with notes. The build SHA in the report matches the tag, and the device properties are recorded from `adb shell getprop ro.product.model` and `adb shell getprop ro.build.version.release` |
| Reproduce | `orrery device-check --report reports/g7/<version>.md`, which validates completeness, the SHA and the device properties |
| `[unmeasured]` report | `device-not-attached`; `missing-input` if any item is blank |

---

## 12. Release checks (G8)

**Check card C-R1**

| Field | Value |
|---|---|
| Input | A release tag |
| Oracle | The expected artifacts listed below |
| Pass criterion | (1) The GitHub Release has `spotter-<version>.apk` and `SHA256SUMS`, and the checksum matches. (2) `apksigner verify --print-certs` shows the recorded upload-certificate fingerprint. (3) The release notes have three parts, and "what was verified" links each gate report. (4) The CHANGELOG has the version. (5) A Sentry release for the version exists and received the smoke event from the release build; release health then tracks crashes and sessions per release [`[docs]`](https://docs.sentry.io/platforms/dart/guides/flutter/configuration/releases/). (6) The Firebase App Distribution job succeeded. (7) `client_policy.latest_build` equals the build number |
| Reproduce | `orrery release-check --tag <tag>` |
| `[unmeasured]` report | `credentials-unavailable` (no GitHub or Sentry token in the environment); `missing-input` (tag not found) |

---

## 13. Coach desk checks (G9)

### 13.1 C-W1 — unit tests

| Field | Value |
|---|---|
| Input | Vitest suites for components, data hooks and the diff view |
| Oracle | Expected renders and values |
| Pass criterion | All pass |
| Reproduce | `npm test`, in `apps/coach` |
| `[unmeasured]` report | `adapter-missing` (the desk doesn't build) |

### 13.2 C-W2 — the member-to-coach flow

Playwright against a local Supabase stack seeded for the test:

1. A member logs a set through the sync API.
2. The coach desk shows it in the client timeline within 5 s `[unmeasured]`.
3. The weekly job creates a draft.
4. The coach opens it, presses E, edits, sees the diff, presses A to approve, and sends it.
5. The audit history shows generated, opened, edited, approved and sent, in order.
6. The member's pull returns the delivered check-in and nothing else.
7. axe runs on every page visited.

| Field | Value |
|---|---|
| Input | The seeded stack and the scripted flow |
| Oracle | Expected UI states, audit rows and pull contents |
| Pass criterion | Every step passes on three runs in a row; axe reports 0 serious or critical violations |
| Reproduce | `npx playwright test --repeat-each 3`, in `apps/coach` |
| `[unmeasured]` report | `stack-not-running` |

### 13.3 C-W3 — keyboard path and budgets

- Keyboard only: sign in, open the queue, move with J and K, edit, approve, send, open the audit history. Focus is always visible and never trapped.
- First-load JavaScript for the review-queue route is at most 200 KB gzip `[unmeasured]`, read from the production build's output.

| Field | Value |
|---|---|
| Input | The production build; the keyboard script |
| Oracle | The script's expected focus order; the budget |
| Pass criterion | The keyboard path passes; the budget holds |
| Reproduce | `npx playwright test e2e/keyboard.spec.ts`; `npm run check:budgets` |
| `[unmeasured]` report | `adapter-missing` (the production build fails) |

---

## 14. AI evals (G10)

Every live G10 run uses Groq's free plan by default, under a token cap per model, and records what it measured. **Allowed inputs:** corpus sources S-A, S-C (transcripts of Surya's own speech, text only) and S-D (§5), and the synthetic member-weeks. Tester phrasings (S-B) and any member data stay out of G10 unless the privacy notice covers sending them to the AI provider and a `DECISIONS.md` entry adds them to this list. The runner refuses any item whose source isn't on the list. Claude models enter only through the same protocol after Q13 (MASTER_BLUEPRINT.md §18).

### 14.1 C-AI1 — parse fallback

- **Hard subset.** The corpus items from the allowed sources (S-A, S-C and S-D), dev and test, on which the parser leaves a required field low, refuses with `ambiguous-scheme` or `unparsed-span`, or matches the exercise to `none`. Each item goes through the real `parse-utterance` path, merge included, once per candidate (adapter, model) pair.
- **Metrics:**
  - schema-valid responses, after the caller's own re-validation;
  - fields recovered: of the fields the parser left missing or low, the share correct after the merge;
  - high-confidence parser fields changed;
  - new errors: fields correct before the merge and wrong after;
  - counts of each no-suggestion outcome (COMPILER_PIPELINE.md §11.5), including `ai-rate-limited`;
  - p50 and p95 latency;
  - tokens per call (reserved, input, output) from the ledger, and the largest ratio of reported usage to the reserved bound;
  - estimated cost: $0 on Groq's free plan; for Claude, from each response's usage and the listed prices [`[docs]`](https://platform.claude.com/docs/en/about-claude/pricing).

| Field | Value |
|---|---|
| Input | The hard subset; each candidate pair; the current prompt id |
| Oracle | O-L |
| Pass criterion (G10a) | 100 % schema-valid; recovered ≥ 0.60 `[unmeasured]`; 0 high-confidence fields changed; p95 ≤ 4 s `[unmeasured]`; recorded tokens ≤ the cap; the ledger reconciles (§14.4) |
| Reproduce | `orrery ai-eval parse --adapter groq --models openai/gpt-oss-20b,openai/gpt-oss-120b --cap-tokens 150000`. After Q13 only: `orrery ai-eval parse --adapter claude --models claude-haiku-5-5,claude-opus-5-5 --cap-usd 1` |
| `[unmeasured]` report | `credentials-unavailable`; `budget-would-exceed-cap`; `provider-limit-reached` (resume later with `--resume <run id>`); `empty-split` (a hard subset under 20 items); `missing-input` (an item from a source not allowed for AI runs) |

### 14.2 C-AI2 — check-in drafts

- **Input:** at least 30 synthetic member-weeks in `corpus/checkins/`, each a facts JSON plus goals text, covering good weeks, missed weeks, records, deload weeks and empty weeks.
- **Number check (O-F):** every number in a draft appears in its facts after normalisation. Zero invented numbers are allowed.
- **Content check:** no term from `orrery/lists/content_check.txt` — diagnosis, injury treatment, medication, diet prescription and similar. Zero are allowed.
- **Rubric (O-H):** Surya scores at least 10 drafts per model, without knowing which model wrote them, from 1 to 5 on four criteria: appropriate tone, specificity, one clear focus, and a length that suits a phone screen. An LLM grader may pre-sort drafts but never replaces the human score.

| Field | Value |
|---|---|
| Input | The synthetic weeks; each candidate pair; the current prompt id |
| Oracle | O-F, the content list, O-H |
| Pass criterion (G10b) | 0 invented numbers; 0 content-check failures; mean rubric score ≥ 4 `[unmeasured]`; recorded tokens ≤ the cap; the ledger reconciles |
| Reproduce | `orrery ai-eval drafts --adapter groq --models openai/gpt-oss-20b,openai/gpt-oss-120b --cap-tokens 150000`, then `orrery ai-eval score --run <id>` for the blind human scoring |
| `[unmeasured]` report | As C-AI1; `missing-input` with fewer than 10 human scores per model |

### 14.3 C-AI3 — edit distance in production

| Field | Value |
|---|---|
| Input | `checkin.approved` audit events for AI drafts |
| Oracle | The definition of d in COMPILER_PIPELINE.md §14.8 |
| Pass criterion | None until four weeks of data exist; then the human lead sets one in `DECISIONS.md`. The report gives the weekly median, the 90th percentile and the number of drafts |
| Reproduce | `orrery ai-report edit-distance --weeks 4` |
| `[unmeasured]` report | `empty-split` (fewer than 5 approved AI drafts in the window) |

### 14.4 Token cap protocol

1. **Limits first.** Before a run, read the organization's current limits:
   - `config/ai-limits.json` holds the values from probe P-26 with their date, and the run refuses limits more than 7 days old.
   - The free plan lists 30 requests a minute, 1,000 a day, 8,000 tokens a minute and 200,000 tokens a day for each candidate model [`[docs]`](https://console.groq.com/docs/rate-limits).
   - The organization's own limits page is authoritative [`[docs]`](https://console.groq.com/docs/rate-limits).
2. **Worst case.** Sum the worst-case bound (COMPILER_PIPELINE.md §11.8) over the planned calls for each model.
3. **Refuse to start** with `budget-would-exceed-cap` if either is true:
   - a model's sum exceeds `--cap-tokens`, which defaults to 150,000 per model per run `[unmeasured]`, three quarters of the listed daily allowance;
   - a model's planned requests exceed the requests a day it has left.

   A subset too large for one day is split with `--items <range>`; the parts are merged by `--resume`.
4. **During the run,** admit a call only if the recorded tokens, plus open reservations, plus the next bound fit under the cap (COMPILER_PIPELINE.md §11.11). Pace from the rate-limit headers the way the voice-agents pacer does: wait out per-minute windows, honour `retry-after`, and keep per-minute output reservations under the organization's output limit `[code]` (voice-agents `tests/groq_pacing.py`).
5. **Daily limits.** A 429 on a daily window stops the run with `provider-limit-reached`; it never waits for the daily reset inside a run. `--resume <run id>` continues on a later day with the remaining items.
6. **Reconcile.** A resumed run reconciles its ledger day by day, the way the voice-agents dated ledger does `[code]` (voice-agents `reports/run-dec03-04-groq-market-json.py`): each day's opening allowance, measured tokens and reservations must agree with its request rows. A mismatch fails the run.
7. **Shared allowance.** One organization only: the Acceptable Use Policy forbids getting round rate limits with multiple accounts or organizations [`[docs]`](https://console.groq.com/docs/legal/ai-policy). Production, G10 and any voice-agents runs in that organization share its limits [`[docs]`](https://console.groq.com/docs/rate-limits). A run starts only when the headers of its first request show enough daily allowance left, and its report records what was left at the start.
8. **Claude runs** (only after Q13) use a separate workspace with a spend limit [`[docs]`](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers) and a prepaid balance with auto-reload off. They also need a worst-case cost estimate (input tokens × input price + output limit × output price [`[docs]`](https://platform.claude.com/docs/en/about-claude/pricing)) at or below `--cap-usd`.

### 14.5 Model choice protocol

1. Candidates are (adapter, model) pairs run on identical inputs and the same prompt id. A run's pairs may be split across days by §14.4.
2. For each purpose, choose `openai/gpt-oss-20b` if it passes every bar, otherwise `openai/gpt-oss-120b` if it passes, otherwise the flag stays off.
3. A Claude pair (after Q13) replaces a passing Groq pair only if it passes a bar the Groq pairs failed.
4. Record the decision, the report link, the token totals and the date of the limits in `DECISIONS.md`. Then set `AI_PROVIDER` with `AI_PARSE_MODEL` or `AI_DRAFT_MODEL`.
5. Re-run when a prompt id, a model version, a provider's limits or a price changes.

### 14.6 Recording measured results

Each live run writes `reports/g10/<run id>/` and is committed by Surya:

| File | Contents |
|---|---|
| `report.json` | The §4 report: metrics per pair, pass or fail per criterion, the reason code if `[unmeasured]` |
| `ledger.jsonl` | One reserve row and one usage row per call (COMPILER_PIPELINE.md §11.11) |
| `limits.json` | The limits used, their date, and the daily allowance left at the start of each day of the run |
| `summary.md` | The results table with model ids, adapter, prompt id, corpus hash, dates and the command to reproduce |

The README quotes G10 numbers only from a `summary.md`, with its link, its model ids and its date. Runs that end `[unmeasured]` are committed too, so a missing result is visible rather than silent.

---

## 15. Privacy, store and Play checks (G11, G12)

**C-PR1 — deletion end to end**

| Field | Value |
|---|---|
| Input | A seeded member with sets, edits, deletes, a coach link, drafts, delivered check-ins and audit events |
| Oracle | A catalog-wide query for any row that references the member |
| Pass criterion | 0 rows after deletion; the auth user is gone; exactly one receipt exists; running the deletion again changes nothing |
| Reproduce | `orrery privacy-check --only deletion` |
| `[unmeasured]` report | `stack-not-running` |

**C-PR2 — export completeness**

| Field | Value |
|---|---|
| Input | The same seeded member |
| Oracle | The set of member-scoped rows, by query |
| Pass criterion | The export contains 100 % of them, validates against `docs/schemas/export.v1.json`, and contains no other member's data |
| Reproduce | `orrery privacy-check --only export` |
| `[unmeasured]` report | `stack-not-running`; `missing-input` (the export schema is absent) |

**C-PR3 — secrets and personal data**

| Field | Value |
|---|---|
| Input | The repository tree and its history |
| Oracle | gitleaks rules, plus `orrery pii-scan` patterns (email addresses, phone numbers, 12-digit identity-number groups) over `corpus/` and `reports/` |
| Pass criterion | 0 findings, or each finding allowlisted with a reason |
| Reproduce | `gitleaks detect --no-banner`; `orrery pii-scan` |
| `[unmeasured]` report | `adapter-missing` (a scanner isn't installed) |

**C-PR4 — store and DPDP checklist**

`reports/g11/checklist.md` lists each item with its evidence link or file:

- the privacy notice;
- a consent screen per purpose;
- the 18+ confirmation;
- in-app deletion and the web deletion page [`[docs]`](https://support.google.com/googleplay/android-developer/answer/13327111);
- Data safety answers, including the deletion questions [`[docs]`](https://support.google.com/googleplay/android-developer/answer/13327111), matching the data inventory (MASTER_BLUEPRINT.md §9.6);
- a working reviewer account [`[docs]`](https://support.google.com/googleplay/android-developer/answer/14151465);
- the breach runbook;
- a contact for rights requests: 90-day legal maximum [`[docs]`](https://www.pib.gov.in/PressReleasePage.aspx?PRID=2190014&reg=3&lang=2), 7-day target;
- target API level 36 [`[docs]`](https://developer.android.com/google/play/requirements/target-sdk).

| Field | Value |
|---|---|
| Input | The checklist file |
| Oracle | The item list above |
| Pass criterion | Every item has evidence |
| Reproduce | `orrery checklist --file reports/g11/checklist.md`, which checks that each item has a working link or an existing file |
| `[unmeasured]` report | `missing-input` for any item without evidence |

**C-PL1 — Play closed test (G12)**

| Field | Value |
|---|---|
| Input | Play Console's tester and release history |
| Oracle | Play's rule for personal accounts created after 13 November 2023: at least 12 testers opted in continuously for the preceding 14 days [`[docs]`](https://support.google.com/googleplay/android-developer/answer/14151465) |
| Pass criterion | The rule is met on the day of the production application, and a summary of tester feedback is ready |
| Reproduce | Export the evidence by hand into `reports/g12/closed-test.md` |
| `[unmeasured]` report | `empty-split` until 14 days have passed with at least 12 testers |

---

## 16. Artifacts and reports

| Artifact | Contents | Where | Committed |
|---|---|---|---|
| Gate reports | §4.4 JSON and a Markdown summary per check | `reports/<gate>/` | Yes |
| Gate log | Verifier decisions per work package | `reports/gate-log.md` | Yes |
| Parser corpus | Items, manifest, label log, regressions | `corpus/parser/` | Yes |
| Sync regression traces | Minimised failing scenarios | `corpus/sync/regressions/` | Yes |
| History fixtures | Synthetic local and server histories per schema version | `corpus/history/` | Yes |
| Synthetic check-in weeks | Facts and goals text | `corpus/checkins/` | Yes |
| Raw runs | Logs, traces and screenshots from failing runs | `runs/` | No (gitignored) |

Every report names the commit, the versions (Flutter, Dart, Supabase CLI, Node, parser, corpus), the seed and the duration.

---

## 17. Interfaces with other components

The names are descriptive; signatures are fixed in the work packages.

| Operation | Input | Output | Provided by |
|---|---|---|---|
| `parse` | Transcript, alternatives, context | `ParseResult` | `spotter_parser` |
| `SyncClient.push` | Eligible operations | Per-operation results | `spotter_sync` |
| `SyncClient.pull` | Cursor | Rows, next cursor, `has_more` | `spotter_sync` |
| `Transport` | A request | A response, or a fault | Interface in `spotter_sync`; faulty implementation in the Orrery |
| `ReferenceServer` | Push and pull requests | O-RM state and responses | Orrery |
| `access-gen` | Policy matrix | pgTAP file | Orrery |
| `parse-utterance` | COMPILER_PIPELINE.md §11.2 request | §11.3 response | Edge Function |
| `draft-checkin` | Member and week | Facts and drafts | Edge Function |

---

## 18. Risks and limitations

| Risk | Effect | Mitigation |
|---|---|---|
| The corpus is small and partly synthetic | G1 numbers don't describe real users | Report the source mix; add S-B items from testers; never quote G1 as real-world accuracy |
| One labeller | Label bias | Verifier flags; the label log; a second human labeller when one is available |
| The fault model misses real failures, such as storage corruption or an OS kill inside a SQLite write | Chaos passes while devices fail | Device items D6–D9; Sentry on real devices |
| Emulators differ from MIUI | End-to-end passes and the phone fails | G7 on the Mi 11X for every release |
| O-RM shares a misreading with the implementation | Both are wrong the same way | Independent sessions; Postgres mode compares the real SQL; spec review |
| Human rubric scores are subjective and few | G10b may misjudge quality | Blind scoring; a fixed rubric; edit distance in production |
| Prices, limits or model behaviour change | Costs, run sizes and eval results drift | Prices and limits recorded with their date; re-run on change |
| Groq's free plan changes or a candidate model is withdrawn | G10 can't run, or its result no longer describes production | The provider interface allows another adapter; flags stay off without a passing run for the exact pair in use |
| Patrol or Playwright flakiness | False failures | Three-in-a-row rule; traces kept in `runs/` |

---

## 19. References

| Source | Used for | Tag |
|---|---|---|
| https://supabase.com/docs/guides/local-development/testing/overview | pgTAP; `supabase test db`; the CI setup with `supabase start` | `[docs]` |
| https://supabase.com/docs/guides/database/postgres/row-level-security | RLS on every exposed table; views bypass RLS by default | `[docs]` |
| https://supabase.com/docs/guides/realtime/postgres-changes | Realtime delivery rules under RLS | `[docs]` |
| https://drift.simonbinder.eu/migrations/tests/ | Migration tests with exported schemas and the schema verifier | `[docs]` |
| https://api.flutter.dev/flutter/flutter_test/meetsGuideline.html | Accessibility guideline matchers | `[docs]` |
| https://patrol.leancode.co/ | Native dialogs and notifications in end-to-end tests | `[docs]` |
| https://github.com/ReactiveCircus/android-emulator-runner | Emulators on Ubuntu runners with KVM | `[docs]` |
| https://docs.sentry.io/platforms/dart/guides/flutter/configuration/releases/ | Releases and release health | `[docs]` |
| https://platform.claude.com/docs/en/about-claude/pricing | Claude prices for cost estimates and caps | `[docs]` |
| https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers | Capping a Claude project with its own workspace and spend limit | `[docs]` |
| https://console.groq.com/docs/rate-limits | Free-plan limits; organization-level limits; rate-limit headers | `[docs]` |
| https://console.groq.com/docs/legal/ai-policy | No multiple accounts or organizations to get around rate limits | `[docs]` |
| voice-agents `tests/groq_pacing.py`, `tests/acceptance_guards.py`, `reports/run-dec03-04-groq-market-json.py` | Pacing, the reserve-then-record ledger, day-by-day reconciliation | `[code]` |
| https://support.google.com/googleplay/android-developer/answer/14151465 | Closed-test rule; reviewer credentials | `[docs]` |
| https://support.google.com/googleplay/android-developer/answer/13327111 | Account deletion and Data safety deletion questions | `[docs]` |
| https://developer.android.com/google/play/requirements/target-sdk | Target API level 36 | `[docs]` |
| https://www.pib.gov.in/PressReleasePage.aspx?PRID=2190014&reg=3&lang=2 | DPDP rights and the 90-day response limit | `[docs]` |
