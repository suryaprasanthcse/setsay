# SPOTTER — Master Blueprint

*Manual-first strength logging ([D-004](DECISIONS.md#d-004--manual-first-logging)), an offline-first sync engine, and a coach desk where every AI draft is approved before it is sent*

| Field | Value |
|---|---|
| Status | Planning notes, written 2026-12-06. No app code exists yet. This document contains no executable code; the commands it names are checks the build will create. |
| Working name | SPOTTER is a placeholder. Play Store and trademark checks come before any public use; alternatives are in §18 (Q1). |
| Owner | Surya Prasanth R — product and design decisions, review of every change, sole committer |
| Companion specifications | [COMPILER_PIPELINE.md](COMPILER_PIPELINE.md) — speech transcript → confirmed set-log entry; the sync contract; the check-in draft pipeline · [ORRERY_SPEC.md](ORRERY_SPEC.md) — the verification harness |
| Platform targets | Android first, targeting API level 36, which Google Play requires for new apps and app updates [`[docs]`](https://developer.android.com/google/play/requirements/target-sdk). Test device: Mi 11X, Android 13 (API 33), MIUI 14. iOS is built and tested in CI only. Backend: Supabase (Postgres, Auth, Realtime, Edge Functions, Cron). Coach desk: Next.js with TypeScript. AI: a provider-neutral layer called only from Edge Functions; the default adapter uses Groq's free plan and the Claude adapter is optional (AP11). |

> **Evidence tags.** `[docs]` — stated in official documentation or an official job posting, read on 2026-12-06; every `[docs]` tag links to its page, and §19 lists them all. `[code]` — observed by reading source code. So far `[code]` items come from Surya's voice-agents repository (its Groq pacer and token ledger), read on 2026-12-06; the spikes and the build will add more. `[support, <date>]` — a written answer from a provider's support team, with its date; Surya keeps the evidence privately, `DECISIONS.md` records what it said, and it is never copied into the repo. `[unmeasured]` — a target, estimate, hypothesis or behaviour not yet measured in this project. Untagged statements are design decisions of this project.

## Contents

1. Summary
2. Problem statement
3. Scope and non-goals
4. Users
5. Operating constraints
6. Architecture
7. Data model
8. AI policy
9. Security and privacy
10. Verification gates G0–G12
11. Spikes S1–S5
12. Build plan
13. Milestones by release
14. Risk register
15. Planned repository layout
16. Demo script
17. Mapping to target roles
18. Open questions
19. References

---

## 1. Summary

SPOTTER has two surfaces, one backend and one rule.

1. The **member app** (Flutter, Android first) logs sets with a large numeric keypad. Voice is an optional shortcut when the phone supports on-device recognition. A deterministic Dart parser turns the transcript into a candidate with a confidence level per field, and the member always reviews it on a confirm card before saving. The card flags out-of-range loads and shows "Fix load to save" until the load is edited into range ([D-004](DECISIONS.md#d-004--manual-first-logging)). Logging, history and the outbox all work without a network (COMPILER_PIPELINE.md §3–10).
2. The **sync engine** moves committed entries to Supabase through an outbox with idempotency keys and two versioned database functions, `sync_push_v1` and `sync_pull_v1`. Data is append-only: an edit is a new version and a delete is a tombstone (COMPILER_PIPELINE.md §13).
3. The **coach desk** (Next.js) shows a coach's clients live and holds a review queue of weekly check-in drafts. A template or an AI model writes the draft; the coach edits, approves and sends it; every step is an audit event (COMPILER_PIPELINE.md §14).
4. The **Orrery** decides whether a release ships: a labelled parser corpus with an accuracy gate, property tests, a sync chaos tester with four invariants, access-rule tests, migration and old-release checks, UI and accessibility checks, a device checklist, and AI evals under a token cap on a free plan (ORRERY_SPEC.md).

**The rule: AI only drafts.** Nothing an AI produces counts until a person confirms it (the member, on the card) or approves it (the coach, in the review queue) (§8).

Entry lifecycle (manual entry starts at Saved, [D-004](DECISIONS.md#d-004--manual-first-logging)):

| State | Meaning | Where it counts |
|---|---|---|
| Heard | A transcript from speech recognition | Nowhere |
| Parsed | A typed candidate with a confidence level per field, from the parser and optionally an AI suggestion | Nowhere; shown on the card only |
| Saved | The member pressed Save. The entry is written locally with a 5-second undo bar; its outbox operation is not yet eligible to send | Local history, marked "undo" |
| Committed | The undo window ended; the outbox operation is eligible to send | Local history |
| Synced | The server applied the operation and assigned it a `server_seq` | Server, coach desk, every device of the member |

Check-in lifecycle:

| State | Written by | Visible to the member |
|---|---|---|
| Generated | Template, or an AI model when enabled | No |
| Opened, edited | Coach | No |
| Approved | Coach | No |
| Sent | Coach action; a server function copies the approved text to the member-visible table | Yes |
| Rejected | Coach, with a reason | No |

---

## 2. Problem statement

### 2.1 Logging between sets is clumsy

- Between sets, hands are busy and rest is short. Typing reps and loads into a form is slow, so many lifters log late, in a notes app, or not at all `[unmeasured]`.
- Gyms in basements often have weak or no mobile signal `[unmeasured]`, so a logger that needs the network fails exactly where it is used.
- Lifters in India often say numbers in Indian-English forms such as "three into eight" or "eighty kilo" `[unmeasured]`. A parser that only knows "3x8 @ 80kg" misreads them.

### 2.2 Coaches can't see what clients did, and check-ins take time

- Independent coaches commonly run clients over messaging apps and spreadsheets `[unmeasured]`, so training data arrives late and unstructured.
- A weekly check-in is mostly a summary of numbers plus judgement. An AI can draft the summary, but an unreviewed AI message to a client can carry wrong numbers or advice the coach would never give.

### 2.3 What SPOTTER must prove

SPOTTER is also evidence for the roles in §17. It must show, with reports rather than claims:

- a mobile app built, tested and delivered to real testers;
- work across client, API, database and authentication;
- compatibility across app versions and historical records;
- AI that drafts under human approval, with an audit history.

---

## 3. Scope and non-goals

**In scope (v1)**

- Member app on Android, solo-first: fully usable with no coach. Linking to a coach by invite code is optional.
- Manual entry with a large numeric keypad. Optional on-device voice capture when the phone offers it, with a confirm card before saving ([D-004](DECISIONS.md#d-004--manual-first-logging)).
- Strength sets: exercise, sets, reps, load in kg or lb, bodyweight with optional added load, RPE or RIR, and an each-side flag (COMPILER_PIPELINE.md §4–8).
- Offline-first local store, outbox sync, version gate.
- Coach desk: client list, live timeline, SVG charts each backed by an accessible table, review queue, audit history, public changelog, public account-deletion page.
- Weekly check-in drafts: a template draft always; an AI draft when enabled.
- Data export and in-app account deletion.
- Distribution: GitHub Releases and Firebase App Distribution; Google Play closed testing after v1.0.0.
- iOS: compile and simulator tests in CI.

**Out of scope (v1)**

- iOS devices, TestFlight and the App Store.
- Cardio, distance and timed sets (planks, carries). Supersets and circuits as structures; each set is logged on its own.
- Programme design, nutrition, chat, payments, push notifications, wearables and Health Connect.
- Tamil, Hindi and code-mixed speech. They are refused in v1 and measured in the corpus, so v2 can be planned from data.
- A member web app, coach teams, more than one coach per member.
- Medical, injury or diet advice in drafts (§8, AP10).
- Storing or uploading voice audio — in any version.

---

## 4. Users

| User | Goal | Surface | Can do | Never sees |
|---|---|---|---|---|
| Member | Log sets fast, see progress, get coach feedback | Member app | Log with the keypad or use the optional voice shortcut and confirm its result ([D-004](DECISIONS.md#d-004--manual-first-logging)); edit and delete own sets; export; delete account; link to one coach; read sent check-ins | Drafts; other members' data; coach notes |
| Coach | See what clients did; send weekly check-ins with less effort | Coach desk | Read linked clients' sets; review, edit, approve, send or reject drafts; keep private notes; read audit history | Unlinked members; members' email addresses |
| Demo coach | Show the coach workflow when no real coach has joined | Coach desk, seeded account | Everything a coach can do, over synthetic members only | Any real member |
| Play reviewer | Review the app for Google Play | Member app, reviewer account | Everything a member can do, over synthetic data | Real data |
| Operator (Surya) | Run the service | Scripts with the service role, never inside an app | Migrations, flags, client policy, deletion audits | — |

The demo coach's members are synthetic and labelled "Sample client" in the interface. Coaches see a member's display name and timezone, never the email address.

---

## 5. Operating constraints

| Area | Constraint | Consequence in this plan |
|---|---|---|
| Machine | Windows 11 only, no Mac. C: has about 56 GB free; D: is a slow USB drive | SDKs, Gradle and pub caches stay on C:. No local Android emulator; emulators run in CI. Local Docker for Supabase is optional and decided in S4 |
| Phone | Mi 11X, Android 13 (API 33), MIUI 14 | The only physical device. MIUI behaviour is spiked (S1, S2); behaviour introduced in Android 14–16 is tested on CI emulators (S3) |
| iOS | No Mac, no paid Apple account | iOS means `flutter build ios --simulator` and simulator tests on GitHub's macOS runners; standard GitHub-hosted runners are free in public repositories [`[docs]`](https://docs.github.com/en/billing/concepts/product-billing/github-actions) |
| AI budget | $0. Claude Pro includes no API credits: monthly API credits come only with Max, Ultra and Team plans; Free, Pro and Enterprise plans aren't eligible [`[docs]`](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers). Paying per use is a last resort | The AI layer is provider-neutral (AP11). Its default adapter runs on Groq's free plan, where a request over a limit gets HTTP 429 [`[docs]`](https://console.groq.com/docs/rate-limits); the paid Developer plan needs a payment method [`[docs]`](https://console.groq.com/docs/billing-faqs), and SPOTTER's account never has one. G10 runs on that free plan under a token cap per run. The Claude adapter makes live calls only if a one-time $5 prepaid top-up is approved (Q13). Claude Code under Pro is for building only, within Pro's usage limits |
| Other spend | None planned. Play Console registration only when the Play milestone starts | GitHub with a public repository; Supabase Free; Firebase Spark, where App Distribution is no-cost and no payment method is needed [`[docs]`](https://firebase.google.com/pricing); Sentry's free plan `[unmeasured: limits checked before G8]` |
| Schedule | No calendar deadlines: each release ships when its gates pass. Wed 9 Dec 2026, 20:30–22:00 IST is blocked for the AgntID finalist demo. An invitation to a General Machines live call takes priority over SPOTTER for one day | Milestones are defined by gates, not dates (§12.4, §13) |
| Claims | Never claim experience, employment, users or results that don't exist. Every number in a public README is measured and links to the report that produced it | Demo and README rules (§16); the role mapping states gaps (§17.4) |
| Commits | Surya commits as sole author, with no Co-Authored-By trailers; AI use is disclosed in the README | Agents never commit or push |

Disk budget on C:, all `[unmeasured]` until G0:

| Item | Estimate |
|---|---|
| Flutter SDK and pub cache | 3–4 GB |
| Android Studio, Android SDK (no emulator images) and Gradle cache | 10–12 GB |
| Node and coach-desk dependencies | about 1 GB |
| Docker and the local Supabase images, only if S4 chooses them | 5–8 GB |
| Headroom kept free | at least 15 GB |

---

## 6. Architecture

### 6.1 Components

| ID | Component | Responsibility | Runs in | Specification |
|---|---|---|---|---|
| C1 | Member app | Keypad logging, optional voice capture and confirm card ([D-004](DECISIONS.md#d-004--manual-first-logging)), history, settings, consent, export, deletion, diagnostics | Android (Flutter) | §4; COMPILER_PIPELINE.md §3, §10 |
| C2 | `spotter_parser` | Normalise, lex, parse, lower, type, resolve exercises, refuse; pure Dart with no Flutter dependency | Member app; Orrery | COMPILER_PIPELINE.md §4–9, §12 |
| C3 | Local store | Drift (SQLite): local versions, outbox, sync state, caches | Member app | §7.3 |
| C4 | `spotter_sync` | Outbox, push and pull client, conflict rule, version gate, backoff; pure Dart with an injected transport | Member app; Orrery | COMPILER_PIPELINE.md §13 |
| C5 | Database | Tables, RLS policies, `sync_push_v1`, `sync_pull_v1`, the send, export and deletion functions | Supabase Postgres | §7, §9; COMPILER_PIPELINE.md §13–14 |
| C6 | Auth | Email one-time code; a password account for the Play reviewer | Supabase Auth | §9.3 |
| C7 | `parse-utterance` | AI parse fallback through the provider interface, with structured output, token caps and the ledger | Supabase Edge Function | COMPILER_PIPELINE.md §11 |
| C8 | `draft-checkin` | Weekly facts, template draft, optional AI draft | Edge Function, called by Supabase Cron | COMPILER_PIPELINE.md §14 |
| C9 | `account` | Export and account deletion with the service role | Edge Function | §9.7 |
| C10 | Coach desk | Client list, live timeline, charts, review queue, audit history, changelog, public deletion page | Next.js (App Router, TypeScript) | §4, §16 |
| C11 | Observability | Sentry in the app, the coach desk and the Edge Functions; one request ID per sync call | Sentry | §9.8 |
| C12 | CI/CD | Builds, tests, gates, releases, distribution | GitHub Actions | §10, §13 |
| C13 | Orrery | Verification harness | Developer machine; CI | ORRERY_SPEC.md |

### 6.2 Deployment topology

- **Supabase projects.** `spotter-dev` for development and seeded demo data, and `spotter-pilot` for testers, both on the Free plan. Supabase pauses Free-plan projects with low activity over a 7-day period [`[docs]`](https://supabase.com/docs/guides/platform/free-project-pausing). S4 confirms the Free-plan project limit `[unmeasured]`, how real use keeps the pilot awake, and the restore steps.
- **Database in CI.** CI runs `supabase start` and `supabase test db` on GitHub-hosted Ubuntu runners, the setup Supabase's own CI example uses [`[docs]`](https://supabase.com/docs/guides/local-development/testing/overview). On the Windows machine Docker is optional because of disk space (S4); without it, development uses `spotter-dev`.
- **Coach desk hosting.** A Next.js deployment on a free host whose terms fit a free pilot, chosen in WP13 (Q9).
- **Distribution.** GitHub Releases carry the signed APK and its checksums. Firebase App Distribution delivers pre-release builds to trusted testers [`[docs]`](https://firebase.google.com/docs/app-distribution/android/distribute-console). The Play internal and closed tracks start at the Play milestone.
- **Secrets.** The publishable Supabase key ships in the apps. The service-role key, the Groq API key, the Anthropic key (only if Q13 is approved) and the Sentry auth token live only in Supabase secrets and GitHub Actions secrets. Local function secrets live in `supabase/functions/.env`, which must be gitignored [`[docs]`](https://supabase.com/docs/guides/functions/secrets); the repository's `.gitignore` covers it.

### 6.3 Diagram

Both logging paths share the local Save step ([D-004](DECISIONS.md#d-004--manual-first-logging)).

```text
 MEMBER APP (Flutter, Android)                                COACH DESK (Next.js)
 +--------------------------------------------------+        +------------------------------+
 | Main path: exercise -> keypad -> Save            |        | clients | timeline (live)    |
 | Optional voice: on-device speech -> parser       |        | review queue: draft -> edit  |
 |  -> confirm card (check flagged values) -> Save  |        |   -> approve -> send         |
 |       | required field low, online, opted in      |        | audit history | changelog    |
 |       +----> parse-utterance (Edge Function) -----+---+    +--------------+---------------+
 |  Save -> one Drift transaction: version + outbox  |   |                   | Realtime
 |  spotter_sync: push, pull, backoff, version gate  |   |                   | (INSERT/UPDATE,
 +------------------------+-------------------------+   |                   |  RLS-filtered)
                          | sync_push_v1 / sync_pull_v1 |                   |
                          v                             v                   v
 +------------------------------------ SUPABASE ---------------------------------------+
 | Auth (email code)  Postgres + RLS: set_versions, sync_ops, checkin_drafts,           |
 |                    checkins_delivered, audit_events, ai_calls, flags, client_policy  |
 | Edge Functions: parse-utterance | draft-checkin | account (export, deletion)          |
 | Cron (pg_cron): weekly draft-checkin                                                  |
 +--------------------------------------+------------------------------------------------+
                                        | structured-output calls, server-side only
                                        v
        AiProvider: Groq free plan (default) | Claude API (optional, Q13) | fake (CI)

 Sentry: app + desk + functions, tagged by release; one x-request-id per sync call
```

### 6.4 Data flows

**F1 — log offline.** Pick an exercise → enter sets, reps and load on the keypad → Save. The optional voice shortcut goes through on-device recognition → parser → confirm card → Save. An out-of-range load holds Save until edited into range ([D-004](DECISIONS.md#d-004--manual-first-logging)). One Drift transaction writes the local version and its outbox operation; the operation becomes eligible to send when the 5-second undo window ends (COMPILER_PIPELINE.md §13.1). No network is involved.

**F2 — sync.** When the app is in the foreground and online, `spotter_sync` sends eligible operations in batches to `sync_push_v1`, then pulls with `sync_pull_v1` from its cursor until `has_more` is false (COMPILER_PIPELINE.md §13.3–13.4).

**F3 — AI parse fallback.** If the parse leaves a required field low or refuses with an ambiguity code, and the member has opted in, the flag is on and the caps allow it, the app calls `parse-utterance`. The suggestion merges into the card without overriding high-confidence fields (COMPILER_PIPELINE.md §11).

**F4 — weekly check-in.** Cron calls `draft-checkin` weekly. It computes the week's facts, writes a template draft and, when enabled, a Claude draft. The coach edits and approves; sending copies the approved text to `checkins_delivered`; each step is an audit event (COMPILER_PIPELINE.md §14).

**F5 — export and deletion.** Export returns all member-scoped rows as JSON. Deletion removes every member-scoped row and the auth user, then writes a receipt with no personal data (§9.7).

**F6 — release.** A release-please tag builds a signed APK, attaches it and its checksums to a GitHub Release, creates the Sentry release and uploads the build to Firebase App Distribution (§13, G8).

### 6.5 Failure handling

| Condition | Member app | Server or coach desk |
|---|---|---|
| On-device recognizer unavailable, or microphone permission denied | The keypad remains available. A banner explains why the voice shortcut is unavailable ([D-004](DECISIONS.md#d-004--manual-first-logging)) | — |
| Recognizer returns nothing | "Didn't catch that"; retry voice or use the keypad ([D-004](DECISIONS.md#d-004--manual-first-logging)) | — |
| Parser refusal | Card shows the refusal message and pre-fills what it could | — |
| AI fallback off, over a cap, rate-limited, timed out or refused | Card shows the parser's result only, with "AI unavailable" | `ai_calls` row; one Sentry warning a day when a daily limit or cap is reached |
| Offline | Operations queue; the sync pill shows "N queued" | — |
| Some operations rejected | Each rejected set shows a badge with the reason in history | Per-operation result codes (COMPILER_PIPELINE.md §13.3) |
| App build below the minimum supported build | Update screen; sync pauses; local logging continues | `upgrade_required`, no writes |
| 429 or 5xx | Exponential backoff with jitter, capped at 15 minutes | — |
| Supabase project paused | Sync status "server asleep"; data stays on the phone | Restore runbook from S4 |
| Draft generation fails, or the AI flag is off | — | The template draft stands |
| Deletion job fails midway | — | The job is idempotent and re-runs; the receipt is written only on completion |
| Sentry unreachable | No effect | No effect |

---

## 7. Data model

### 7.1 Principles

1. **Append-only versions.** A logged set is an entity identified by a UUID generated on the phone. Every change, including a delete, is a new version row identified by its `op_id`. Normal operation never updates or deletes a version row.
2. **Tombstones are final.** A delete is a version with `is_tombstone = true`. Once a tombstone is applied, later versions of that entity are rejected. Undo exists only on the phone, within 5 seconds, before the delete leaves it.
3. **Integer storage.** Loads are integer grams stored with the unit the member used; RPE is stored in tenths. No floating-point values are stored.
4. **Server order without gaps.** Each version gets a `server_seq` from one sequence, drawn while holding a per-member advisory lock, so pulling by cursor never skips a row (COMPILER_PIPELINE.md §13.4) `[unmeasured]`.
5. **Drafts are physically separate.** Drafts live in `checkin_drafts`, which has no member policy at all; members read only `checkins_delivered`. A policy mistake on drafts therefore cannot reach a member (I4).
6. **Audit is append-only.** `audit_events` accepts inserts through server functions and triggers only, and no role may update or delete it. The single exception is account deletion (§9.7).
7. **No raw AI text in logs.** `ai_calls` stores hashes, token counts and outcome codes, never prompts or responses.

### 7.2 Server tables

| Table | Key | Main columns | Written by | Read by (RLS) | Mutability |
|---|---|---|---|---|---|
| `profiles` | `user_id` | role (member or coach), display name, preferred unit, timezone, AI consent flags, age confirmation | Owner | Owner; a linked coach reads display name and timezone | Owner updates |
| `coach_links` | (`coach_id`, `member_id`) | status (invited, active, revoked), invite-code hash | Member accepts; either side revokes | Both parties | Status changes, each audited |
| `exercises` | `exercise_id` | canonical name, aliases, equipment, `owner_id` (null for the catalog) | Catalog by migration; custom by the owner | Everyone (catalog); owner (custom) | Owner edits custom rows |
| `set_versions` | `op_id` | `entity_id`, `version_no`, `base_op_id`, `member_id`, `exercise_id`, `performed_at`, `set_index`, `reps`, `load_g`, `unit_entered`, `bodyweight`, `added_load_g`, `rpe_tenths`, `rir`, `each_side`, `source`, `parser_version`, per-field `confidence`, `is_tombstone`, `server_seq`, `received_at` | `sync_push_v1` only | Owner; linked coach | Append-only |
| `sync_ops` | `op_id` | `member_id`, `result`, `server_seq`, `received_at` | `sync_push_v1` | Owner | Append-only |
| `checkin_drafts` | (`draft_id`, `version_no`) | member, coach, `week_start`, origin (template, ai or coach), body, `facts_hash`, model id, prompt version, input hash, state | `draft-checkin`; coach edits add versions | Linked coach only | Versions append-only; state changes audited |
| `checkins_delivered` | `checkin_id` | member, coach, `week_start`, approved body, sent at, source draft and version, `server_seq` | `send_checkin` only | Member and linked coach | Append-only |
| `coach_notes` | `note_id` | coach, member, body | Coach | That coach | Coach edits |
| `audit_events` | `event_id` | time, actor, actor role, subject member, entity type and id, action, structured details with no free text, `server_seq` | Server functions and triggers | Coach (own clients); member (own events) | Append-only |
| `ai_calls` | `call_id` | purpose, model id, prompt version, input hash, output hash, input and output tokens, estimated cost, latency, stop reason, outcome | Edge Functions | Operator | Append-only |
| `ai_budget` | (`day`, `purpose`, `scope`) | calls, estimated cost | Edge Functions | Operator | Counter |
| `feature_flags` | `key` | enabled, updated at, updated by | Operator | Everyone | Operator |
| `client_policy` | `platform` | minimum supported build, latest build, message | Operator | Everyone | Operator |
| `deletion_receipts` | `receipt_id` | keyed hash (HMAC) of the user id, requested at, completed at | `account` function | Operator | Append-only |

### 7.3 Local tables (Drift)

| Table | Purpose |
|---|---|
| `local_set_versions` | The member's versions plus a local status: saved (undo available), committed, synced, or rejected with a reason |
| `outbox` | One row per operation: `op_id`, entity id, version number, base, canonical payload and its hash, created at, eligible at, attempts, last error |
| `sync_state` | Pull cursor, last push and pull times, schema version, the last `upgrade_required` message |
| `exercise_cache` | Catalog and custom exercises with aliases, for the parser |
| `inbox` | Delivered check-ins |
| `flag_cache` | Flags and client policy with their fetch time |

### 7.4 Derived values

- **Current set.** The winning version of an entity under the conflict rule (COMPILER_PIPELINE.md §13.5), unless a tombstone exists.
- **Estimated one-rep max.** Epley, `load × (1 + reps / 30)`, for sets of 1–12 reps only. Shown as an estimate, never as a measured maximum.
- **Personal record.** A current set whose estimated one-rep max exceeds every earlier current set of the same exercise.
- **Weekly facts.** Sessions, sets, total reps, tonnage, top set and estimated one-rep max per exercise, records, and adherence to the coach's planned sessions (COMPILER_PIPELINE.md §14.2).

### 7.5 Retention

| Data | Kept until |
|---|---|
| Set versions, check-ins, notes, links | Account deletion |
| Audit events about a member | Account deletion, together with the member's data |
| `ai_calls` | 180 days `[unmeasured: chosen value, confirmed in Q6]` |
| Sentry events | Sentry's plan retention `[unmeasured]` |
| Deletion receipts | Indefinitely; they hold no personal data |

---

## 8. AI policy

| ID | Rule |
|---|---|
| AP1 | **AI only drafts.** For members, an AI suggestion fills only fields the parser left missing or low. It never overrides a high-confidence parser field, and a field it fills is shown at medium confidence at most, with an AI badge. Save is always the member's action. For coaches, a draft is never sent without the coach's approval, and no AI path can write to `checkins_delivered`. |
| AP2 | **Provenance.** Every AI call records the adapter, the model id, the prompt version, a SHA-256 hash of the canonical input, an output hash, the provider's finish reason, reserved and reported token counts, estimated cost ($0 on a free plan) and latency in `ai_calls`. Every AI draft carries its model id and prompt version, and the coach desk shows them. |
| AP3 | **Kill switches.** `ai_parse_fallback` and `ai_checkin_drafts` in `feature_flags`. Off means parser-only and template-only. Clients re-read flags on every sync and at most every 5 minutes while open `[unmeasured]`. |
| AP4 | **Token and spending caps.** (a) The provider's own limit is the outer bound. On Groq's free plan a request over a limit is refused with HTTP 429 [`[docs]`](https://console.groq.com/docs/rate-limits) rather than billed, and the account carries no payment method. If the Claude adapter is enabled (Q13), it gets its own workspace with a spend limit [`[docs]`](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers) and a prepaid balance with auto-reload off. (b) Daily caps in `ai_budget`: calls per member and tokens globally, reserved atomically before each call from a worst-case token bound (COMPILER_PIPELINE.md §11.8). (c) A hard token cap per model per eval run (ORRERY_SPEC.md §14.4). Reaching any cap behaves exactly like the kill switch. |
| AP5 | **Template fallback.** Every check-in has a template draft before any AI draft exists. If the AI fails, is switched off or is over budget, the template stands. |
| AP6 | **Consent and minimisation.** Members opt in to AI parsing and coaches opt in to AI drafts; both are off by default. Inputs carry no names, email addresses or contact details; a member appears only as "the client". Transcripts are never stored on the server; only their hash is logged. |
| AP7 | **Model choice by evaluation.** Candidates are (adapter, model) pairs. The default candidates are Groq's `openai/gpt-oss-20b` and `openai/gpt-oss-120b`, the only models with strict structured outputs there [`[docs]`](https://console.groq.com/docs/structured-outputs), both listed as production models [`[docs]`](https://console.groq.com/docs/models). Claude Haiku 5.5 ($0.10 per million input tokens for prompts up to 100,000 tokens, $0.50 per million output tokens) and Claude Opus 5.5 ($4 and $20) [`[docs]`](https://platform.claude.com/docs/en/about-claude/pricing) join only after Q13. G10 picks one pair per purpose (ORRERY_SPEC.md §14.5); the decision and its report go in `DECISIONS.md`. |
| AP8 | **Structured outputs only.** Every adapter asks for JSON matching a schema in which every property is required and no extra property is allowed. On Groq that is strict mode, whose constrained decoding never produces invalid JSON [`[docs]`](https://console.groq.com/docs/structured-outputs); on Claude it is `output_config.format` [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs). Groq doesn't support streaming with structured outputs [`[docs]`](https://console.groq.com/docs/structured-outputs), so AI calls don't stream. A refusal or a cut-off output means no suggestion, because such output may not match the schema or may be incomplete [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs). The caller re-validates every response and checks numeric bounds after decoding: a provider's guarantee is checked, not trusted. |
| AP9 | **Measured, not claimed.** AI quality numbers appear in public only from G10 reports, and the production edit-distance metric only as measured. |
| AP10 | **No medical advice.** Drafts discuss training data only. The prompt forbids diagnosis, injury treatment and diet advice; a draft that fails the content check is discarded and the template stands (ORRERY_SPEC.md §14.2). |
| AP11 | **One interface, several adapters.** Edge Functions reach AI only through `AiProvider` (COMPILER_PIPELINE.md §11.10), with adapters `groq` (default), `claude` (optional) and `fake` (recorded responses for CI and tests). Changing adapter or model is configuration (`AI_PROVIDER`, `AI_PARSE_MODEL`, `AI_DRAFT_MODEL`) plus a passing G10 run for that exact pair. Every live call goes through the token ledger (COMPILER_PIPELINE.md §11.11), whose reserve-then-record rules come from the voice-agents ledger `[code]` (voice-agents `tests/acceptance_guards.py`). |
| AP12 | **Provider gate.** An AI flag can be on for a real member or coach only when all four hold: (1) the provider's terms for the plan in use allow serving a public app's users, with the evidence in `DECISIONS.md`; (2) the relevant G10 part (G10a for `ai_parse_fallback`, G10b for `ai_checkin_drafts`) has passed for the (adapter, model) pair in use; (3) for Groq, Zero Data Retention is on for the organization; (4) the privacy notice names the provider and where it stores data (for Groq, the United States). Condition (1) is met for Groq's free plan, within the Services Agreement and the rate limits (Q14, settled 2026-12-06). Claude stays gated on Q13. Until all four hold for a flag, its AI path runs only for the reviewer and demo accounts over synthetic data. |

---

## 9. Security and privacy

### 9.1 Access control

- RLS is enabled on every table in an exposed schema. A table without RLS is readable and writable by any role with a grant on it [`[docs]`](https://supabase.com/docs/guides/database/postgres/row-level-security). A pgTAP catalog check enforces this (G4).
- The service-role key bypasses RLS [`[docs]`](https://supabase.com/docs/guides/database/postgres/row-level-security). It is used only inside Edge Functions and operator scripts.
- Views are created with `security_invoker = true`, because Postgres views bypass RLS by default [`[docs]`](https://supabase.com/docs/guides/database/postgres/row-level-security).
- `sync_pull_v1` is `SECURITY INVOKER`, so RLS decides what it returns. Writes that must bypass a member's direct privileges go through a short allowlist of `SECURITY DEFINER` functions with explicit actor checks and a fixed `search_path`: `sync_push_v1`, `send_checkin`, the audit trigger function, and the export and deletion helpers. No role has direct INSERT on `set_versions`, `checkins_delivered` or `audit_events`. The catalog check fails on any definer function outside the allowlist.
- Realtime sends an INSERT or UPDATE only to subscribers whose role can read the row, but it cannot apply RLS to DELETE events [`[docs]`](https://supabase.com/docs/guides/realtime/postgres-changes). Normal operation therefore never deletes from a published table, because tombstones are inserts. The publication contains only `set_versions`, `checkin_drafts` and `checkins_delivered`. Account deletion does issue DELETEs; what other subscribers receive then is probe P-14.

### 9.2 Secrets

- Publishable key in the apps; every other secret in Supabase secrets or GitHub Actions secrets (§6.2).
- The `.gitignore` covers env files, keystores, key properties, Firebase service files and Sentry auth files.
- CI runs a secret scan on every pull request (C-PR3).

### 9.3 Authentication

- **Members and coaches** sign in with an emailed one-time code. Supabase's "sign in with OTP" call sends a magic link by default; the email template decides whether the user gets a link or a code [`[docs]`](https://supabase.com/docs/guides/auth/auth-email-passwordless). SPOTTER's template sends a code, so the app needs no deep-link handling.
- **Play reviewers** must be given working login credentials when an app requires sign-in [`[docs]`](https://support.google.com/googleplay/android-developer/answer/14151465). They can't receive our emails, so a reviewer account signs in with an email and password over synthetic data. Only that account has a password; whether other accounts are thereby unable to use password sign-in is probe P-16.
- **Age.** Sign-up requires confirming the user is 18 or older. The DPDP framework requires verifiable consent before processing children's personal data [`[docs]`](https://www.pib.gov.in/PressReleasePage.aspx?PRID=2190014&reg=3&lang=2); SPOTTER is not offered to minors.

### 9.4 DPDP Act and Rules

The government's summary of the DPDP Rules, 2025 [`[docs]`](https://www.pib.gov.in/PressReleasePage.aspx?PRID=2190014&reg=3&lang=2) states:

- an 18-month phased compliance timeline;
- standalone, clear and simple consent notices that explain the specific purpose of collection;
- after a personal-data breach, prompt plain-language notice to the affected individuals;
- verifiable consent before processing children's data;
- rights to access, correct, update and erase personal data, and to nominate someone to exercise them, with requests answered within 90 days at most.

SPOTTER builds to all of these from v0.1.0 rather than waiting for the phase-in:

- a separate consent screen for each purpose: account and logging, AI parsing, AI drafts, crash reporting;
- access through export, correction through editing, erasure through account deletion, and a contact address for nominations and grievances;
- a breach runbook (`docs/runbooks/breach.md`, WP16);
- rights requests answered within 7 days, well inside the 90-day maximum.

Which obligation applies from which date is open question Q5.

### 9.5 Google Play

- **Data safety form,** including the data-deletion questions every developer must now complete [`[docs]`](https://support.google.com/googleplay/android-developer/answer/13327111).
- **Account deletion.** An app that allows account creation must provide an in-app path to delete the account and its data, and a web link where users can request deletion [`[docs]`](https://support.google.com/googleplay/android-developer/answer/13327111). The coach desk hosts the public deletion page.
- **Reviewer credentials** (§9.3).
- **Target API level 36** for new apps and updates [`[docs]`](https://developer.android.com/google/play/requirements/target-sdk).
- **Closed test.** A personal developer account created after 13 November 2023 needs a closed test with at least 12 testers opted in continuously for 14 days before it can apply for production access; review usually takes seven days or less [`[docs]`](https://support.google.com/googleplay/android-developer/answer/14151465) (G12).

### 9.6 Data inventory

| Data | Stored where | Purpose | Shared with | Kept until |
|---|---|---|---|---|
| Email address | Supabase Auth | Sign-in | No one; coaches see display names only | Account deletion |
| Display name, unit, timezone | `profiles` | Display, unit conversion, weekly boundaries | Linked coach (display name, timezone) | Account deletion |
| Set logs | `set_versions`; the phone | Core function | Linked coach | Account deletion |
| Voice audio | Never stored by SPOTTER | Recognition on the phone | Stays on the phone in v0.1.0. Online recognition waits for S1b (Q7, [D-004](DECISIONS.md#d-004--manual-first-logging)) | Not kept |
| Transcripts | Phone memory while the card is open | Parsing | The configured AI provider (Groq by default; Anthropic only if Q13 is approved), only when the member opted in to AI parsing and the fallback runs | Discarded when the card closes; only a hash is kept in `ai_calls` |
| Check-ins and coach notes | `checkin_drafts`, `checkins_delivered`, `coach_notes` | Coaching | The configured AI provider receives the week's facts and the coach's goals text when AI drafts are on | Account deletion |
| Crash reports | Sentry | Reliability | Sentry | Sentry's retention `[unmeasured]` |
| AI call metadata | `ai_calls` | Cost and quality control | No one | 180 days |

Groq doesn't retain inference inputs by default. It may log them for up to 30 days for reliability and abuse checks unless Zero Data Retention is switched on, which any customer can do, and the customer data it does keep is stored in the United States [`[docs]`](https://console.groq.com/docs/your-data). Zero Data Retention is switched on before any member data reaches Groq, and the privacy notice names Groq and the United States (Q6, AP12).

### 9.7 Export and deletion

- **Export.** The `account` function, called with the member's token, returns JSON containing every member-scoped row (profile, set versions, delivered check-ins, the member's own audit events, links) with a schema version. The app hands the file to the Android share sheet. C-PR2 checks completeness.
- **Deletion.** Started in the app (re-confirmed with an emailed code) or from the public web page (email-code verification). The function, with the service role:
  1. revokes coach links;
  2. deletes every member-scoped row in every table, including drafts, notes and audit events about the member;
  3. deletes the auth user;
  4. writes a `deletion_receipts` row holding only a keyed hash of the user id.

  The job is idempotent. C-PR1 checks it end to end.

### 9.8 Observability and privacy

- Sentry events and breadcrumbs carry no transcripts, set values or email addresses. The user context is a random install id, and default personal-data collection is switched off `[unmeasured: exact SDK option]`.
- Every sync call carries an `x-request-id`, logged by the app and the database functions, so a problem can be traced from app to function to database without personal data.
- Sentry release health tracks adoption, crash rate and session data per release [`[docs]`](https://docs.sentry.io/platforms/dart/guides/flutter/configuration/releases/). Crash-free sessions is the production number SPOTTER reports, and only as measured.

---

## 10. Verification gates G0–G12

All thresholds are targets `[unmeasured]` until their first report. A "report" is a file under `reports/` written by the named command; ORRERY_SPEC.md §4 defines commands, exit codes and the `[unmeasured]` report format.

| Gate | What it checks | Pass criterion | Command or check | Required for |
|---|---|---|---|---|
| G0 | Toolchain and skeleton: Windows toolchain, both CI builds, the app on the Mi 11X | (1) `flutter doctor -v` reports Flutter and the Android toolchain with no errors and lists the Mi 11X as connected; the Visual Studio item may fail, because it only matters for Windows desktop apps. (2) The `android-build` and `ios-build` jobs of workflow `ci` are green on the same commit. (3) That commit's debug build runs on the Mi 11X, and its diagnostics screen shows the commit SHA. (4) The Flutter SDK, Android SDK and Gradle and pub caches are on C: | `flutter doctor -v`; `gh run list --workflow ci --branch main --limit 1 --json conclusion,headSha`, then `gh run view <id> --json jobs`; `flutter run -d <mi11x-id>`; `adb shell getprop ro.product.model` and `adb shell getprop ro.build.version.release`; everything recorded in `reports/g0/G0.md` | Everything |
| G1 | Parser accuracy on the labelled corpus (ORRERY_SPEC.md §5) | On the frozen test split: entry exact match ≥ 0.90; sets and reps accuracy ≥ 0.97; load accuracy ≥ 0.95; high-confidence error rate ≤ 0.5 % with zero high-confidence load errors; refusal recall ≥ 0.95; false-refusal rate ≤ 0.05; exact match on items tagged `indian-english` ≥ 0.85 | `orrery parser-eval --corpus corpus/parser/v1 --split test` | v0.1.0 |
| G2 | Parser properties (ORRERY_SPEC.md §6) | 0 failures across 10,000 generated cases per property on every pull request and 1,000,000 cases nightly; the P1 time bound met | `orrery parser-props --cases 10000 --seed <seed>`; nightly with `--cases 1000000` | v0.1.0 |
| G3 | Sync invariants I1–I4 under network chaos (ORRERY_SPEC.md §7) | 0 invariant violations in 10,000 in-memory scenarios (three seeds) and 200 scenarios against local Postgres; 0 open regression traces | `orrery sync-chaos --mode memory --scenarios 10000 --seed <seed>`; `orrery sync-chaos --mode postgres --scenarios 200 --seed <seed>` | v0.1.0 (I1–I3); v0.2.0 (I4) |
| G4 | Access rules (ORRERY_SPEC.md §8) | Every policy-matrix case passes; 0 catalog violations (RLS off, a view without `security_invoker`, a definer function outside the allowlist, any member policy on drafts); the Realtime visibility check passes | `supabase test db`; `orrery realtime-check` | v0.1.0 (member tables); v0.2.0 (coach tables) |
| G5 | Migrations and old-release compatibility (ORRERY_SPEC.md §9) | Every local schema version migrates to the current one and passes its data checks; server migrations replay from empty and every history fixture passes its invariant queries; the previous release's sync client passes its scenarios against the current schema, and a build below the minimum gets `upgrade_required` with zero writes | `flutter test test/database/migration_test.dart`; `orrery migration-replay`; `orrery compat --from-tag <previous tag>` | v0.1.0 (first two checks); v0.2.0 onward (all three) |
| G6 | Member app interface (ORRERY_SPEC.md §10) | All widget tests pass; `meetsGuideline` passes for tap-target size, tap-target labels and text contrast on every screen state; 0 golden diffs; the Patrol suites pass on API 33 and API 36 emulators | `flutter test`; `flutter test --tags golden`; CI job `e2e-android` | v0.1.0 |
| G7 | Device checklist on the Mi 11X (ORRERY_SPEC.md §11) | Items D1–D16 all PASS for the release-candidate build, recorded with its SHA and the device properties | `orrery device-check --report reports/g7/<version>.md` | Each release |
| G8 | Release artifacts (ORRERY_SPEC.md §12) | A GitHub Release with the signed APK and `SHA256SUMS`; the signing certificate matches the recorded fingerprint; three-part release notes (what changed, what was verified with links to reports, what needs a decision); a Sentry release that received the smoke event; a successful Firebase App Distribution job; `client_policy.latest_build` updated | `orrery release-check --tag <tag>` | Each release |
| G9 | Coach desk (ORRERY_SPEC.md §13) | Vitest passes; the Playwright member-to-coach flow passes three runs in a row; axe reports 0 serious or critical violations on every page; the keyboard-only path passes; first-load JavaScript on the review-queue route ≤ 200 KB gzip | `npm test`, `npx playwright test --repeat-each 3` and `npm run check:budgets`, in `apps/coach` | v0.2.0 |
| G10 | AI evals under a token cap (ORRERY_SPEC.md §14) | **G10a, parse fallback:** 100 % schema-valid responses; ≥ 60 % of the fields the parser left missing or low recovered correctly; 0 high-confidence parser fields changed; p95 latency ≤ 4 s. **G10b, drafts:** 0 invented numbers across ≥ 30 synthetic weeks; 0 content-check failures; mean human rubric score ≥ 4 of 5 over ≥ 10 drafts per model. Each run's recorded tokens ≤ its cap, its ledger reconciles, and its results are committed under `reports/g10/` | `orrery ai-eval parse --adapter groq --models `openai/gpt-oss-20b,openai/gpt-oss-120b` --cap-tokens 150000`; `orrery ai-eval drafts --adapter groq --models `openai/gpt-oss-20b,openai/gpt-oss-120b` --cap-tokens 150000` | G10a before `ai_parse_fallback` is on; G10b before `ai_checkin_drafts` is on; for real accounts, the other AP12 conditions as well. Neither blocks a release: with its flag off, the parser or the template ships alone |
| G11 | Privacy and store readiness (ORRERY_SPEC.md §15) | Deletion end to end leaves 0 member-scoped rows plus a receipt; export holds 100 % of member-scoped rows and validates against its schema; secret and personal-data scans find nothing; the store and DPDP checklist has evidence for every item | `orrery privacy-check`; `gitleaks detect --no-banner`; `orrery pii-scan`; `orrery checklist --file reports/g11/checklist.md` | v0.1.0 (deletion, export, scans, consent screens); the Play milestone (the whole checklist) |
| G12 | Play closed test | At least 12 testers opted in continuously for at least 14 days on the closed track [`[docs]`](https://support.google.com/googleplay/android-developer/answer/14151465), evidenced from Play Console, with a summary of tester feedback | `reports/g12/closed-test.md` with the Play Console evidence | Applying for production access |

**Gate policy.**

- A pull request merges only with the per-PR subset green: unit and widget tests, the G1 and G2 smoke runs, the G3 memory smoke run (500 scenarios), G4, the secret scan, and the coach-desk unit tests when `apps/coach` changes.
- A release candidate needs every gate its release lists in §13, run on the tagged commit.
- A gate with any `[unmeasured]` check has not passed (ORRERY_SPEC.md §4.4).
- Changing a threshold is a spec change recorded in `DECISIONS.md` with its reason. It never happens in the same pull request as the code it would let through.

---

## 11. Spikes S1–S5

Spikes run before the work that depends on them, S1 and S4 first. Each writes `reports/spikes/S<n>.md`; its findings replace `[unmeasured]` tags in these documents with measured facts or new `[code]` items.

| Spike | Unknown | Method | Exit criterion | Time box | Fallback |
|---|---|---|---|---|---|
| S1 | Does offline speech recognition work on the Mi 11X? | In a throwaway branch, listen through speech_to_text with `onDevice: true` [`[docs]`](https://pub.dev/documentation/speech_to_text/latest/speech_to_text/SpeechListenOptions-class.html) after checking Android's `isOnDeviceRecognitionAvailable`; creating an on-device recognizer fails when that check is false [`[docs]`](https://developer.android.com/reference/android/speech/SpeechRecognizer). Install the English offline pack; the plugin's README points to Settings › Voice › Languages › Offline speech recognition [`[docs]`](https://pub.dev/packages/speech_to_text), and the MIUI 14 path is probe P-02. In airplane mode, speak 30 corpus phrases twice each, once in a quiet room and once over recorded gym noise. Keep transcripts as text only. Probes P-01 to P-08 | On-device recognition is available offline, and at least 80 % of phrases come back with every number correct `[unmeasured: threshold]`. The transcripts seed corpus source S-C. **Result: failed.** See [S1.md](../reports/spikes/S1.md#7-results). Fallback (b) chosen by [D-004](DECISIONS.md#d-004--manual-first-logging) | 3 h | (a) An opt-in setting for online recognition, explained in the privacy notice; (b) manual-first entry with a large numeric keypad; (c) `contextualPhrases` to bias recognition, if P-07 shows it helps |
| S2 | What do MIUI's background limits do to sync? | Release build with the outbox. Queue operations offline, put the app in the background and restore the network. Repeat with battery saver on, with autostart off, after swiping the app from recents, and after a reboot. Record whether any flush happens in the background. Probes P-09, P-10 | A behaviour matrix, and confirmation that foreground-only flushing still satisfies I1, which requires sync only once the app is next opened | 2 h | A banner, "Open SPOTTER to sync N sets", and in-app guidance for MIUI battery settings |
| S3 | Targeting API 36 when the only phone runs Android 13 | Run the skeleton, targeting API 36, on the Mi 11X and on CI emulators at API 33 and 36. Check edge-to-edge insets: apps targeting API 36 can't opt out [`[docs]`](https://developer.android.com/about/versions/16/behavior-changes-16). Check predictive back: on Android 16 devices it is on by default for those apps and `onBackPressed` is no longer called [`[docs]`](https://developer.android.com/about/versions/16/behavior-changes-16). Check the notification permission: a runtime permission since Android 13, with notifications off by default for new installs [`[docs]`](https://developer.android.com/develop/ui/views/notifications/notification-permission). Probes P-18 to P-21 | Screenshots at both API levels with no control under a system bar; back from the confirm card asks before discarding; the rest timer copes with a denied permission | 2 h | Inset fixes; back handling moved to the predictive-back APIs |
| S4 | How the Supabase Free plan behaves | Create `spotter-dev`. Check: definer and invoker functions with RLS (P-11); Realtime filtering of INSERT and UPDATE [`[docs]`](https://supabase.com/docs/guides/realtime/postgres-changes) and what other subscribers see on DELETE (P-14); advisory-lock ordering (P-13); Cron, which runs on pg_cron and can call Edge Functions [`[docs]`](https://supabase.com/docs/guides/cron), on the Free plan (P-15); password sign-in for the reviewer only (P-16); pausing after low activity over 7 days [`[docs]`](https://supabase.com/docs/guides/platform/free-project-pausing) and the restore steps (P-22); request headers inside SQL (P-24); the disk cost of Docker on the Windows machine | A decision table for each item and a restore runbook | 3 h | Polling instead of Realtime; a GitHub Actions schedule instead of Cron; the hosted `spotter-dev` instead of local Docker |
| S5 | Firebase App Distribution end to end | Create the Firebase project on Spark, which needs no payment method [`[docs]`](https://firebase.google.com/pricing). Upload an APK from CI; it must be signed with a debug key or the app signing key [`[docs]`](https://firebase.google.com/docs/app-distribution/android/distribute-console). Invite two testers, install on the Mi 11X under MIUI, then install an update over it. Record what moving testers to a Play-signed build will need (P-17) | A tester installs and updates a build; the steps are written down; the path to Play is understood | 2 h | A GitHub Release APK with checksums and written install steps |

---

## 12. Build plan

### 12.1 Roles

| Role | Who | Responsibilities | May not |
|---|---|---|---|
| Builder | An AI coding agent session per work package, on its own branch or worktree | Implement the work package against the cited spec sections; write its tests; report what it verified | Change gate thresholds or these specifications; commit or push; mark its own work package done |
| Verifier | A separate agent session that did not build the work package | Review the diff against the spec and its evidence tags; run the gate subset; accept or reject, with reasons | Edit builder branches |
| Human lead | Surya | Decisions and spec changes; `DECISIONS.md`; personal review of every diff touching sync, auth, RLS, deletion or AI policy; the device checklist; every commit and release | — |

No session both builds and verifies the same work package.

### 12.2 Work packages

| WP | Scope | Depends on | Spec | Exit gate |
|---|---|---|---|---|
| WP01 | Monorepo; Flutter skeleton targeting API 36; workflow `ci` with `android-build` and `ios-build`; diagnostics screen showing the commit SHA | — | §6, §15 | G0 |
| WP02 | Design tokens: one `tokens.json` generating the Dart theme and the CSS variables; base components | WP01 | §15 | Golden baseline |
| WP03 | Local store: Drift schema v1, repositories, schema export for migration tests | WP01 | §7.3 | C-M1 baseline |
| WP04 | `spotter_parser`: normaliser, lexer, grammar, lowering, typing, exercise resolution, refusals. Handle the recognizer confusions in S1 §7.3 ([D-004](DECISIONS.md#d-004--manual-first-logging)) | S1 | COMPILER_PIPELINE.md §4–9, §12 | G1, G2 |
| WP05 | Orrery parser checks: corpus tooling, `parser-eval`, `parser-props`; corpus v1 | WP04 | ORRERY_SPEC.md §5–6 | G1 and G2 runs |
| WP06 | Keypad logging and an optional voice shortcut with the S1 capture fixes, separate counts for capture failures and misrecognitions, and a confirm-card load check. Fake recognizer for tests ([D-004](DECISIONS.md#d-004--manual-first-logging)) | WP02, S1, S3; WP04 for the voice shortcut | COMPILER_PIPELINE.md §3, §10 | C-U1, C-U3 |
| WP07 | Supabase schema, RLS, `sync_push_v1`, `sync_pull_v1`, policy matrix and pgTAP | S4 | §7.2, §9.1; COMPILER_PIPELINE.md §13 | G4 |
| WP08 | `spotter_sync`: outbox, push and pull, conflict rule, version gate, backoff | WP03, WP07 | COMPILER_PIPELINE.md §13 | C-S1 smoke |
| WP09 | Sync chaos tester: memory and Postgres modes, reference model, minimiser | WP08 | ORRERY_SPEC.md §7 | G3 |
| WP10 | Member screens: Today, history, records, settings, consent, export, deletion, diagnostics | WP06, WP08 | §4, §9 | G6, G7 |
| WP11 | Release pipeline: release-please, signing, checksums, Sentry release, Firebase upload, three-part notes | WP01, S5 | §6.4 (F6) | G8 |
| WP12 | `parse-utterance` and its eval | WP04, WP07 | COMPILER_PIPELINE.md §11; ORRERY_SPEC.md §14.1 | G10a |
| WP13 | Coach desk: client list, live timeline, SVG charts with accessible tables, audit history, changelog, public deletion page | WP02, WP07 | §4, §9.5 | G9 |
| WP14 | Check-in pipeline: facts, template, `draft-checkin`, Cron, review queue, `send_checkin`, audit | WP07, WP13 | COMPILER_PIPELINE.md §14 | G4 (coach tables), G10b, C-W2 |
| WP15 | Migration replay and old-release compatibility jobs | WP07, WP08 | ORRERY_SPEC.md §9 | G5 |
| WP16 | Privacy and store: consent screens, privacy notice, data inventory, breach runbook, reviewer account, Data safety answers | WP10, WP13 | §9 | G11 |
| WP17 | README with measured claims only, demo, case study, plain-language module explainers | All | §16 | Two demo dry runs |

### 12.3 Verifier protocol

1. Check the diff against the spec sections the work package cites, including evidence tags in any documentation it changes.
2. Run the work package's gate subset and attach the reports.
3. Reject on any failing or `[unmeasured]` check, or any unexplained deviation from the spec. A deviation needs a spec change approved by the human lead.
4. Record the decision and its evidence in `reports/gate-log.md`.
5. Before each release candidate, run every gate that release requires.

### 12.4 Scheduling rules

- No calendar deadlines. A release ships when its gates pass on the tagged commit.
- Blocked: Wed 9 Dec 2026, 20:30–22:00 IST, for the AgntID finalist demo. No release candidate is cut in the two hours before it.
- An invitation to a General Machines live call pauses SPOTTER for one day.
- Spikes come before the work packages that depend on them.

---

## 13. Milestones by release

| Milestone | Ships | Gates on the tagged commit | Evidence it produces |
|---|---|---|---|
| M0 Foundations | Skeleton, CI, spike reports | G0; S1–S5 finished, or their fallbacks chosen | `reports/g0/`, `reports/spikes/` |
| v0.1.0 Member app to testers | Solo member app, sync, export and deletion; a signed APK on a GitHub Release and in Firebase App Distribution for testers | G0, G1, G2, G3 (I1–I3), G4 (member tables), G5 (C-M1, C-M2), G6, G7, G8, G11 (v0.1.0 subset). The AI parse fallback is switched on for members only if G10a has passed, Zero Data Retention is on and the privacy notice names Groq and the United States (AP12); otherwise the flag stays off | Gate reports; the number of testers who installed the build, from Firebase App Distribution `[unmeasured]` |
| v0.2.0 Coach desk | Coach desk, coach linking, weekly drafts, review queue, audit history | Every v0.1.0 gate, plus G3 (I4), G4 (coach tables), G5 (C-M3 against v0.1.0), G9. AI drafts are switched on for coaches only if G10b has passed, Zero Data Retention is on and the privacy notice names Groq and the United States (AP12); otherwise template drafts only | Playwright and axe reports; the G10 reports and model decision, if G10 has run |
| v1.0.0 | Both surfaces, hardened; the demo; the case study | Every gate G0–G11 on the release candidate; two demo dry runs | A case study with measured numbers only |
| Play closed test | A v1.x Android App Bundle on the internal track, then the closed track | G11 in full (Data safety including the deletion questions, the web deletion page, the reviewer account) and G12 | The production-access application; Google's review usually takes seven days or less [`[docs]`](https://support.google.com/googleplay/android-developer/answer/14151465) |

Applying to Supra Human is Surya's decision and can follow v0.1.0.

---

## 14. Risk register

Likelihoods are estimates `[unmeasured]`.

| Id | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| R1 | Toolchain trouble on Windows (Gradle, NDK, plugins) | Medium | High | G0 before any feature; WP01 first |
| R2 | On-device recognition may be unavailable or return wrong numbers | Medium | High | S1 failed on number accuracy on the Mi 11X. Keypad first, with the confirm card checking loads on the optional voice path ([D-004](DECISIONS.md#d-004--manual-first-logging)) |
| R3 | MIUI stops background work, so data waits on the phone | High | Medium | Sync in the foreground and on opening; S2; I1 defined as sync on the next open |
| R4 | The parser misses Indian-English phrasing | Medium | High | Keypad logging bypasses the parser ([D-004](DECISIONS.md#d-004--manual-first-logging)). Corpus tags and a per-tag threshold in G1; refusing instead of guessing |
| R5 | A sync bug loses or duplicates sets | Medium | High | Append-only model; G3 chaos; the old-release job; personal review of every sync diff |
| R6 | An RLS mistake exposes data | Medium | High | Policy matrix, catalog checks, physically separate drafts, the Realtime check (G4) |
| R7 | The Free-plan project pauses during a pilot or a demo | Medium | Medium | Real daily use; the S4 restore runbook; an in-app status message |
| R8 | No real coach joins | High | Medium | Solo-first app; a demo coach with synthetic data, labelled in every demo |
| R9 | Fewer than 12 testers stay for 14 days | Medium | Medium | Firebase distribution needs no minimum; recruit more than 12 for Play; or a Play organization account through the MSME (Q2) |
| R10 | Money is spent by accident | Low | High | No payment method on the Groq account; never move to the Developer plan, which bills per use [`[docs]`](https://console.groq.com/docs/billing-faqs); Claude only through a prepaid balance with auto-reload off (Q13) |
| R11 | AI drafts need heavy editing | Medium | Medium | Template first; the G10b rubric; edit distance measured in production |
| R12 | A DPDP or Play compliance gap | Medium | High | §9; the G11 checklist; Q5 on commencement dates |
| R13 | Agent-written code the human lead can't explain | Medium | High | Verifier protocol; personal review of sync, auth, RLS and AI diffs; module explainers (WP17) |
| R14 | Design quality is only adequate | Medium | Medium | Tokens and components first (WP02); every golden reviewed by the human lead |
| R15 | Time pulled away (General Machines, the AgntID demo, classes) | High | Medium | Milestones by gates, not dates; the cut list |
| R16 | The name conflicts with an existing app or trademark | High | Low | Q1 before any public listing |
| R17 | Groq's free plan changes, or its limits stall G10 | Medium | Medium | Limits re-read before each run [`[docs]`](https://console.groq.com/docs/rate-limits); runs resume on a later day; the provider interface allows another adapter; flags stay off without a passing run |

**Cut list,** in order, if a release slips:

1. Records and estimated one-rep max in history.
2. Realtime on the coach desk (poll instead).
3. The AI parse fallback (flag off).
4. iOS simulator tests (keep the iOS build).
5. The coach changelog page.

---

## 15. Planned repository layout

Only `README.md`, `.gitignore` and `docs/` exist today.

| Path | Contents |
|---|---|
| `apps/member/` | Flutter member app: `lib/`, `test/` (widget and golden tests), `patrol_test/` |
| `apps/coach/` | Next.js coach desk: `app/`, `components/`, `tests/` (Vitest), `e2e/` (Playwright) |
| `packages/spotter_parser/` | Pure Dart parser |
| `packages/spotter_sync/` | Pure Dart sync engine with an injectable transport |
| `packages/design_tokens/` | `tokens.json` and the Dart and CSS generators |
| `supabase/migrations/` | SQL migrations |
| `supabase/functions/` | `parse-utterance`, `draft-checkin`, `account`, shared prompt templates |
| `supabase/tests/` | pgTAP tests and the policy matrix |
| `orrery/` | The verification harness (a Dart command-line tool), checklist templates, word lists |
| `corpus/` | Parser corpus, sync regression traces, history fixtures, synthetic check-in weeks — synthetic or consented text only |
| `reports/` | Gate and spike reports, committed |
| `runs/` | Raw run output, gitignored |
| `docs/` | These specifications, `DECISIONS.md`, runbooks, module explainers |
| `.github/workflows/` | `ci.yml`, `e2e.yml`, `nightly.yml`, `release.yml` |
| `tool/` | The `orrery` wrappers (`tool/orrery`, `tool/orrery.ps1`), token generation |

---

## 16. Demo script (target ≤ 3:00)

**Setup.** The Mi 11X mirrored to the screen; the coach desk in a browser; the pilot project; the demo coach unless a real coach has agreed to appear; gate reports open.

| Time | Screen | Action | Narration (summary) | Evidence shown |
|---|---|---|---|---|
| 0:00–0:20 | Phone, airplane mode | Choose bench press → enter 3 sets × 8 at 80 kg on the keypad → Save → haptic and undo bar ([D-004](DECISIONS.md#d-004--manual-first-logging)) | Logged with no signal; nothing counts until Save | Airplane-mode icon; keypad and undo bar |
| 0:20–0:40 | Phone | Use the optional voice shortcut and show an out-of-range load on the confirm card → "Fix load to save" → Edit → Discard the unsaved draft ([D-004](DECISIONS.md#d-004--manual-first-logging)) | The member reviews every voice result. Out-of-range loads need a correction | Flagged load; disabled Save |
| 0:40–0:55 | Phone | Airplane mode off → "3 queued" → "synced"; diagnostics shows an empty outbox | Offline-first sync with safe retries | Sync pill; diagnostics |
| 0:55–1:20 | Coach desk | New sets appear live in the client timeline; the chart and its table view | The coach sees what was actually done | Timeline; accessible table |
| 1:20–1:55 | Coach desk | Review queue: the draft badge shows the model and prompt version; E to edit, the diff, A to approve, send; a new audit row | The AI drafts, the coach decides, every step is recorded | Draft badge; diff; audit history |
| 1:55–2:10 | Phone | The inbox shows the sent check-in, and nothing else | Members never see drafts | Inbox |
| 2:10–2:40 | Reports | G1, G3, G4 and G10 summaries | Measured results, with the commands to reproduce them | Report files |
| 2:40–3:00 | GitHub Release | Release notes in three parts; how testers received the build | How it reached people | Release page |

**Demo rules.** Show only measured numbers, each from a report. Say "demo coach" and "sample clients" whenever synthetic data is on screen. If a segment isn't ready, cut it rather than mock it. Never imply users, employment or results that don't exist.

---

## 17. Mapping to target roles

### 17.1 Supra Human — Product Engineer, Mobile & Applied AI

The left column paraphrases the posting [`[docs]`](https://suprahuman.com/careers/product-engineer-mobile-applied-ai/).

| The posting asks for | Where SPOTTER shows it | Evidence |
|---|---|---|
| A mobile application you built, tested and delivered; Flutter, or another mobile stack and readiness to work in Flutter | The member app delivered to testers (v0.1.0) | G6, G7 and G8 reports; Firebase tester count |
| Debugging across mobile clients, APIs and databases, including authentication, asynchronous workflows and compatibility across app versions | Outbox sync, version gate, RLS, request IDs | G3, G4, G5 |
| Regression tests that protect existing app versions and historical records | The old-release compatibility job; migration replay over history fixtures | G5 |
| Giving coding agents clear tasks, reviewing their changes and testing their assumptions | Work packages citing spec sections; the verifier protocol; evidence tags | `reports/gate-log.md`, `DECISIONS.md` |
| Taking changes through release, and communicating what changed, what was verified and which decisions need input | Three-part release notes | G8 |
| Testing release candidates on iOS and Android; TestFlight and Google Play distribution | Android device and emulators; the Play closed test. iOS only as CI builds and simulator tests | G0, G6, G12; iOS is a stated gap |
| Flutter features plus a coach portal and service APIs, in areas that include progress tracking and check-ins | Member app, coach desk, Supabase functions | The whole build |
| Preferred: Google Play Console; React, TypeScript or GitHub Actions; AI workflows that require approvals and audit history | The Play milestone; the coach desk; CI; draft → approve → send with audit | G12, G9, G0, G4, G10 |
| The application asks what made you build it, how you used AI, one decision or correction, how you verified the result, and how it reached people | `DECISIONS.md` entries written as decisions happen; gate reports; distribution records | All reports |

### 17.2 micro1 UI and frontend roles

From micro1's UI Engineer posting, which was closed when read [`[docs]`](https://jobs.micro1.ai/post/deb16ca4-bc64-47b3-ba00-cb7fc814db65).

| The posting asks for | Where SPOTTER shows it | Evidence |
|---|---|---|
| Interfaces with a strong emphasis on usability and accessibility | Keyboard-first review queue; charts with table equivalents; Flutter accessibility guidelines | G6, G9 (axe, keyboard path) |
| Responsive designs that work across platforms and devices | Coach desk layouts; goldens at two phone sizes and two text scales | G6, G9 |
| Component reusability and performance | Shared tokens and components; a first-load budget | G9 |
| A modern framework (React, Vue or Angular), HTML, CSS, JavaScript and component-based architecture | The Next.js and TypeScript coach desk | `apps/coach` |
| Preferred: UI animation, micro-interactions, design systems | Confirm-card interactions; tokens shared by Dart and CSS | WP02, WP06 |
| Documenting technical decisions | These specifications and `DECISIONS.md` | `docs/` |

The posting asks for extensive experience. SPOTTER shows work; it does not claim years of experience.

### 17.3 Senior mobile and frontend contracts

| Clients usually buy | SPOTTER evidence |
|---|---|
| A mobile app, a staff portal and a backend | Member app, coach desk, Supabase |
| A store release | The Play closed test (G12) |
| Offline use and reliable sync | G3 |
| Security and privacy | G4, G11; DPDP-aligned consent, export and deletion |
| CI/CD and release hygiene | G0, G8; three-part release notes |
| Observability | Sentry release health per release |
| Handover documents | These specifications, runbooks, module explainers |

### 17.4 What SPOTTER will not show

- No iOS device testing, TestFlight or App Store release.
- No wearable or Health Connect integration in v1.
- No production scale: a small pilot at most.
- A real coach only if one joins; otherwise a labelled demo coach.
- No user, retention or business numbers unless they are measured.

---

## 18. Open questions

1. **Q1 — Name.** "Spotter" is a common fitness word. Before any public listing, search the Play Store, the Indian trademark register (IP India public search), the USPTO and domain availability. Alternatives to check: Repcall, Setsay, Liftnote, Callset, Tallyset. **Settled: Setsay (DECISIONS.md D-003, 2026-12-06). Searches below; nothing registered.**
    - **How searched.** Play Store: app search at `play.google.com/store/search?c=apps&hl=en_IN&gl=IN`, first page of results, plus "spotter gym" and "spotter workout log". USPTO: the Trademark Search system (`tmsearch.uspto.gov`), wordmark search, live marks read in full. Domains: each registry's RDAP server as listed in IANA's RDAP bootstrap file (`data.iana.org/rdap/dns.json`); "registered" means the registry returned a record, "not registered" means it returned 404. A 404 doesn't say whether a name is premium-priced. These are search results, which the evidence tags at the top don't cover; they hold for 2026-12-06 only.
    - **IP India (searched by Surya, 2026-12-06, ~15:45–16:00 IST).** Public search at `tmrsearch.ipindia.gov.in/tmrpublicsearch`, Wordmark, match type Contains. SETSAY in class 9: 0 entries. SETSAY in class 42: 0 entries. CALLSET in class 9: 0 entries. CALLSET in class 42: 0 entries. Phonetic search and class 41 were not run. Search results, valid for 2026-12-06 only.

    | Name | Play Store (India) | USPTO live marks | .com | .app | .in | .dev |
    |---|---|---|---|---|---|---|
    | Spotter | Taken in the same category: at least five workout apps carry the name, among them "Spotter: Workout Tracker", "Spotter Gym Workout Planner", "Spotter: Gym Training Log", "Spotter: AI Workout Companion" and "Spotter Fitness" | 12 live marks for the word SPOTTER alone, including registered marks in class 9 (a downloadable mobile app; ocean-sensing equipment) and class 42 (non-downloadable software), and pending class 9 and 42 applications. Related live marks: SPOTTER FITNESS (class 41, pending), SPOTTER ATHLETICS (class 9, exercise sensors, pending), THE SPOTTER (class 28, registered) | registered | registered | registered | registered |
    | Repcall | Taken in the same category: "RepCall" (Health & Fitness), a group workout-accountability app | none | registered | registered | not registered | not registered |
    | Setsay | No app with this name on the first results page | none | registered | registered | not registered | not registered |
    | Liftnote | Taken in the same category: "LiftNote: Lift Tracker Gym Log" (Health & Fitness), a workout tracker that logs lifts from natural language. Also "LIFT_NOTE // PRO", an elevator-maintenance app | none live (one dead filing) | registered | registered | not registered | not registered |
    | Callset | No app with this name on the first results page | none live (one dead filing) | registered | not registered | not registered | not registered |
    | Tallyset | "Tallyset" (Tools), a counter app; a different category | none | registered | not registered | not registered | not registered |

    - **What it shows so far.** Spotter fails all four checks for a public name: same-category apps on Play, live USPTO marks in the software classes, and every checked domain registered. Repcall and Liftnote are already workout apps on Play. Setsay and Callset have no Play conflict and no live USPTO mark; Callset also has `.app`, `.in` and `.dev` free, Setsay `.in` and `.dev`. Tallyset has no live USPTO mark and three free domains, but shares its name with a Tools app. No name has `.com` free. IP India shows no mark containing SETSAY or CALLSET in classes 9 and 42. Surya chose Setsay (D-003).
2. **Q2 — Play account type.** A personal account needs the 12-tester, 14-day closed test [`[docs]`](https://support.google.com/googleplay/android-developer/answer/14151465). An organization account through the Udyam-registered MSME needs a D-U-N-S number. Decide before the Play milestone.
3. **Q3 — Coach.** Whether a real coach joins for v0.2.0. If not, the demo coach is used and labelled.
4. **Q4 — Testers.** How many people install v0.1.0, and whether 12 or more will stay 14 days for the Play milestone.
5. **Q5 — DPDP commencement.** Which obligations apply from which date under the Rules' 18-month phase-in [`[docs]`](https://www.pib.gov.in/PressReleasePage.aspx?PRID=2190014&reg=3&lang=2), confirmed from the gazette text. SPOTTER follows all of them from v0.1.0 either way.
6. **Q6 — Retention.** Confirm 180 days for `ai_calls`. Groq keeps no inference inputs by default, but may log them for up to 30 days for reliability and abuse checks unless Zero Data Retention is on; data it keeps is stored in the United States [`[docs]`](https://console.groq.com/docs/your-data). Zero Data Retention on, and Groq and the United States named in the privacy notice, are now conditions for any AI flag on a real account (AP12). If Q13 is approved, read Anthropic's API retention terms too.
7. **Q7 — Online recognition.** Deferred to S1b ([D-004](DECISIONS.md#d-004--manual-first-logging)). Before adding either online option, record what audio leaves the phone and who receives it, for the privacy notice.
8. **Q8 — Play health declarations.** Whether a strength-training logger must complete any health-related declaration in Play Console `[unmeasured]`.
9. **Q9 — Coach desk host.** Which free host's terms fit a free pilot (WP13).
10. **Q10 — Units and locale.** Default unit kg and `en-IN` recognition first; confirm in S1.
11. **Q11 — RPE and RIR in v0.1.0.** Keep both in the grammar, or ship v0.1.0 with RPE only if the corpus covers RIR thinly.
12. **Q12 — iOS at Supra Human.** Ask in an interview whether their iOS app is Flutter or native, rather than building for either.
13. **Q13 — Claude top-up.** Approve a one-time $5 prepaid Claude Console balance with auto-reload off, to run the Claude adapter through the same G10 protocol? With no credits left, requests stop [`[docs]`](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers). Until then the Claude adapter is tested against recorded responses only.
14. **Q14 — Groq terms, key and organization.** **Settled on 2026-12-06: Groq's free plan may serve a public app with real members, provided the use complies with the Services Agreement and stays within the rate limits.** Condition (1) of AP12 is met for Groq; AI flags for real members and coaches still wait for AP12's other conditions. Recorded in `DECISIONS.md` (D-001).
    - **Support answer.** On 2026-12-06 a human agent of Groq Support, in the GroqCloud console support chat, wrote that the Free Tier can be used for public applications, provided the use complies with the Services Agreement and stays within the rate limits `[support, 2026-12-06]`. The agent pointed to the Service-Specific Terms at the bottom of groq.com's Terms of Use `[support, 2026-12-06]`. Surya keeps the screenshots privately; they are not in the repo.
    - **Service-Specific Terms, read 2026-12-06.** They are effective 13 November 2025, supplement the Services Agreement, and control where the two conflict [`[docs]`](https://groq.com/terms-of-use). They add only Beta-service terms, and a Designated Model clause under which inputs and outputs of Kimi K2 0905 (`moonshotai/kimi-k2-instruct-0905`) are processed under Groq's Data Processing Addendum [`[docs]`](https://groq.com/terms-of-use). Nothing in them mentions free plans or limits public apps or serving end users [`[docs]`](https://groq.com/terms-of-use). SPOTTER's candidate models are neither beta services nor Kimi K2, so these terms add no obligations for it. The rest of that page is the website's own terms, which still say they don't apply to Groq's cloud services [`[docs]`](https://groq.com/terms-of-use).
    - **What the agreement allows.** The Groq Services Agreement governs GroqCloud. It grants the right to integrate the services into a "Customer Application" and make them available to that application's End Users [`[docs]`](https://console.groq.com/docs/legal/services-agreement). It says some services may be fee-free within usage limits [`[docs]`](https://console.groq.com/docs/legal/services-agreement), and caps Groq's liability for services provided free of charge at $5,000 [`[docs]`](https://console.groq.com/docs/legal/services-agreement).
    - **What still limits it.** The agreement says the services are not for consumer use [`[docs]`](https://console.groq.com/docs/legal/services-agreement). It forbids using them in a manner intended to avoid incurring fees [`[docs]`](https://console.groq.com/docs/legal/services-agreement). The Acceptable Use Policy forbids use beyond published rate limits, including by registering multiple accounts or orchestrating usage between multiple organizations [`[docs]`](https://console.groq.com/docs/legal/ai-policy). So SPOTTER uses a new key in the existing organization, shares its limits with voice-agents [`[docs]`](https://console.groq.com/docs/rate-limits), schedules G10 runs away from voice-agents runs, and never adds a second organization for more allowance.
    - **What this changes.** G10 is no longer limited to synthetic inputs because of Q14: Surya's own S-C transcripts may join S-A and S-D. Tester phrasings (S-B) and member data stay out of G10 unless the privacy notice covers sending them to the AI provider and a `DECISIONS.md` entry adds them (ORRERY_SPEC.md §14).
    - **Re-check.** Re-read the Services Agreement, the Acceptable Use Policy and the Service-Specific Terms before each release that switches an AI flag on, and record the date in that release's gate report. A change that removes free-plan use for public apps turns the flags off until it is settled again.
    - **Not a fix:** paying, which is the last resort. Moving to the Developer plan bills per use [`[docs]`](https://console.groq.com/docs/billing-faqs).

---

## 19. References

| Source | Used for | Tag |
|---|---|---|
| https://developer.android.com/google/play/requirements/target-sdk | Target API level 36 for new apps and updates | `[docs]` |
| https://support.google.com/googleplay/android-developer/answer/14151465 | Closed test for new personal accounts; review time; reviewer credentials | `[docs]` |
| https://support.google.com/googleplay/android-developer/answer/13327111 | Account deletion: in-app path, web link, Data safety deletion questions | `[docs]` |
| https://developer.android.com/about/versions/16/behavior-changes-16 | Edge-to-edge and predictive back at API 36 | `[docs]` |
| https://developer.android.com/develop/ui/views/notifications/notification-permission | Android 13 notification permission | `[docs]` |
| https://developer.android.com/reference/android/speech/SpeechRecognizer | On-device recognition availability | `[docs]` |
| https://pub.dev/packages/speech_to_text and https://pub.dev/documentation/speech_to_text/latest/speech_to_text/SpeechListenOptions-class.html | Plugin requirements, offline packs, listen options | `[docs]` |
| https://supabase.com/docs/guides/platform/free-project-pausing | Free-plan pausing | `[docs]` |
| https://supabase.com/docs/guides/database/postgres/row-level-security | RLS, the service role, views | `[docs]` |
| https://supabase.com/docs/guides/local-development/testing/overview | pgTAP, `supabase test db`, CI example | `[docs]` |
| https://supabase.com/docs/guides/realtime/postgres-changes | Realtime and RLS; DELETE events | `[docs]` |
| https://supabase.com/docs/guides/cron | Cron and calling Edge Functions | `[docs]` |
| https://supabase.com/docs/guides/auth/auth-email-passwordless | Email one-time codes | `[docs]` |
| https://supabase.com/docs/guides/functions/secrets | Function secrets and `.env` | `[docs]` |
| https://firebase.google.com/docs/app-distribution/android/distribute-console | App Distribution for Android; signing | `[docs]` |
| https://firebase.google.com/pricing | App Distribution is no-cost; Spark needs no payment method | `[docs]` |
| https://docs.github.com/en/billing/concepts/product-billing/github-actions | Free standard runners in public repositories | `[docs]` |
| https://platform.claude.com/docs/en/about-claude/pricing | Haiku 5.5 and Opus 5.5 prices (Claude adapter, after Q13) | `[docs]` |
| https://platform.claude.com/docs/en/build-with-claude/structured-outputs | `output_config.format`; refusals; `max_tokens` | `[docs]` |
| https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers | API credits only for Max, Ultra and Team; Pro not eligible; requests stop with no credits; workspace spend limit | `[docs]` |
| https://console.groq.com/docs/rate-limits | Free-plan limits per model; organization-level limits; HTTP 429; rate-limit headers | `[docs]` |
| https://console.groq.com/docs/structured-outputs | Strict mode and its models; schema rules; no streaming with structured outputs | `[docs]` |
| https://console.groq.com/docs/models | gpt-oss models listed as production models | `[docs]` |
| https://console.groq.com/docs/reasoning | Reasoning effort and reasoning output for gpt-oss | `[docs]` |
| https://console.groq.com/docs/your-data | Retention, Zero Data Retention, data location | `[docs]` |
| https://console.groq.com/docs/billing-faqs | Developer plan is pay-as-you-go and needs a payment method | `[docs]` |
| https://console.groq.com/docs/legal/services-agreement | Customer Applications and End Users; fee-free services; not for consumer use; no avoiding fees; liability cap for free services | `[docs]` |
| https://console.groq.com/docs/legal/ai-policy | No use beyond rate limits, no multiple accounts or organizations to get around them | `[docs]` |
| https://console.groq.com/docs/legal | The list of Groq's current policies, including the Service Specific Terms | `[docs]` |
| https://groq.com/terms-of-use | Website terms, which don't apply to Groq's cloud services; at the bottom, the Service-Specific Terms (effective 13 Nov 2025): Beta-service terms and the Kimi K2 Designated Model DPA clause only | `[docs]` |
| voice-agents `tests/acceptance_guards.py` | Reserve-then-record token ledger | `[code]` |
| https://www.pib.gov.in/PressReleasePage.aspx?PRID=2190014&reg=3&lang=2 | DPDP Rules 2025: phase-in, consent notices, rights, breaches, children | `[docs]` |
| https://docs.sentry.io/platforms/dart/guides/flutter/configuration/releases/ | Release health | `[docs]` |
| https://suprahuman.com/careers/product-engineer-mobile-applied-ai/ | Role requirements (§17.1) | `[docs]` |
| https://jobs.micro1.ai/post/deb16ca4-bc64-47b3-ba00-cb7fc814db65 | UI Engineer requirements (§17.2); posting closed | `[docs]` |
