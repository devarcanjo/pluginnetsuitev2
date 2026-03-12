---
name: receiving-code-review
type: workflow
trigger: When receiving feedback from a code review
template: rigid
---

# Receiving Code Review — Technical Feedback Processing

## PURPOSE
Handle incoming code review feedback with technical rigor. No performative responses. Every feedback item is technically evaluated before action is taken.

**IRON LAW:** Never say "Great point!", "You're absolutely right!", "I should have thought of that!" in response to review feedback. Evaluate technically first, then respond with substance.

---

## FORBIDDEN RESPONSES

| Forbidden phrase | Why it's wrong |
|-----------------|----------------|
| "Great point!" | Performative, no content |
| "You're absolutely right!" | Accepting without verification |
| "I'll fix that right away!" | Committing without evaluation |
| "Good catch!" | Dismisses the need for technical reasoning |
| "I should have known that." | Self-deprecation instead of analysis |

---

## REQUIRED RESPONSE PATTERN

For EACH feedback item:

```
FEEDBACK ITEM [N]: [Quote the exact feedback]

Technical Evaluation:
  Is this technically correct? [Yes / No / Partially]
  Evidence: [Why you agree or disagree]
  NetSuite-specific concern: [Is there a governance, SuiteQL, or SAFE Guide implication?]

Decision: [IMPLEMENT / PUSH BACK / DEFER / CLARIFY]

If IMPLEMENT:
  What exactly will change: [specific change]
  Files affected: [list]
  Governance impact: [increased by X / decreased by X / no change]

If PUSH BACK:
  Reason: [technical justification]
  Counter-evidence: [show why the original approach is correct]
  Proposed compromise: [if any]

If DEFER:
  Reason: [why this is not critical now]
  Tracked in: [issue / comment / TODO]
```

---

## TECHNICAL CHECKLIST (before accepting any feedback)

For each suggested change, verify:

- [ ] Does this field/method actually exist in SuiteScript 2.1?
- [ ] Will this change increase governance consumption?
- [ ] Will this change affect SuiteTax or OneWorld behavior?
- [ ] Is there a SAFE Guide constraint that makes this change risky?
- [ ] Does the suggested approach actually solve the stated problem?
- [ ] Has the reviewer considered the governance budget limits?

---

## PUSHBACK TEMPLATE (when reviewer is incorrect)

```
🔄 RESPECTFUL PUSHBACK ON ITEM [N]

Reviewer suggestion: "[quote]"

My technical assessment:
  This suggestion is [incorrect / overly broad / context-dependent] because:
  
  1. [Technical fact that contradicts the suggestion]
  2. [SAFE Guide / SuiteScript 2.1 reference that supports original approach]
  3. [Governance consideration if applicable]

Evidence:
  [Show code, documentation reference, or governance calculation]

Counter-proposal:
  Instead of [reviewer's suggestion], I propose [alternative] because:
  [Technical justification]

Open to discussion if there's additional context I'm missing.
```

---

## IMPLEMENTATION TRACKING

After evaluating all feedback:

```
📋 REVIEW RESPONSE PLAN
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Items to IMPLEMENT: [N]
  1. [Item] → [change] → [file:line]
  2. [Item] → [change] → [file:line]

Items to PUSH BACK: [N]
  1. [Item] → [reason for pushback]

Items DEFERRED: [N]
  1. [Item] → [reason] → [tracked where]

Governance impact of changes:
  Before: ~[X] units
  After:  ~[X] units
  Delta:  [+/-X] units ([impact description])

Implementing changes now...
[Implement item by item, testing after each change]

Post-implementation test run:
  [Show test output — required]
```

---

## FINAL RESPONSE TO REVIEWER

```
Review response for items [N-M]:

Implemented [N] items:
  ✅ Item 1: [what changed, why, where]
  ✅ Item 2: [what changed, why, where]

Respectfully disagreed with [N] items:
  🔄 Item 3: [technical counter-argument]

Deferred [N] items:
  ⏩ Item 4: [reason + tracking]

Tests still passing: [N/N]
Governance after changes: ~[X] units ([delta])
```
