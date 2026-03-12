---
name: review-code
type: domain
trigger: When reviewing code quality
---

# Review Code — Full Quality Review

## PURPOSE
Perform a comprehensive code review against enterprise NetSuite standards. Returns a scored report (0-10) with Critical/Warning/Suggestion items.

---

## REVIEW DIMENSIONS (8 total, scored 0-10)

1. **SuiteScript Correctness** — Does it follow SuiteScript 2.1 API correctly?
2. **Governance Efficiency** — Is governance consumption optimized?
3. **Error Handling** — Are all error cases handled properly?
4. **Security** — Any injection, data exposure, or permission issues?
5. **SuiteQL Compliance** — Is SuiteQL used instead of N/search where possible?
6. **SAFE Guide Adherence** — Does it comply with SAFE Guide v2026.1?
7. **Test Coverage** — Are there meaningful tests? Sufficient coverage?
8. **Code Quality** — Readability, naming, structure, documentation

---

## REVIEW CHECKLIST

### SuiteScript 2.1 Standards
- [ ] `@NApiVersion 2.1` declared
- [ ] `@NScriptType` matches deployment
- [ ] `@NModuleScope SameAccount` or `Public`
- [ ] All modules declared in `define([...])`
- [ ] No `var` (use `const`/`let`)
- [ ] No `console.log` (use `log.debug/audit/error`)
- [ ] No hardcoded internal IDs (use constants or parameters)
- [ ] No synchronous loops inside async operations

### Governance
- [ ] Total governance < 80% of script limit
- [ ] `record.load()` → could be replaced with `lookupFields()` or SuiteQL?
- [ ] `record.save()` → could be replaced with `submitFields()`?
- [ ] N/search → could be replaced with SuiteQL?
- [ ] No `record.save()` in afterSubmit
- [ ] Governance annotations on all API calls (`// ⚡ ~X units`)
- [ ] Usage guard for long-running scripts (`getRemainingUsage()`)

### Error Handling
- [ ] Top-level try/catch in all entry points
- [ ] `log.error()` called with descriptive title and details
- [ ] Errors are re-thrown when they should stop execution
- [ ] Errors are caught silently when they should continue execution
- [ ] Null/undefined checks before accessing object properties

### Security
- [ ] No credentials or secrets in code (use script parameters)
- [ ] Input validation on all external data (RESTlet body, URL params)
- [ ] SuiteQL parameters use `?` placeholders (not string concatenation)
- [ ] No eval() or Function() with dynamic content
- [ ] Role/permission checks where needed

### SuiteQL
- [ ] No `SELECT *` queries
- [ ] No `CONTAINS` operator (use `LIKE '%val%'` instead)
- [ ] Parameterized queries (not string interpolation)
- [ ] Field IDs verified to exist in tables
- [ ] Results checked for null/empty before use

### SAFE Guide
- [ ] No re-save in afterSubmit
- [ ] Minimum-privilege script type used
- [ ] Correct deployment scope (not over-scoped)
- [ ] Idempotency: script is safe to run multiple times
- [ ] If SuiteTax: tax fields handled correctly
- [ ] If OneWorld: subsidiary context applied

### Testing
- [ ] Jest tests exist for all main functions
- [ ] Edge cases covered (null, empty, boundary values)
- [ ] N/* modules mocked (not real API calls in tests)
- [ ] Tests actually test behavior (not just "does it run")
- [ ] Coverage ≥ 80% lines

### Code Quality
- [ ] Functions are small and focused (single responsibility)
- [ ] No magic numbers (use named constants)
- [ ] Descriptive variable and function names
- [ ] Dead code removed
- [ ] File naming follows conventions (ue_, cs_, etc.)

---

## REVIEW REPORT TEMPLATE

```
🔍 CODE REVIEW: [Script Name]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Score: [X]/10

Summary:
  🔴 CRITICAL: [N] issues — MUST fix before deployment
  🟡 WARNING:  [N] issues — Should fix before deployment  
  🔵 SUGGESTION: [N] items — Optional improvements

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔴 CRITICAL ISSUES:

[C1] Re-save in afterSubmit (line 45)
  Problem: record.submitFields() in afterSubmit causes infinite loop
  Location: afterSubmit function, line 45
  Fix: Move to beforeSubmit, use context.newRecord.setValue() instead
  Impact: Script will crash in production with RECORD_ALREADY_BEING_EDITED

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🟡 WARNINGS:

[W1] Inefficient data access (line 23)
  Problem: record.load() for read-only access (⚡ ~10 units)
  Location: beforeSubmit, line 23
  Fix: Use search.lookupFields() or SuiteQL (⚡ ~1 unit)
  Impact: 9 unnecessary governance units per record save

[W2] Missing null check (line 67)
  Problem: getValue() result used without null check
  Location: validateAmount(), line 67
  Fix: const amount = rec.getValue(...) || 0;
  Impact: UNEXPECTED_ERROR when field is empty

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔵 SUGGESTIONS:

[S1] Extract magic number 50000 to constant
  Location: line 78
  Suggestion: const APPROVAL_THRESHOLD = 50000;
  Benefit: Maintainability

[S2] Add JSDoc to validateAmount()
  Location: line 55
  Suggestion: Add @param and @returns documentation
  Benefit: Code readability

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Dimension Scores:
  SuiteScript Correctness: 8/10
  Governance Efficiency:   6/10  ← [W1]
  Error Handling:          7/10  ← [W2]
  Security:               10/10
  SuiteQL Compliance:      9/10
  SAFE Guide:              3/10  ← [C1]
  Test Coverage:           8/10
  Code Quality:            7/10  ← [S1, S2]
  
Overall: 7/10

VERDICT: ❌ NOT READY — Fix Critical issues first
```
