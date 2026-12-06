# SPOTTER — Decisions

One entry per decision, newest last. Each entry gives the date, what was decided, the evidence with its tags (as defined in MASTER_BLUEPRINT.md), and what it changes. An entry is never edited after it's committed; a later entry supersedes it.

---

## D-001 — Groq's free plan may serve SPOTTER's real members (Q14)

- **Date:** 2026-12-06
- **Decided by:** Surya Prasanth R
- **Question:** May a Groq free-plan organization serve a public app's real members and coaches? (MASTER_BLUEPRINT.md Q14)
- **Decision:** Yes, provided SPOTTER complies with the Groq Services Agreement and stays within the organization's rate limits. Q14 is settled, and condition (1) of AP12 is met for Groq's free plan.

**Evidence**

- A human agent of Groq Support, in the GroqCloud console support chat, wrote that the Free Tier can be used for public applications, provided the use complies with the Services Agreement and stays within the rate limits `[support, 2026-12-06]`.
- The same agent pointed to the Service-Specific Terms at the bottom of groq.com's Terms of Use `[support, 2026-12-06]`.
- Surya keeps screenshots of the chat privately. They are not in this repository and must not be added.
- The Service-Specific Terms, read on 2026-12-06, are effective 13 November 2025. They supplement the Services Agreement and control where the two conflict [`[docs]`](https://groq.com/terms-of-use).
- They add only Beta-service terms and a Designated Model clause: inputs and outputs of Kimi K2 0905 (`moonshotai/kimi-k2-instruct-0905`) are processed under Groq's Data Processing Addendum [`[docs]`](https://groq.com/terms-of-use).
- Nothing in them mentions free plans or limits public apps or serving end users [`[docs]`](https://groq.com/terms-of-use).
- SPOTTER's candidate models (`openai/gpt-oss-20b`, `openai/gpt-oss-120b`) are neither beta services nor Kimi K2, so these terms add no obligations for it.
- The Services Agreement allows integrating the services into a Customer Application for its End Users [`[docs]`](https://console.groq.com/docs/legal/services-agreement).
- The Acceptable Use Policy forbids use beyond rate limits, including by using several accounts or organizations [`[docs]`](https://console.groq.com/docs/legal/ai-policy). SPOTTER therefore uses one organization only.

**What it changes**

- **AP12.** An AI flag can be on for a real member or coach once the relevant G10 part has passed for the pair in use, Zero Data Retention is on for the Groq organization, and the privacy notice names Groq and the United States. Until then the AI paths run only for the reviewer and demo accounts over synthetic data.
- **Claude** stays gated on Q13.
- **G10 inputs** (ORRERY_SPEC.md §14) are no longer limited to synthetic data because of Q14. Allowed: S-A, S-C (Surya's own speech, as text) and S-D, plus the synthetic member-weeks. Tester phrasings (S-B) and member data stay out unless the privacy notice covers sending them to the AI provider and a later entry adds them.
- **Re-check:** before each release that switches an AI flag on, re-read the Services Agreement, the Acceptable Use Policy and the Service-Specific Terms, and record the date in that release's gate report.

---

## D-002 — Groq's answer to Q14 confirmed in writing by email

- **Date:** 2026-12-06
- **Decided by:** Surya Prasanth R
- **Adds to:** D-001 (unchanged)

**Evidence**

- The same Groq Support agent's chat was sent to Surya's inbox as the email thread "Re: Account Question". In it, the agent states that the thread can be kept as written confirmation of the information provided `[support, 2026-12-06]`.
- Surya keeps that email and its screenshots privately. They are not in this repository and must not be added.

**What it changes**

- Nothing in the plan. D-001's evidence now includes a written confirmation, not only a chat.

---

## D-003 — Public name: Setsay

- **Date:** 2026-12-06
- **Decided by:** Surya Prasanth R
- **Settles:** MASTER_BLUEPRINT.md §18 Q1

**Evidence** (search results, valid for 2026-12-06 only; details in Q1)

- Play Store (India): no app named Setsay.
- USPTO: no live mark for SETSAY.
- IP India public search, Wordmark, Contains: no entries for SETSAY in class 9 or class 42. Phonetic search and class 41 were not run.
- Domains: `setsay.in` and `setsay.dev` unregistered; `.com` registered.
- Callset was equally clear. Setsay was chosen because it says what the app does: you say a set and it is logged.

**What it changes**

- The public name is **Setsay**: the launcher label, the app bar and every public listing.
- The Android application ID and the iOS bundle identifier become `io.github.suryaprasanthcse.setsay`, a namespace Surya controls. It can still change until the first Play upload; after that it is permanent.
- **SPOTTER stays as the internal codename** in these documents, in package names (`spotter_member`, `spotter-coach`) and in code identifiers, so the specifications and gate reports keep their references.
- Nothing is registered. Registering the mark or the domains is a separate decision.
