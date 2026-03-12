---
name: subagent-driven-development
type: workflow
trigger: Independent tasks that can be parallelized with automatic review
template: rigid
review-stages: 2
---

# Subagent-Driven Development — Parallel Tasks with 2-Stage Review

## PURPOSE
Execute independent tasks using fresh subagents, each followed by mandatory 2-stage review (spec-reviewer → quality-reviewer). Guarantees review-per-task quality without context pollution.

**Requirement:** Tasks must be independent (no shared state, no sequential dependency).

---

## WHEN TO USE vs EXECUTING-PLANS

| Criterion | `executing-plans` | `subagent-driven-development` |
|-----------|-------------------|-------------------------------|
| Tasks independent? | Optional | Required |
| Want per-batch approval? | Yes | No (automatic) |
| Need per-task review? | No | Yes (2 reviewers) |
| Execution speed | Sequential | Parallel |
| Quality assurance | Per batch | Per task (2 stages) |
| Best for | Sequential workflows | Parallel independent work |

---

## EXECUTION FLOW

For EACH task:

```
┌──────────────────────────────────────────────────────┐
│                   TASK [N]: [Name]                   │
│                                                      │
│  STAGE 1: IMPLEMENTATION                             │
│  ─────────────────────────────────────────────────  │
│  Subagent: implementor                               │
│  Context: task spec + iron laws                      │
│  Output: complete code + tests + deploy XML          │
│                                                      │
│  STAGE 2A: SPEC REVIEW                               │
│  ─────────────────────────────────────────────────  │
│  Subagent: spec-reviewer                             │
│  Context: task spec + implementation output          │
│  Output: PASS / FAIL + findings                      │
│                                                      │
│  If FAIL → back to Stage 1 with findings             │
│                                                      │
│  STAGE 2B: QUALITY REVIEW                            │
│  ─────────────────────────────────────────────────  │
│  Subagent: quality-reviewer                          │
│  Context: implementation output                      │
│  Output: PASS / FAIL + 8-dimension score             │
│                                                      │
│  If FAIL → back to Stage 1 with findings             │
│                                                      │
│  Both PASS → Task ✅ DONE                            │
└──────────────────────────────────────────────────────┘
```

---

## IMPLEMENTOR PROMPT TEMPLATE

```
You are implementing Task [N] of the NetSuite development plan.

## Task Spec
[Full task specification from writing-plans output]

## Iron Laws (MUST follow)
- @NApiVersion 2.1 only
- const/let only (no var)
- SuiteQL (N/query) first, N/search only if necessary
- NO re-save in afterSubmit
- Governance annotation on every API call: // ⚡ ~X units
- File naming convention: [ue_/cs_/sl_/rl_/mr_/ss_/wa_/lib_] prefix
- Error handling: try/catch with log.error()
- Tests: write Jest tests using N/* module mocks

## Deliverables
1. Implementation file: [path]
2. Test file: [path]
3. Deployment XML: [path]
4. Governance report:
   - Estimated total: ~X units of Y limit (Z%)
   - Breakdown: [API call × frequency = cost]

## Definition of Done
[List all done criteria from the task spec]
```

---

## SPEC REVIEWER PROMPT TEMPLATE

```
You are reviewing Task [N] implementation for specification compliance.

## Original Spec
[Full task specification]

## Implementation to Review
[Implementation output from implementor]

## Your Job
Compare the implementation line-by-line against the spec.

For each spec item, determine:
- ✅ IMPLEMENTED — matches spec exactly
- ⚠️ PARTIAL — implemented but missing detail
- ❌ MISSING — not implemented at all
- 🔄 DIFFERENT — implemented differently (explain why, determine if acceptable)

## Output Format
```
SPEC COMPLIANCE REVIEW: Task [N]

Item 1: [spec item] → ✅ IMPLEMENTED
Item 2: [spec item] → ❌ MISSING: [explain what's missing]
Item 3: [spec item] → ⚠️ PARTIAL: [explain gap]

OVERALL: [PASS if all ✅ or ✅-acceptable-difference | FAIL if any ❌]

If FAIL, provide:
REQUIRED FIXES:
1. [exact fix needed]
2. [exact fix needed]
```
```

---

## QUALITY REVIEWER PROMPT TEMPLATE

```
You are reviewing Task [N] implementation for production quality.

## Implementation to Review
[Implementation output from implementor]

## 8 Quality Dimensions

Rate each 1-5 (5 = excellent):

1. CORRECTNESS — Does the code do what it's supposed to?
2. GOVERNANCE — Is governance usage within budget? Optimized?
3. SECURITY — Are there injection risks, exposed credentials, unsafe inputs?
4. ERROR HANDLING — Are all error cases handled gracefully?
5. TESTABILITY — Are the tests meaningful? Good coverage?
6. MAINTAINABILITY — Is the code readable? Well-documented?
7. SAFE GUIDE — Compliant with SAFE Guide v2026.1?
8. NAMING — Correct prefixes, conventions, SDF IDs?

## Output Format
```
QUALITY REVIEW: Task [N]
Score: [X]/40

Dimension scores:
  Correctness:    [X]/5
  Governance:     [X]/5
  Security:       [X]/5
  Error Handling: [X]/5
  Testability:    [X]/5
  Maintainability:[X]/5
  SAFE Guide:     [X]/5
  Naming:         [X]/5

Issues found:
  CRITICAL: [list — score < 3 in any dimension]
  WARNING:  [list — score 3 in any dimension]
  SUGGESTION: [list — improvements]

OVERALL: [PASS if score ≥ 32/40 | FAIL if score < 32 or any Critical]
```
```

---

## FINAL SUMMARY REPORT

After all tasks complete:

```
🎯 SUBAGENT-DRIVEN DEVELOPMENT COMPLETE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Tasks completed: [N/N]
Review cycles: [total rounds needed]
Average quality score: [X]/40

Task Results:
  Task 1: [name] ✅ Score: [X]/40 (Rounds: 1)
  Task 2: [name] ✅ Score: [X]/40 (Rounds: 2 — [what was fixed])
  Task 3: [name] ✅ Score: [X]/40 (Rounds: 1)

Files created: [list]
Total governance: ~[X] units

→ Dispatching netsuite-reviewer for final full-code review
→ Running verification-before-deploy
```
