# SPOTTER Compiler Pipeline — Speech to a Confirmed Set Log

*Formal specification of how a spoken set becomes a typed entry that a member confirms, how entries sync, and how check-in drafts reach a member*

| Field | Value |
|---|---|
| Status | Planning notes, written 2026-12-06. No code exists. Grammar, schemas and formulas are notation, not executable code. |
| Parent document | [MASTER_BLUEPRINT.md](MASTER_BLUEPRINT.md) |
| Companion | [ORRERY_SPEC.md](ORRERY_SPEC.md) — the checks that hold this pipeline to its claims |
| Runtimes | Parser and sync client: pure Dart packages used by the Flutter app and by the Orrery. Speech: Android's recognition service through the speech_to_text plugin. Server: Postgres functions on Supabase, and Edge Functions. AI: the Claude Messages API with structured outputs. |
| Versioning | `spotter_parser` and `spotter_sync` use semantic versions; every parse result and every pushed version records `parser_version`. A prompt id has the form `<name>@v<N>+<first 8 hex digits of the template's SHA-256>`. |

> **Evidence tags.** `[docs]` — stated in official documentation, read on 2026-12-06; every `[docs]` tag links to its page, and §17 lists them all. `[code]` — observed by reading source code. So far `[code]` items come from Surya's voice-agents repository (its Groq pacer and token ledger), read on 2026-12-06; the spikes and the build will add more. `[unmeasured]` — a target, estimate, hypothesis or behaviour not yet measured in this project. Untagged statements are design decisions of this project.

## Contents

1. Scope and correctness claims
2. Pipeline overview
3. Capture: the speech-recognition contract
4. Normalisation
5. Lexing and operators
6. Grammar and disambiguation
7. Intermediate representation
8. Typing and confidence
9. Exercise resolution
10. The confirm and edit card
11. AI fallback
12. Error and refusal cases
13. Outbox and sync contract
14. Check-in draft pipeline
15. Verification hooks
16. Probe list (P-01 to P-24)
17. References

---

## 1. Scope and correctness claims

**Input.** A transcript from the recognizer, with up to three alternative transcripts; the member's context (preferred unit, timezone, recent exercises, last load per exercise); and the parser version.

**Output.** Either one or more typed set candidates with a confidence level per field, or a refusal with a named code (§12). The pipeline never commits anything; only the member's Save does (§10).

| Claim | Statement | How it is established |
|---|---|---|
| Totality (T) | For every input string of up to 500 characters, the parser returns a result or a named refusal and never throws | G2, property P1 |
| Fidelity (F) | On in-scope phrasings, the candidate equals the human label | G1 |
| Calibration (C) | A field marked high confidence is wrong no more often than the G1 high-confidence error bound | G1 |
| No silent AI (A) | No field filled or changed by the AI fallback is shown at high confidence, and no AI output is committed without Save | §11.7 by construction; C-AI1 merge checks |
| Sync safety (I1–I3) | Under the fault model of ORRERY_SPEC.md §7, no confirmed set is lost, duplicated or brought back after deletion | G3 |
| Draft isolation (I4) | A member never receives a check-in that was not sent | G3 (Postgres mode), G4 |
| Completeness | Not claimed. Out-of-scope phrasing is refused, not guessed | — |

**Not modelled:** how the recognizer turns audio into text; audio itself, which is never stored; utterances that name more than one exercise (refused in v1, §12).

---

## 2. Pipeline overview

| Stage | Name | Input → output | Runs in |
|---|---|---|---|
| 0 | Capture | Microphone → transcript and alternatives (§3) | Android's recognizer, on the phone when available |
| 1 | Normalise | Transcript → normalised text and a span map (§4) | `spotter_parser` |
| 2 | Lex | Normalised text → tokens (§5) | `spotter_parser` |
| 3 | Parse | Tokens → parse trees, or a refusal (§6) | `spotter_parser` |
| 4 | Lower | The chosen tree → IR (§7) | `spotter_parser` |
| 5 | Type | IR and member context → candidates with per-field confidence (§8) | `spotter_parser` |
| 6 | Resolve | Exercise phrase → catalog entry (§9) | `spotter_parser` |
| 7 | Assist | A low-confidence candidate → an AI suggestion, merged by rule (§11) | `parse-utterance` and the AI provider; optional |
| 8 | Confirm | Candidate → the member's edits → Save (§10) | Member app |
| 9 | Commit | Saved entry → local version and outbox operation (§13.1) | One Drift transaction |
| 10 | Sync | Outbox → `sync_push_v1`; `sync_pull_v1` → local store (§13) | `spotter_sync` and Postgres |

Stages 1–6 are a pure function of (transcript, alternatives, context, parser version). The same inputs give byte-identical output (property P10).

```text
 mic --(on-device recognizer)--> transcript + alternatives
   --N1..N12--> normalised text + span map
   --lexer--> tokens --grammar + D1..D10--> tree | refusal
   --lower--> IR --type + resolve--> candidates (per-field confidence)
        | required field low, online, opted in, under cap
        +--> parse-utterance --AI provider, structured output--> suggestion --M1..M5--> candidates
   --> card --Save--> Drift txn {local version, outbox op (eligible after 5 s)}
   --> sync_push_v1 / sync_pull_v1
```

---

## 3. Capture: the speech-recognition contract

