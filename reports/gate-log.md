# Gate log

Verifier decisions under MASTER_BLUEPRINT.md §12.3. Newest first.

## 2026-12-09 — WP04 `spotter_parser`: build accepted, exit gates pending

- **Builder:** Codex session "Build the spotter_parser package", branch `wp04-parser` from `bc7ede9`.
- **Verifier:** Claude Code session (separate from the builder).
- **Scope checked:** new package `packages/spotter_parser/` (lib: normaliser, lexer, grammar, lowering, typing, exercise, model, decimal, unicode; 9 test files) and spec edits in `docs/COMPILER_PIPELINE.md` §4.3 and §6.3. No other files changed.
- **Spec changes approved by the human lead (Surya), 2026-12-09:**
  - §4.3: six rows from S1 §7.3 (squad; forces / force of; repetition(s) of / reputation of → RPE; k / ks; `/` and `*`; `byN`).
  - §4.3: the "for, four" confidence note now reads "resolved by D3 (never read as 4 between two numbers)"; the old note could never apply.
  - §6.3: in-bounds loads of 1,100–1,199 or 10,000–10,099 in their unit get low confidence and the "unusual" flag without history (the S1 "a hundred and ..." misrecognition). In practice this catches 1,100 lb; every other value in those ranges is already out of bounds and refused.
- **Evidence (rerun by the verifier):** `dart analyze` no issues; `dart test` 177 passed, 0 failed (Dart 3.14.2).
- **Review findings, first pass:** spec table out of date with the coded S1 confusions; dead "4 reading wins" clause; 1,100 lb accepted silently; no D10 fixture. All four resolved in the second pass.
- **D10:** builder reports it unreachable under the current grammar (D1 fixes `x` order, D3 picks `FOR` or refuses, remaining group forms are disjoint). The check stays as a defensive refusal with a comment; no tie fixture exists.
- **Accepted behaviour:** a well-formed misheard load (for example 9 kg) without history or a disagreeing alternative stays high confidence, as §6.3 plausibility needs history; the confirm card shows every value before saving (D-004).
- **Not measured:** G1 (corpus accuracy) and G2 (generated properties, P1 timing) need the WP05 corpus and tooling. Member-app integration and the confirm card are WP06.
- **Decision:** build accepted for merge. WP04 is not marked done until G1 and G2 pass in WP05.
