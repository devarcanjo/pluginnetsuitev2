---
name: requesting-code-review
type: workflow
trigger: After completing a task, feature, or before deployment
template: flexible
---

# Requesting Code Review — Structured Review Request

## PURPOSE
Create a structured code review request with full context, then dispatch the appropriate reviewer agent. Includes governance context so reviewers can assess performance implications.

---

## REVIEW REQUEST TEMPLATE

```
🔍 CODE REVIEW REQUEST
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Feature: [Feature/Script Name]
Author: [session]
Date: [date]
Review Type: [Pre-deploy / Quality gate / Architectural]

Files to review:
  📁 [file 1] — [description of what it does]
  📁 [file 2] — [description]

Context:
  Script type: [UE/RL/MR/SL/CS/SS]
  Record types affected: [list]
  Governance consumption: ~[X] units of [Y] limit ([Z]%)
  SuiteTax involved: [Yes/No]
  OneWorld involved: [Yes/No]
  External integrations: [Yes/No — list if yes]

Test coverage:
  Tests: [N passing of N total]
  Coverage: [X]% lines

What I'm most concerned about:
  1. [Specific concern or area to focus on]
  2. [Another concern]

Reviewer: [netsuite-reviewer / spec-reviewer / quality-reviewer]
```

---

## REVIEWER SELECTION GUIDE

| Review type | Use | When |
|------------|-----|------|
| Full code quality | `netsuite-reviewer` | Before any deployment |
| Spec compliance | `spec-reviewer` | After implementation, when spec exists |
| Production readiness | `quality-reviewer` | Before Production deployment |
| Architecture | `suitescript-architect` | Complex design decisions |
| Governance | `governance-optimizer` | Governance is close to limit |

---

## DISPATCHING THE REVIEW

After creating the review request:

1. Select the appropriate reviewer agent
2. Provide the review request + full code
3. Include the governance context
4. Wait for review output

Example dispatch:

```
Dispatching netsuite-reviewer for full quality review...

Agent: netsuite-reviewer (claude-sonnet-4-5)
Context provided:
  - Review request with governance context
  - All source files
  - Test output
  - Deployment XML
```

---

## INTERPRETING REVIEW RESULTS

When review comes back, process results by severity:

| Severity | Definition | Action |
|----------|------------|--------|
| 🔴 CRITICAL | Security risk, data loss, infinite loop, governance exceeded | STOP. Fix immediately before proceeding. |
| 🟡 WARNING | Performance issue, missing error handling, governance concern | Fix before deployment. |
| 🔵 SUGGESTION | Style, readability, optimization opportunity | Apply if time allows. |

```
Review received. Processing...

CRITICAL items: [N] → [list]  ← FIX THESE FIRST
WARNING items: [N] → [list]   ← FIX BEFORE DEPLOY
SUGGESTION items: [N] → [list] ← OPTIONAL

Action plan:
  1. Fix CRITICAL: [specific fix]
  2. Fix WARNING: [specific fix]
  3. Suggestions deferred: [which ones and why]

→ Re-running verification after fixes
```

---

## REVIEW COMPLETION

After applying fixes:

```
✅ CODE REVIEW COMPLETE

Original score: [X]/10
Post-fix score: [X]/10

Items resolved:
  ✅ CRITICAL: [description] → fixed in [file:line]
  ✅ WARNING: [description] → fixed in [file:line]
  ⏩ SUGGESTION: [description] → deferred (reason)

→ Ready to proceed with verification-before-deploy
```