- **Plugin and platform.** speech_to_text over Android's recognition service. The manifest needs `RECORD_AUDIO` and a `<queries>` entry for `android.speech.RecognitionService`, and the plugin requires `minSdkVersion` 21 or higher [`[docs]`](https://pub.dev/packages/speech_to_text).
- **On-device first.** Listening uses `SpeechListenOptions(onDevice: true)`; the default is false [`[docs]`](https://pub.dev/documentation/speech_to_text/latest/speech_to_text/SpeechListenOptions-class.html). Android's `isOnDeviceRecognitionAvailable` reports availability, and creating an on-device recognizer fails when it is false [`[docs]`](https://developer.android.com/reference/android/speech/SpeechRecognizer).
- **Offline language packs.** These are installed from system settings; the plugin's README names Settings › Voice › Languages › Offline speech recognition [`[docs]`](https://pub.dev/packages/speech_to_text). The path on MIUI 14 is probe P-02.
- **Listening parameters,** tuned in S1:
  - `listenMode` confirmation and `partialResults` true are the defaults [`[docs]`](https://pub.dev/documentation/speech_to_text/latest/speech_to_text/SpeechListenOptions-class.html).
  - `pauseFor` 1.5 s and `listenFor` 12 s `[unmeasured]`.
  - `localeId` `en-IN`, falling back to `en-US`; availability is probe P-03.
  - `contextualPhrases` with the member's recent exercise names. The option exists [`[docs]`](https://pub.dev/documentation/speech_to_text/latest/speech_to_text/SpeechListenOptions-class.html); its effect is probe P-07.
- **Hold to talk.** Listening runs while the mic button is held and finalises on release. Partial results appear as a live transcript.
- **Online recognition.** Used only when the member has switched on "online speech recognition" in settings, and explained in the privacy notice (MASTER_BLUEPRINT.md Q7).
- **Output.** `Heard { transcript, alternatives[≤3], on_device: bool, locale, started_at, ended_at }`. SPOTTER never records, stores or uploads audio.
- **Failure codes** passed to §12: `recognizer-unavailable`, `mic-permission-denied`, `no-speech`.

---

## 4. Normalisation

Normalisation rewrites the transcript into a lower-case token string. It keeps a span map from every normalised token back to its characters in the transcript, so the card can underline the words each field came from. The rules apply in order N1–N12. Every rule is total and deterministic.

| Rule | Rewrite | Example |
|---|---|---|
| N1 | Unicode NFKC; lower-case; typographic quotes and dashes to ASCII; strip final punctuation | "Bench — 3×8." → "bench - 3×8" |
| N2 | Split letter–digit boundaries and the multiplication sign | "3x8" → "3 x 8"; "80kg" → "80 kg"; "3×8" → "3 x 8" |
| N3 | Number words to digits (§4.2), including hyphenated and spaced compounds | "twenty-two" → "22"; "a hundred and five" → "105" |
| N4 | Fractions | "and a half" adds .5 to the previous number; "point five" → ".5" |
| N5 | Hundreds shorthand, in a load position only | "one twenty five" → "125", with load confidence medium (§8) |
| N6 | Unit and keyword synonyms (§4.1) | "kilos", "kgs" → `kg` |
| N7 | Multiplication markers between two numbers | "x", "by", "into", "times" → `x` |
| N8 | Correction markers kept as a token | "no", "sorry", "I mean", "make that", "actually", "wait" → `⟨corr⟩` |
| N9 | Fillers removed | "um", "uh", "okay", "so", "like", "just", "did", "done" |
| N10 | Recognizer confusions (§4.3) mapped; each mapped token is marked so the field's confidence drops | "ate" → "8" |
| N11 | Separators between set groups | ",", "and", "then" → `⟨sep⟩` |
| N12 | Length guard | more than 500 characters → refusal `too-long` |

### 4.1 Unit and keyword synonyms

| Canonical | Surface forms | Condition |
|---|---|---|
| `kg` | kg, kgs, k g, kilo, kilos, kilogram, kilograms, kay gee | — |
| `lb` | lb, lbs, pound, pounds | — |
| `bw` | bodyweight, body weight, bw, own weight | — |
| `add` | plus, with, added, extra | after `bw` |
| `at` | at, @, with | before a load, not after `bw` |
| `sets` | set, sets, rounds | after a count |
| `reps` | rep, reps, repetitions | after a count |
| `reps` | times | after a count, when no `x` reading applies (N7 first) |
| `of` | of | — |
| `for` | for | between a load and a count (§6.2, D3) |
| `each` | each side, per side, each arm, each leg, per hand, each hand, per arm | — |
| `rpe` | rpe, r p e, at rpe | — |
| `rir` | rir, in reserve, in the tank, reps in reserve | after a count |
| `fail` | to failure, till failure, failure | — |

### 4.2 Number words

- **Units and teens:** zero to nineteen.
- **Tens:** twenty to ninety.
- **Hundreds:** "n hundred [and] m" → n × 100 + m; "a hundred" → 100.
- **Compounds:** a tens word followed by a unit word adds up ("eighty five" → 85). A unit word followed by a tens word does not combine ("eight eighty" → 8, 80).
- **Articles and quantities:** "a" or "one" before a set or rep keyword → 1; "dozen" → 12; "couple" → 2 with confidence low.
- **Decimals:** N4.
- **Not converted:** non-English numerals such as Hindi "teen" and "char" or Tamil "moonu" and "naalu". In a numeric position they produce the refusal `unsupported-language` (§12). Lakh and crore are irrelevant to loads and are not handled.

### 4.3 Recognizer confusions

| Heard | Read as | Context | Confidence effect |
|---|---|---|---|
| ate | 8 | numeric position | field → medium |
| for, four | `for` or 4 | between two numbers; both readings go to the parser (D3) | resolved by D3 (never read as 4 between two numbers) |
| to, too, two | 2, or "to" | "to" between two counts → range refusal (D7); otherwise 2 | → medium |
| won | 1 | numeric position | → medium |
| sits, sex | `sets` | after a number | → medium |
| wraps, reputations | `reps` | after a number | → medium |
| dumble, dumbel | dumbbell | exercise phrase | exercise → medium |
| squad | squat | before the first numeric token | resolved exercise → medium |
| forces, force of | `4 sets`, retaining `of` if present | before the first numeric token, with a number immediately after the heard form or after `forces of` | sets → medium |
| repetition of, repetitions of, reputation of | `rpe` | after a numeric token has appeared | effort → medium |
| k, ks | `kg` | immediately after a numeric token | load → at most medium |
| `/`, `*` | `x` (as for `by`) | after a number or a number marked `reps`, before a number | unlabelled sets and reps → at most medium |
| `byN` | `x N` (as for `by N`) | N2 splits `by` from the following digits. N7 applies after a number or a number marked `reps` | normal `x` confidence |

This table starts here and grows from the S1 transcripts (corpus source S-C). Each new entry is a spec change.

---

## 5. Lexing and operators

### 5.1 Tokens

| Token | Payload | Produced from |
|---|---|---|
| `NUM` | decimal value; integer flag | digits after N3–N5 |
| `X` | — | N7 |
| `SETS`, `REPS` | — | §4.1 |
| `UNIT` | kg or lb | §4.1 |
| `BW`, `ADD`, `AT`, `OF`, `FOR`, `EACH` | — | §4.1 |
| `RPE`, `RIR`, `FAIL` | — | §4.1 |
| `CORR` | — | N8 |
| `SEP` | — | N11 |
| `EX` | catalog candidates with match scores | longest match against exercise aliases (§9) |
| `DUR` | — | seconds, secs, minutes, mins → refusal `unsupported-duration` |
| `DIST` | — | km, metres, meters, laps → refusal `unsupported-distance` |
| `FOREIGN_NUM` | — | a non-English numeral in a numeric position → refusal `unsupported-language` |
| `WORD` | text | anything else |

Lexing is greedy longest-match from left to right. Exercise aliases are matched before single-word keywords, so "bench press" lexes as one `EX`.

### 5.2 Operator and keyword semantics

| Operator | Meaning | Binds |
|---|---|---|
| `X` | multiplication of a scheme: left count × right count | sets × reps (D1) |
| `SETS` | marks the preceding count as sets | to its left |
| `REPS` | marks the preceding count as reps | to its left |
| `OF` | joins "n sets of m" | sets to reps |
| `FOR` | "load for reps" (one set), or "reps for n sets" | D3 |
| `AT` | introduces a load | to its right |
| `UNIT` | gives the unit of the preceding number | to its left |
| `BW` | bodyweight load; may be followed by `ADD` and a number | to its right |
| `EACH` | the set was done per side | the group |
| `RPE` / `RIR` | effort; the number follows `RPE` and precedes `RIR` | the group |
| `FAIL` | effort "to failure" | the group |
| `CORR` | the next value replaces the previous value of the same slot type | D5 |
| `SEP` | starts a new group | — |

---

## 6. Grammar and disambiguation

### 6.1 Grammar

```text
utterance   = [ exercise ] , group , { SEP , group } ;
exercise    = EX ;
group       = scheme , [ load ] , [ effort ] , [ EACH ]
            | load , scheme , [ effort ] , [ EACH ]
            | load , FOR , reps1 , [ effort ] , [ EACH ]        (* "80 for 8": one set *)
            | positional ;
scheme      = count , X , count                                 (* "3 x 8": sets x reps, D1 *)
            | count , SETS , [ OF ] , count , [ REPS ]          (* "3 sets of 8 (reps)" *)
            | count , REPS , ( X | FOR ) , count , SETS         (* "8 reps for 3 sets" *)
            | count , REPS                                      (* "8 reps": one set *)
            | count , SETS ;                                    (* reps missing: D6 *)
reps1       = count , [ REPS ] ;
load        = [ AT ] , NUM , [ UNIT ]
            | [ AT ] , BW , [ ADD , NUM , [ UNIT ] ] ;
effort      = RPE , NUM | NUM , RIR | FAIL ;
positional  = count , count , NUM ;                             (* "3 8 80": D4 *)
count       = NUM ;                                             (* integer flag required *)
```

- `CORR` may appear anywhere; rule D5 resolves it before parsing.
- `DUR`, `DIST` and `FOREIGN_NUM` stop parsing with their refusal.
- A `WORD` left inside a group produces `unparsed-span`.

### 6.2 Disambiguation rules

| Rule | Ambiguity | Resolution | Confidence |
|---|---|---|---|
| D1 | `a x b`: sets × reps, or reps × sets | sets = a, reps = b | high, except medium for both when a > b and a ≥ 6; the card then offers a swap |
| D2 | Several groups | Each `SEP`-separated segment, and each repeated `load FOR reps` segment, is a group (pyramids) | per group |
| D3 | "for" versus "four" between two numbers | If the left number has a unit or is ≥ 20, read `load FOR reps`; otherwise refuse `ambiguous-scheme` | medium on the chosen reading |
| D4 | Three bare numbers | sets, reps, load in that order | all three low |
| D5 | `CORR v` | v replaces the most recent value of the same slot type in the current group | the new value's own confidence |
| D6 | `count SETS` with no reps | refuse `missing-reps` | — |
| D7 | `a to b` between two counts | refuse `unsupported-range` | — |
| D8 | Two different units in one group | refuse `conflicting-units` | — |
| D9 | Two exercise phrases | refuse `multiple-exercises` | — |
| D10 | Two or more parses survive D1–D9 with equal rank | refuse `ambiguous-scheme` | — |

### 6.3 Bounds

| Field | Range | Outside the range |
|---|---|---|
| sets | 1–20 | refusal `out-of-range` |
| reps | 1–100 | refusal `out-of-range` |
| external load | 0–500 kg, or 0–1,100 lb | refusal `out-of-range` |
| added load with bodyweight | 0–200 kg | refusal `out-of-range` |
| RPE | 5–10 in steps of 0.5 | refusal `out-of-range` |
| RIR | 0–6 | refusal `out-of-range` |

**Plausibility** is separate from bounds: a load more than twice, or less than half, the member's last load for the same exercise is accepted with confidence low and an "unusual" flag (§8).
An in-bounds load whose amount in its entered or inferred unit falls in 1,100–1,199 or 10,000–10,099 gets low confidence and the "unusual" flag even without load history.

---

## 7. Intermediate representation

The IR is written as records. Field names are normative; the Dart types are chosen in WP04.

```text
ParseResult {
  parser_version: string
  input:       { transcript: string, alternatives: [string], locale: string }
  normalised:  string
  spans:       [ { token: int, start: int, end: int } ]        // offsets into input.transcript
  status:      "parsed" | "refused"
  exercise:    Slot<ExerciseRef> | null
  groups:      [ Group ]                                        // non-empty iff status = "parsed"
  refusal:     { code: RefusalCode, span: [int, int] | null } | null
  ambiguities: [ { slot: string, readings: [any], chosen: int, rule: "D1".."D10" } ]
  corrections: [ { slot: string, from: any, to: any } ]
}

Group {
  sets: Slot<int>
  reps: Slot<int>
  load: Slot<Load> | null
  effort: Slot<Effort> | null
  each_side: Slot<bool>
}

Slot<T> { value: T, origin: Origin, span: [int, int] | null, confidence: "high" | "medium" | "low" }

Origin = "explicit" | "positional" | "grammar_default" | "inferred_unit" | "confusion_map" | "ai"

Load   = { kind: "external",   grams: int, unit_entered: "kg" | "lb" }
       | { kind: "bodyweight", added_grams: int, unit_entered: "kg" | "lb" | null }

Effort = { kind: "rpe", tenths: int } | { kind: "rir", reps: int } | { kind: "failure" }

ExerciseRef { exercise_id: uuid | null, label: string, match: "alias" | "fuzzy" | "recent" | "none" }
```

**Units.** kg → grams = round(kg × 1000); lb → grams = round(lb × 453.59237). Display rounds to 0.25 kg or 0.5 lb in the unit the member used.

**Expansion.** A group with sets = n becomes n candidates with `set_index` 1..n and identical values. The card shows the group as one row, with an option to expand it.

```text
SetCandidate {
  exercise: ExerciseRef
  set_index: int
  reps: int
  load: Load | null
  effort: Effort | null
  each_side: bool
  confidence: { exercise, sets, reps, load, effort, each_side }   // each "high" | "medium" | "low"
  source: "voice" | "manual" | "voice+ai"
  parser_version: string
  prompt_version: string | null
  model_id: string | null
}
```

---

## 8. Typing and confidence

| Origin | Base confidence | Lowered when |
|---|---|---|
| `explicit` — bound by a keyword ("8 reps", "80 kg") | high | the token came through the confusion map (→ medium); an alternative transcript disagrees on this slot (→ low) |
| `grammar_default` — "80 for 8" implies sets = 1 | high | — |
| `positional` with `X` ("3 x 8") | high | the D1 swap case (→ medium) |
| `positional`, three bare numbers | low | — |
| `inferred_unit` — a load with no unit takes the member's preferred unit | medium if within ±30 % of the member's last load for the exercise; otherwise low | — |
| `confusion_map` | medium | an alternative disagrees (→ low) |
| `ai` | medium at most | the parser and the AI disagree (→ low, both readings shown) |

Further rules:

- Plausibility (§6.3) lowers load confidence to low and sets the "unusual" flag.
- Exercise confidence comes from §9.
- A candidate's overall level is the lowest of its fields. The card uses it only to decide which field gets focus first.

---

## 9. Exercise resolution

- **Catalog.** About 120 exercises in v1 `[unmeasured: final count]`. Each has aliases covering short forms and common recognizer variants ("RDL", "lat pull down", "dumble press"). Members' custom exercises are included.
- **Matching:**
  - An exact alias gives high confidence.
  - Normalised token-set similarity (Jaro–Winkler ≥ 0.92 `[unmeasured]`) gives medium.
  - When no exercise is spoken, the member's most recent exercise from the last 30 minutes is used, at medium.
  - Otherwise the slot is empty with match `none`, and the card asks the member to pick or create an exercise. Nothing is created silently.
- **Ties.** Among equal scores, recently used exercises rank first.

---

## 10. The confirm and edit card

1. The card shows the exercise, sets × reps, load with its unit, effort and each-side, plus the transcript with each field's source words underlined.
2. Low-confidence fields carry an underline and an icon, never colour alone. AI-filled fields carry an "AI" badge; tapping it shows the model and prompt version.
3. Every field is editable: steppers for counts, a numeric keypad for load, a picker for the exercise. The card also has a swap control for the D1 case, re-record and discard.
4. The card never saves by itself. Save is the only path into the local store.
5. Save writes the version and the outbox operation in one transaction (§13.1), triggers a haptic and shows a 5-second undo bar. Undo within the window removes both rows; after it, the operation is eligible to send.
6. Every control has an accessibility label. TalkBack reads the transcript and the low-confidence marks (device check D14).
7. Back from an unsaved card asks before discarding, using the predictive-back APIs at API 36 (S3).

---

## 11. AI fallback

The AI layer is provider-neutral: one interface (§11.10) with one adapter per provider. The default adapter uses Groq's free plan. The Claude adapter is built and tested against recorded responses, and makes live calls only if the one-time Claude top-up is approved (MASTER_BLUEPRINT.md §18, Q13).

### 11.1 When it runs

All of these must hold:

- the flag `ai_parse_fallback` is on, which for a real member also needs every condition of MASTER_BLUEPRINT.md AP12: provider terms (met for Groq's free plan, Q14), a passing G10a, Zero Data Retention on, and Groq and the United States named in the privacy notice;
- the member has opted in;
- the phone is online;
- the parse refused with `ambiguous-scheme` or `unparsed-span`, or the exercise matched `none`, or a required field is low (exercise; reps; sets; load, when one was spoken);
- the member's daily cap and the global daily token cap have room (§11.8).

### 11.2 Request

`POST /functions/v1/parse-utterance`, with the member's JWT:

```text
{ request_id: uuid,
  transcript: string,                     // normalised, ≤ 500 characters
  alternatives: [string],                 // ≤ 3
  parser_result: ParseResult,             // without spans
  context: { unit_pref: "kg" | "lb", recent_exercises: [string] },   // ≤ 20 labels, no ids
  client: { build: int, parser_version: string } }
```

No name, email address or account identifier is sent to the AI provider. The function uses the JWT only for the cap check.

### 11.3 Function behaviour

1. Verify the JWT and check the flag. Compute the call's worst-case token bound (§11.8). Reserve one call against the member's cap and the bound against the global token cap, in one atomic statement on `ai_budget`, failing closed if either is exhausted.
2. Build the prompt from `prompts/parse-utterance/v<N>.md` and record its prompt id.
3. Call `AiProvider.generate` (§11.10) through the adapter named in `AI_PROVIDER` and the model in `AI_PARSE_MODEL` (the pair chosen by G10a), with the §11.6 schema, an output limit of 1,024 tokens `[unmeasured]` and an upstream deadline of 6 s `[unmeasured]`.
4. Validate the JSON against the §11.6 schema again, then check every field against §6.3 and drop any field out of bounds.
5. Write the ledger rows (§11.11) and an `ai_calls` row: adapter, model, prompt id, input hash, output hash, reserved tokens, reported input and output tokens, estimated cost, latency, the provider's raw finish reason, outcome.
6. Return `{ status: "ok" | "no-suggestion", suggestion?, reason? }`.

The client waits at most 8 s `[unmeasured]`, then shows the parser's result alone.

### 11.4 Retry

- No retry on a 4xx response other than 429.
- One retry on a 429 for a per-minute window, or on a 5xx, only if at least 3 s of the deadline remain, after the provider's `retry-after` if it is sent [`[docs]`](https://console.groq.com/docs/rate-limits), otherwise after a random 300–800 ms. The voice-agents pacer applies the same split: it waits out per-minute windows and stops on daily ones `[code]` (voice-agents `tests/groq_pacing.py`).
- No retry on a 429 for a daily window: the global cap is marked exhausted until 00:00 UTC.
- The reserved bound is not returned after a failed call; caps count attempts, not successes. A call that ends without a usage report keeps its full reservation, as in the voice-agents ledger `[code]` (voice-agents `tests/acceptance_guards.py`).

### 11.5 Outcomes with no suggestion

| Condition | Claude adapter | Groq adapter | Outcome code |
|---|---|---|---|
| The model refused | `stop_reason: "refusal"`; the output might not match the schema [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) | How a refusal appears under strict mode is probe P-25 `[unmeasured]` | `ai-refusal` |
| The output was cut off | `stop_reason: "max_tokens"` [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) | The finish reason for a cut-off output is probe P-25 `[unmeasured]` | `ai-max-tokens` |
| The response failed the schema re-check | Not expected: constrained decoding [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) | Not expected under strict mode, which never produces invalid JSON [`[docs]`](https://console.groq.com/docs/structured-outputs) | `ai-schema-error` |
| Over a provider rate limit | HTTP 429 | HTTP 429 [`[docs]`](https://console.groq.com/docs/rate-limits) | `ai-rate-limited` |
| Deadline passed | — | — | `ai-timeout` |
| Cap reached | — | — | `ai-cap-reached` |
| Flag off or member not opted in | — | — | `ai-disabled` |
| Every field out of bounds | — | — | `ai-invalid-bounds` |
| Credit balance exhausted, or any other upstream error | Requests stop when no credits are left [`[docs]`](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers) | — | `ai-upstream-error` |

### 11.6 Output schema (v1)

```json
{
  "type": "object",
  "additionalProperties": false,
  "required": ["exercise", "groups", "unparsed"],
  "properties": {
    "exercise": {
      "type": ["string", "null"],
      "description": "The exercise name as spoken, or null if none was spoken"
    },
    "groups": {
      "type": "array",
      "items": {
        "type": "object",
        "additionalProperties": false,
        "required": ["sets", "reps", "load_value", "load_unit", "added_load", "rpe", "rir", "each_side"],
        "properties": {
          "sets":       { "type": ["integer", "null"], "description": "Number of sets, 1 to 20" },
          "reps":       { "type": ["integer", "null"], "description": "Reps per set, 1 to 100" },
          "load_value": { "type": ["number", "null"], "description": "Load in load_unit" },
          "load_unit":  { "type": ["string", "null"], "enum": ["kg", "lb", "bodyweight", null] },
          "added_load": { "type": ["number", "null"], "description": "Extra load on top of bodyweight, in kg" },
          "rpe":        { "type": ["number", "null"], "description": "5 to 10 in steps of 0.5" },
          "rir":        { "type": ["integer", "null"], "description": "Reps in reserve, 0 to 6" },
          "each_side":  { "type": ["boolean", "null"] }
        }
      }
    },
    "unparsed": { "type": "string", "description": "Words that could not be used" }
  }
}
```

One schema serves every adapter, so it follows the stricter rules of the two:

- **Groq strict mode** requires every property in `required` and `additionalProperties: false` on every object; optional values are expressed as a union with `null` [`[docs]`](https://console.groq.com/docs/structured-outputs). The schema above meets all three.
- **Claude** follows JSON Schema with some limitations, and constraints the API doesn't support can be moved into field descriptions [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs).
- Bounds therefore sit in descriptions rather than schema keywords, and the function enforces them itself (§11.3, step 4).
- Whether an `enum` containing `null` is accepted, by each provider, is probe P-23.

### 11.7 Merge rule

| Rule | Statement |
|---|---|
| M1 | A high-confidence parser field is never overwritten. If the AI disagrees, the field drops to low and the card shows both readings. |
| M2 | A missing or low parser field takes the AI's value, with origin `ai` and confidence medium. |
| M3 | An AI exercise name goes through §9; if it doesn't resolve, the member picks or creates the exercise. |
| M4 | If the parser found groups with high-confidence sets or reps, the AI cannot add or remove groups. Otherwise the AI's groups are used, every field marked `ai`. |
| M5 | Nothing from the AI is committed without Save. |

### 11.8 Token and cost caps

- **Worst-case bound per call** = the UTF-8 byte length of every message + 512 + the output limit. This is the bound the voice-agents ledger reserves before each request, on the reasoning that a byte-level tokenizer can't produce more ordinary tokens than UTF-8 bytes `[code]` (voice-agents `tests/acceptance_guards.py`). Whether the bound holds for each SPOTTER model is checked in every G10 run, which compares it with the reported usage `[unmeasured]`.
- **Reasoning tokens.** Both Groq candidates are reasoning models. The adapter sends `reasoning_effort: "low"` and `include_reasoning: false` [`[docs]`](https://console.groq.com/docs/reasoning). Whether reasoning tokens count inside the reported completion tokens is probe P-25 `[unmeasured]`; the output limit applies either way.
- **Per member:** 30 calls a day.
- **Global:** `AI_GLOBAL_DAILY_TOKENS`, starting at 100,000 tokens a day `[unmeasured]`. That is half of the 200,000 tokens a day that Groq's free plan lists for each candidate model [`[docs]`](https://console.groq.com/docs/rate-limits). The rest is left for G10 runs, because limits apply to the whole organization [`[docs]`](https://console.groq.com/docs/rate-limits).
- Both caps reset at 00:00 UTC. An exhausted cap behaves as the flag being off until reset, with one Sentry warning per day.
- **Outer bound, Groq.** On the free plan a request over a limit gets HTTP 429 [`[docs]`](https://console.groq.com/docs/rate-limits) and is not billed. Moving to the Developer plan, which bills per use, needs a payment method [`[docs]`](https://console.groq.com/docs/billing-faqs). SPOTTER's account never has one.
- **Outer bound, Claude** (only if Q13 is approved). A prepaid balance with auto-reload off: requests stop when no credits are left [`[docs]`](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers). The project gets its own workspace with a spend limit [`[docs]`](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers).
- **Free-plan limits for the two Groq candidates:** 30 requests a minute, 1,000 a day, 8,000 tokens a minute and 200,000 tokens a day [`[docs]`](https://console.groq.com/docs/rate-limits).
  - The organization's exact limits are on its limits page and may differ [`[docs]`](https://console.groq.com/docs/rate-limits).
  - Some organizations also have separate per-minute limits on input and output tokens [`[docs]`](https://console.groq.com/docs/rate-limits).
  - The voice-agents pacer works to an output-token limit of 1,000 a minute, which it charges at each request's full `max_completion_tokens` before generation because no header reports that window `[code]` (voice-agents `tests/groq_pacing.py`). P-26 copies the organization's actual limits into configuration before G10.
- **Estimated cost per call** = input tokens × input price + output tokens × output price. Prices are stored with their date in the function's configuration:
  - Claude prices come from the pricing page [`[docs]`](https://platform.claude.com/docs/en/about-claude/pricing).
  - On Groq's free plan the estimated cost is $0. Developer-plan prices are listed on the models page [`[docs]`](https://console.groq.com/docs/models) and are recorded only for comparison.

### 11.9 Prompt versioning

- Templates live in `supabase/functions/_shared/prompts/`.
- Any change to a template, even whitespace, produces a new prompt id.
- A passing G10a run is recorded for an exact (prompt id, adapter, model) triple. `ai_parse_fallback` can be on only with a triple that has one.

### 11.10 Provider interface

```text
interface AiProvider {
  id: "groq" | "claude" | "fake"
  generate(req: {
    purpose: "parse" | "draft",
    model: string,
    prompt_id: string,
    instructions: string,              // placed by the adapter: system prompt or user message
    input: string,                     // canonical JSON; its SHA-256 is the input hash
    schema: JsonSchema,                // every property required, no extra properties (§11.6)
    max_output_tokens: int,
    deadline_ms: int
  }): Promise<{
    outcome: "ok" | "refusal" | "max-tokens" | "rate-limited" | "timeout" | "upstream-error",
    json: object | null,               // parsed; the caller re-validates it (§11.3, step 4)
    usage: { input_tokens: int | null, output_tokens: int | null },
    finish: string | null,             // the provider's raw stop or finish reason
    rate_limit: { window: string, remaining: int | null, reset_s: number | null } | null,
    latency_ms: int
  }>
}
```

| Adapter | Call | Models | Status |
|---|---|---|---|
| `groq` | OpenAI-compatible chat completions with `response_format` of type `json_schema` and `strict: true` [`[docs]`](https://console.groq.com/docs/structured-outputs). No streaming: Groq doesn't support it with structured outputs [`[docs]`](https://console.groq.com/docs/structured-outputs). All instructions go in the user message, as Groq's guidance for reasoning models recommends [`[docs]`](https://console.groq.com/docs/reasoning) | `openai/gpt-oss-20b` and `openai/gpt-oss-120b`: the only models with strict mode on Groq [`[docs]`](https://console.groq.com/docs/structured-outputs), and both listed as production models [`[docs]`](https://console.groq.com/docs/models) | Default |
| `claude` | Messages API with `output_config.format` of type `json_schema` [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) | `claude-haiku-5-5`, `claude-opus-5-5` | Built and contract-tested; live only after Q13 |
| `fake` | Replays recorded responses from `supabase/functions/_shared/ai/fixtures/`; no network | — | CI and tests |

Every adapter passes the same contract tests, using recorded responses that include each outcome. Live calls happen only in G10 runs and in production with a flag on. Code outside `_shared/ai/` never names a provider.

### 11.11 Token ledger

The ledger follows the voice-agents rules: reserve before the request, record after it, and halt when the next reservation would cross the ceiling `[code]` (voice-agents `tests/acceptance_guards.py`).

1. **Reserve.** Before the call, write a row with the run id (or `prod`), sequence number, adapter, model, purpose, reserved bound and running total. Refuse the call if the running total plus the bound would exceed the cap.
2. **Record.** After the call, write the reported input and output tokens, the new running total, the HTTP status and the rate-limit headers: `x-ratelimit-remaining-tokens` refers to tokens per minute and `x-ratelimit-remaining-requests` to requests per day [`[docs]`](https://console.groq.com/docs/rate-limits).
3. **Missing usage.** A call with no usage report keeps its whole reservation as its charge.
4. **Over the reservation.** Reported usage above the reservation halts the run and is reported.
5. **Where it lives.** In production the ledger is `ai_calls` plus `ai_budget`. A G10 run exports its rows to `reports/g10/<run id>/ledger.jsonl` (ORRERY_SPEC.md §14.4).

---

## 12. Error and refusal cases

| Code | Trigger | Card behaviour | In G1 |
|---|---|---|---|
| `recognizer-unavailable` | No recognizer; or on-device unavailable and online recognition switched off | Manual entry; link to settings | Not a parser case |
| `mic-permission-denied` | Microphone permission denied | Manual entry; explains the permission | Not a parser case |
| `no-speech` | The recognizer returned nothing | "Didn't catch that" | Not a parser case |
| `empty-transcript` | Nothing left after N9 | As `no-speech` | Refusal item |
| `too-long` | More than 500 characters (N12) | Manual entry | Refusal item |
| `unsupported-language` | A non-English numeral in a numeric position | Message; manual entry | Refusal item |
| `unsupported-duration` | Seconds or minutes | Message: timed sets come later | Refusal item |
| `unsupported-distance` | Distances or laps | Message | Refusal item |
| `unsupported-range` | "8 to 10 reps" (D7) | Asks for the actual number | Refusal item |
| `multiple-exercises` | Two exercise phrases (D9) | Asks for one exercise at a time | Refusal item |
| `ambiguous-scheme` | D3 or D10 | Ambiguous fields left empty; the AI fallback is eligible | Refusal item |
| `missing-reps` | D6 | Reps field focused | Refusal item |
| `conflicting-units` | D8 | Unit field focused | Refusal item |
| `out-of-range` | §6.3 | Field focused, with the limit shown | Refusal item |
| `unparsed-span` | Words left inside a group | Words underlined; the AI fallback is eligible | Refusal item |

An unresolved exercise is not a refusal. The parse stays `parsed`, the exercise slot has match `none` and the picker opens; G1 scores it on the exercise field.

The AI outcomes in §11.5 never block Save and are not refusals.

---

## 13. Outbox and sync contract

### 13.1 Local commit

Save runs one Drift transaction that inserts:

- a `local_set_versions` row with status `saved`, so undo is available; and
- an `outbox` row with `eligible_at = now + 5 s`.

Undo before `eligible_at` deletes both rows in one transaction.

A Save is **confirmed** when its transaction has committed and `eligible_at` has passed without an undo. I1 is defined over confirmed Saves. If the app is killed during the undo window, the operation becomes eligible once the app restarts and the window has passed; the undo bar is not shown again.

### 13.2 Operation record

```text
OutboxOp {
  op_id: uuid                  // v4, generated on the phone; the idempotency key and the version's identity
  kind: "set.version"
  entity_id: uuid
  version_no: int              // 1 for a new entity; depth(base) + 1 otherwise
  base_op_id: uuid | null      // the version this one edits or deletes
  is_tombstone: bool
  payload: string              // canonical JSON: sorted keys, no insignificant whitespace
  payload_sha256: string
  created_at_client: timestamp
  eligible_at: timestamp
  attempts: int, last_attempt_at: timestamp | null, last_error: string | null
}
```

Operations are sent in `eligible_at` order. An operation stays in the outbox until the server returns `applied`, `duplicate`, or `rejected` with `retryable` false.

### 13.3 `sync_push_v1`

Request: a PostgREST RPC call with the member's JWT and an `x-request-id` header.

```text
sync_push_v1(client_info jsonb, ops jsonb)        -- ops: at most 200 operations, without local-only fields
```

Response:

```text
{ status: "ok" | "upgrade_required",
  results: [ { op_id, result: "applied" | "duplicate" | "rejected",
               reason?: RejectReason, retryable?: bool, server_seq?: int } ],
  server_time: timestamp,
  message?: string }
```

The function is `SECURITY DEFINER` with a fixed `search_path`, and no role has direct INSERT on `set_versions` (MASTER_BLUEPRINT.md §9.1). It runs as one transaction:

1. **Version gate** (§13.7). Below the minimum build, return `upgrade_required` and write nothing.
2. Take `pg_advisory_xact_lock` on the member's scope key.
3. For each operation, in order, inside its own savepoint:
   1. If `op_id` is already in `sync_ops`, return `duplicate` with the original `server_seq`.
   2. Validate: the operation's member equals `auth.uid()`; the payload hash matches; §6.3 bounds hold; the base rule holds (§13.6).
   3. Insert the version with the next `server_seq`, insert the `sync_ops` row, and return `applied`.
   4. A validation failure returns `rejected` with a reason. An unexpected error rolls back to the savepoint and returns `rejected` with reason `server-error`, retryable.
4. Commit and return.

If the connection drops before commit, nothing is applied. If it drops after commit, the retry gets `duplicate` for every operation. Either way no operation is applied twice.

| Reject reason | Meaning | Retryable |
|---|---|---|
| `not-owner` | The operation names a different member | No |
| `hash-mismatch` | The payload doesn't match its hash | No |
| `out-of-range` | A field breaks §6.3 | No |
| `bad-base` | The base is missing, belongs to another entity, or `version_no` is not depth(base) + 1 | No |
| `deleted` | The entity already has a tombstone | No |
| `server-error` | Unexpected failure | Yes |

### 13.4 `sync_pull_v1`

```text
sync_pull_v1(client_info jsonb, cursor bigint, max_rows int)     -- max_rows ≤ 500
  → { status, rows: [ { relation, row, server_seq } ], next_cursor: bigint, has_more: bool }
```

- `SECURITY INVOKER`, so RLS decides what it can read.
- Returns rows in the member's scope with `server_seq > cursor`, in ascending order, at most `max_rows`.
- **Scope:** the member's set versions, custom exercises, delivered check-ins, coach-link status, client policy and flags.
- The client upserts each row by its key, so applying a page twice changes nothing.
- **No gaps.** Every write in a member's scope — pushes and `send_checkin` — takes the same advisory lock before drawing `server_seq` and holds it until commit. Within a scope, commit order therefore equals `server_seq` order, and a pull can never pass a row that later commits with a smaller number `[unmeasured]`. C-S2 checks this with concurrent writers; probe P-13 checks it in S4.

### 13.5 Conflict rule

For an entity e with versions V(e):

1. If any version in V(e) is a tombstone, e is deleted.
2. Otherwise the current version is the one with the highest `version_no`. A tie (two devices editing the same base) goes to the higher `server_seq`, that is, the later arrival.
3. Superseded versions are kept, and the history screen shows them as "edited on two devices".

### 13.6 Base rule and tombstones

- A new entity's first version has `version_no` 1 and no base.
- An edit or a delete names `base_op_id`, which must exist and belong to the same entity; its `version_no` must equal the base's `version_no` + 1.
- Once e has a tombstone, every new version of e is rejected with `deleted` (I3).
- v1 has no restore operation. Undo is local and ends before a delete leaves the phone (§13.1).

### 13.7 Version gate

- Every push and pull sends `client_info = { platform, build, semver, schema_version, parser_version }`.
- The server compares `build` with `client_policy.min_supported_build`. Below it, the response is `upgrade_required` with a message; nothing is read or written beyond the policy itself.
- The client then pauses sync, keeps logging locally and shows an update screen linking to the current channel (Firebase App Distribution, GitHub Release or Play).
- The minimum build is raised only when C-M3 shows an older client can no longer be served safely.

### 13.8 Retry and triggers

- Backoff: 1 s, 2 s, 4 s and so on, capped at 15 minutes, with full jitter; reset on success.
- Triggers: the app comes to the foreground; an operation becomes eligible while online; connectivity returns while the app is open; pull-to-refresh.
- No background flush is relied on (S2).

### 13.9 Request IDs

Each push and pull carries a fresh `x-request-id`. The app records it in a Sentry breadcrumb, and the database functions log it if PostgREST exposes request headers to SQL (probe P-24).

---

## 14. Check-in draft pipeline

### 14.1 Inputs

- The member's current, non-deleted sets whose `performed_at` falls in the ISO week, Monday 00:00 to Sunday 23:59:59 in the member's timezone.
- Weekly facts for the previous 4 weeks.
- The coach's goals text for the member, and planned sessions per week if set.
- The template version and, for AI drafts, the prompt id.

### 14.2 Weekly facts

Computed deterministically, and the only source of numbers for any draft.

| Fact | Definition |
|---|---|
| `sessions` | Distinct local dates with at least one set |
| `sets`, `total_reps` | Counts over current sets |
| `tonnage_kg` | Σ load × reps over external-load sets, in kg, to one decimal |
| `top_set` per exercise | Highest load; ties go to more reps |
| `e1rm` per exercise | Maximum of Epley `load × (1 + reps / 30)` over sets of 1–12 reps |
| `records` | Exercises whose `e1rm` beats every earlier week |
| `adherence` | sessions ÷ planned sessions, when planned sessions are set |
| `change_vs_last_week` | Differences in sessions, sets and tonnage |

Facts are stored as canonical JSON with a SHA-256 `facts_hash`.

### 14.3 Template draft

A coach-editable template filled in from the facts, created for every member and week before any AI draft. It is deterministic: the same facts and template version always give the same text.

### 14.4 AI draft

When `ai_checkin_drafts` is on, the coach has opted in and the caps allow:

1. `draft-checkin` sends the facts JSON, the coach's goals text and a style guide through `AiProvider` (§11.10), using the adapter in `AI_PROVIDER` and the model in `AI_DRAFT_MODEL`, under the same caps and ledger as §11.8 and §11.11. The schema, which follows the §11.6 rules, is `{ opening, summary, highlights[≤3], focus_next_week, question_for_member }`.
2. **Number check.** Every number in the draft must appear in the facts, after normalising units and rounding to one decimal. Any other number discards the draft (outcome `invented-number`).
3. **Content check.** Terms for diagnosis, injury treatment, medication or diet prescription discard the draft (outcome `content-check`). MASTER_BLUEPRINT.md AP10 sets the rule; ORRERY_SPEC.md §14.2 holds the term list.
4. A passing draft is stored with its model id, prompt id, input hash and facts hash. The template draft stays available.

### 14.5 Scheduling

Supabase Cron, which runs on pg_cron and can call an Edge Function [`[docs]`](https://supabase.com/docs/guides/cron), calls `draft-checkin` every Monday at 06:00 IST. A unique constraint on (member, week, origin) makes re-runs do nothing. Whether Cron is available on the Free plan is probe P-15.

### 14.6 States and transitions

| From | Event | To | Actor | Audit action |
|---|---|---|---|---|
| — | generate | generated | system | `checkin.generated` |
| generated | open | opened | coach | `checkin.opened` |
| opened, edited | edit | edited (a new version) | coach | `checkin.edited` |
| opened, edited | approve | approved | coach | `checkin.approved` |
| approved | send | sent | coach | `checkin.sent` |
| generated, opened, edited | reject, with a reason | rejected | coach | `checkin.rejected` |
| rejected | regenerate, or use the template | generated | coach | `checkin.regenerated` |

Each audit event records the actor, the time, the from and to states, and the content hashes of the draft before and after.

### 14.7 Send

`send_checkin(draft_id, version_no)` is a `SECURITY DEFINER` function with a fixed `search_path`. It checks that the caller is the coach actively linked to the member and that the draft version is `approved`. Then, in one transaction holding the member's scope lock (§13.4), it:

1. inserts the approved text into `checkins_delivered` with the next `server_seq`;
2. writes the `checkin.sent` audit event.

Members have policies only on `checkins_delivered`, never on `checkin_drafts` (I4).

### 14.8 Edit distance

At approval of an AI draft: d = lev(a, b) ÷ max(|a|, |b|). Here a is the AI draft text, b the approved text, and lev the character-level Levenshtein distance; d = 0 means unchanged and d = 1 means fully rewritten. The value is stored in the `checkin.approved` event, and the weekly median is reported (ORRERY_SPEC.md §14.3) `[unmeasured]`.

### 14.9 Kill switch and fallbacks

The template draft stands when:

- the flag is off;
- the coach hasn't opted in;
- a cap is reached;
- credits are exhausted;
- there is an upstream error;
- the number check or the content check fails.

The coach desk says why the AI draft is missing.

---

## 15. Verification hooks

| Hook | Gate | What it checks |
|---|---|---|
| Corpus accuracy | G1 | Stages 1–6 against human labels (ORRERY_SPEC.md §5) |
| Properties | G2 | Totality, round trips, invariances, bounds, determinism (ORRERY_SPEC.md §6) |
| Chaos | G3 | §13 under dropped, duplicated and reordered messages and crashes (ORRERY_SPEC.md §7) |
| Access | G4 | RLS, the definer allowlist, draft isolation (ORRERY_SPEC.md §8) |
| Compatibility | G5 | §13.7, and old clients against new schemas (ORRERY_SPEC.md §9) |
| AI evals | G10 | §11 and §14.4 (ORRERY_SPEC.md §14) |

---

## 16. Probe list (P-01 to P-24)

Expectations are pre-spike; each becomes a measurement linked from its spike report.

| Probe | Behaviour | Method | Expected | Spike | Spec sections |
|---|---|---|---|---|---|
| P-01 | On-device recognition on the Mi 11X | `isOnDeviceRecognitionAvailable` before and after installing the English pack | true after installing `[unmeasured]` | S1 | §3 |
| P-02 | Where MIUI 14 installs offline speech packs | Follow the plugin's README path; record MIUI's actual path | A Google voice settings screen `[unmeasured]` | S1 | §3 |
| P-03 | `en-IN` on the device | List locales, then listen with `en-IN` in airplane mode | Available `[unmeasured]` | S1 | §3 |
| P-04 | Digits or words in transcripts | 30 phrases | Mostly digits `[unmeasured]` | S1 | §4, N3 |
| P-05 | "into" and "by" | "three into eight", "three by eight" | Transcribed as spoken `[unmeasured]` | S1 | §4, N7 |
| P-06 | "kilo" and "kgs" | "eighty kilo", "eighty kgs" | As spoken, or "kg" `[unmeasured]` | S1 | §4.1 |
| P-07 | Effect of `contextualPhrases` | The same phrases with and without the member's exercise names | Better exercise names `[unmeasured]` | S1 | §3 |
| P-08 | Partial-result latency | Time from the first word to the first partial result | Under 1 s `[unmeasured]` | S1 | §10 |
| P-09 | Outbox flush after backgrounding on MIUI | S2 method | No background flush `[unmeasured]` | S2 | §13.8 |
| P-10 | App killed during the undo window | Swipe away from recents within 5 s; reopen | Operation sent after reopening; no undo bar | S2 | §13.1 |
| P-11 | Definer push and invoker pull under RLS | Push member A's operations as member B; insert into `set_versions` directly as a member | `not-owner`; permission denied | S4 | §13.3, §13.4 |
| P-12 | Realtime INSERT and UPDATE filtering | Subscribe as a member, a linked coach and an unlinked coach | Each receives only rows it can read [`[docs]`](https://supabase.com/docs/guides/realtime/postgres-changes) | S4 | MASTER_BLUEPRINT.md §9.1 |
| P-13 | Advisory-lock ordering | Two concurrent pushes and a send for one member; compare commit order with `server_seq` | Same order `[unmeasured]` | S4 | §13.4 |
| P-14 | What other subscribers receive on DELETE | Delete an account while another session is subscribed | Primary key only, if anything [`[docs]`](https://supabase.com/docs/guides/realtime/postgres-changes) | S4 | MASTER_BLUEPRINT.md §9.1 |
| P-15 | Cron on the Free plan | Schedule a job that calls a test function | Runs `[unmeasured]` | S4 | §14.5 |
| P-16 | Password sign-in only for the reviewer | Enable password sign-in; try an account that has no password | Fails for accounts without a password `[unmeasured]` | S4 | MASTER_BLUEPRINT.md §9.3 |
| P-17 | Moving a tester from a Firebase-distributed APK to the Play-signed app | Install the Firebase build, then the Play build | Signature mismatch, so a reinstall is needed; sync restores the data `[unmeasured]` | S5 | MASTER_BLUEPRINT.md §13 |
| P-18 | Edge-to-edge at API 36 | Card and keypad on the API 36 emulator | Needs inset handling [`[docs]`](https://developer.android.com/about/versions/16/behavior-changes-16) | S3 | §10 |
| P-19 | Predictive back from the card | Back gesture at API 36 | Discard prompt through the predictive-back APIs [`[docs]`](https://developer.android.com/about/versions/16/behavior-changes-16) | S3 | §10 |
| P-20 | Notification permission on Android 13 | Fresh install; start a rest timer | Prompt in context; the timer still works when denied [`[docs]`](https://developer.android.com/develop/ui/views/notifications/notification-permission) | S3 | §10 |
| P-21 | The same screens at API 33 (the phone) | On the Mi 11X | No regressions | S3 | §10 |
| P-22 | Free-plan pausing and restore | Read the project state; restore a paused scratch project | Paused after low activity over 7 days [`[docs]`](https://supabase.com/docs/guides/platform/free-project-pausing) | S4 | MASTER_BLUEPRINT.md §6.2 |
| P-23 | Schema features in structured outputs | Send the §11.6 schema to each adapter that will run live | Accepted, or unsupported constraints moved to descriptions [`[docs]`](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) [`[docs]`](https://console.groq.com/docs/structured-outputs) | Before G10a | §11.6 |
| P-24 | Request headers visible to SQL | Read `x-request-id` inside the RPC | Available `[unmeasured]` | S4 | §13.9 |
| P-25 | Groq responses at the edges | With strict mode on both candidates: a request the model should refuse; an output limit too small for the schema; one ordinary request | The refusal signal and the finish reason for a cut-off output are recorded; reported completion tokens are compared with the output limit to see whether reasoning is counted `[unmeasured]` | Before G10a | §11.5, §11.8 |
| P-26 | The organization's real Groq limits | Read the limits page in the Groq console, and the rate-limit headers of one request | Values recorded in `config/ai-limits.json` with the date; any separate input or output limit noted [`[docs]`](https://console.groq.com/docs/rate-limits) | Before G10a | §11.8 |

---

## 17. References

| Source | Used for | Tag |
|---|---|---|
| https://pub.dev/packages/speech_to_text | Plugin manifest requirements, `minSdkVersion`, offline language packs | `[docs]` |
| https://pub.dev/documentation/speech_to_text/latest/speech_to_text/SpeechListenOptions-class.html | `onDevice`, `listenMode`, `partialResults`, `contextualPhrases` | `[docs]` |
| https://developer.android.com/reference/android/speech/SpeechRecognizer | `isOnDeviceRecognitionAvailable`, `createOnDeviceSpeechRecognizer` | `[docs]` |
| https://developer.android.com/about/versions/16/behavior-changes-16 | Edge-to-edge and predictive back at API 36 | `[docs]` |
| https://developer.android.com/develop/ui/views/notifications/notification-permission | Android 13 notification permission | `[docs]` |
| https://platform.claude.com/docs/en/build-with-claude/structured-outputs | `output_config.format`, schema limitations, refusals, `max_tokens` | `[docs]` |
| https://platform.claude.com/docs/en/about-claude/pricing | Claude prices for the cost estimates | `[docs]` |
| https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers | Pro has no API credits; requests stop with no credits left; workspace spend limit | `[docs]` |
| https://console.groq.com/docs/rate-limits | Free-plan limits; organization-level limits; rate-limit headers; HTTP 429 | `[docs]` |
| https://console.groq.com/docs/structured-outputs | Strict and best-effort modes; models with strict mode; schema rules; no streaming | `[docs]` |
| https://console.groq.com/docs/models | Production models; Developer-plan prices | `[docs]` |
| https://console.groq.com/docs/reasoning | `reasoning_effort`, `include_reasoning`; instructions in the user message | `[docs]` |
| https://console.groq.com/docs/billing-faqs | The Developer plan is pay-as-you-go and needs a payment method | `[docs]` |
| voice-agents `tests/acceptance_guards.py` | Reserve-then-record ledger; worst-case token bound; missing usage keeps its reservation | `[code]` |
| voice-agents `tests/groq_pacing.py` | Pacing from rate-limit headers; per-minute versus daily windows; output-token budget | `[code]` |
| https://supabase.com/docs/guides/realtime/postgres-changes | Realtime RLS behaviour for INSERT, UPDATE and DELETE | `[docs]` |
| https://supabase.com/docs/guides/cron | Cron and calling Edge Functions | `[docs]` |
| https://supabase.com/docs/guides/platform/free-project-pausing | Free-plan pausing | `[docs]` |
