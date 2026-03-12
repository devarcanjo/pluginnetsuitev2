---
name: systematic-debugging
type: workflow
trigger: Any error, bug, or unexpected behavior
template: rigid
phases: 4
---

# Systematic Debugging — 4-Phase Debugging Methodology

## PURPOSE
Debug NetSuite errors systematically. Never jump to solutions without understanding root cause. Follow the 4-phase process: Root Cause → Pattern Analysis → Hypothesis → Implementation.

---

## PHASE 1: ROOT CAUSE ANALYSIS

**Goal:** Understand exactly what happened, not just the symptom.

Questions to answer:
1. What is the EXACT error message? (copy verbatim from Execution Log)
2. Which script triggered it? (script ID, deployment ID)
3. At what point in execution? (which function, which line if available)
4. What record type was involved? (record type, internal ID if available)
5. What was the user doing? (creating, editing, viewing, scheduled run)
6. When did it first start? (always happened, recent change, after update)
7. Does it happen every time or intermittently?

**Evidence collection template:**
```
ERROR REPORT:
  Error message: "[exact error text]"
  Error type: [SSS_MISSING_REQD_ARGUMENT / UNEXPECTED_ERROR / etc.]
  Script: [script ID]
  Deployment: [deploy ID]
  Function: [function name if known]
  Line: [line number if available]
  Record type: [type]
  Record ID: [ID if applicable]
  Execution context: [USER_INTERFACE / SCHEDULED / MAP_REDUCE / etc.]
  Timestamp: [from execution log]
  Environment: [Sandbox / Production]
  Account: [sandbox/production, OneWorld Y/N]
  First occurrence: [when]
  Frequency: [always / intermittent]
```

---

## PHASE 2: PATTERN ANALYSIS

**Goal:** Classify the error and match it to known patterns.

### NetSuite Error Dictionary

| Error Code | Common Causes | Resolution Pattern |
|-----------|---------------|-------------------|
| `SSS_MISSING_REQD_ARGUMENT` | Missing required parameter in API call | Check function signature, verify all required params are passed |
| `UNEXPECTED_ERROR` | Null reference, type error, unhandled exception | Add try/catch, check for null before use |
| `INVALID_FLD_VALUE` | Invalid enum value, wrong field ID, wrong type | Check field ID, verify enum values in SuiteScript docs |
| `RECORD_ALREADY_BEING_EDITED` | Re-save in afterSubmit | Move to beforeSubmit or use submitFields |
| `SSS_REQUEST_LIMIT_EXCEEDED` | Governance limit exceeded | Optimize with SuiteQL, batch operations |
| `USER_ERROR` | Intentional validation error thrown | Check if error.create() call, review validation logic |
| `INVALID_SEARCH_COLUMN_NAME` | Wrong field ID in search | Check field ID, table name in SuiteQL |
| `REQUIRED_FIELD_MISSING` | Mandatory field not set before save | Identify required field, ensure it's set |
| `INSUFFICIENT_PERMISSION` | Script doesn't have role permission | Check script permissions, deployment context |

### Pattern Recognition Checklist
- [ ] Is this a null/undefined reference? (most common)
- [ ] Is this a governance limit issue?
- [ ] Is this a re-save in afterSubmit?
- [ ] Is this a wrong field ID / column name?
- [ ] Is this a missing required parameter?
- [ ] Is this a permissions issue?
- [ ] Is this environment-specific? (only Sandbox, only Production)

---

## PHASE 3: HYPOTHESIS

**Goal:** Form a testable theory before touching the code.

```
HYPOTHESIS:
  "I believe the error is caused by [specific cause] because [evidence].
   This will be confirmed if [test condition].
   The fix is [proposed change]."

Test plan:
  1. [How to reproduce the bug reliably]
  2. [How to verify the fix works]
  3. [How to verify nothing regressed]
```

**Never skip the hypothesis.** If you can't articulate a clear hypothesis, you don't understand the problem yet.

---

## PHASE 4: IMPLEMENTATION

**Goal:** Targeted fix with minimal blast radius.

### Fix Protocol
1. Make **one change at a time**
2. Test after EACH change
3. Do not make multiple changes and hope one works
4. Document what you changed and why

```javascript
// BEFORE (problem):
// Line 45: record.load({ type: type, id: id }); // ⚡ ~10 units

// AFTER (fix):
// Using lookupFields for read-only access — ⚡ ~1 unit instead of ~10
const fields = search.lookupFields({
  type: type,
  id: id,
  columns: ['amount', 'entity', 'status']
});
```

### Regression Prevention
After the fix:
- [ ] Does the original test case pass?
- [ ] Do all existing tests still pass?
- [ ] Is governance consumption unchanged or improved?
- [ ] Are there any other places in the code with the same bug?

---

## NETSUITE-SPECIFIC INVESTIGATION TOOLS

### Reading Execution Logs
```
Navigation: Customization → Scripting → Script Execution Log

Filters:
  - Script ID: [your script ID]
  - Date: [when the error occurred]
  - Type: Error/Emergency (to find errors)

Key fields:
  - Type: Debug/Audit/Error/Emergency
  - Date: timestamp
  - Title: log.debug/audit/error first argument
  - Details: log.debug/audit/error second argument
```

### Governance Profiling
To check governance consumption, add to script:
```javascript
const runtime = require('N/runtime');

function checkGovernance(label) {
  const remaining = runtime.getCurrentScript().getRemainingUsage();
  log.debug('Governance', `${label}: ${1000 - remaining} units used, ${remaining} remaining`);
}

// Call before/after expensive operations:
checkGovernance('before-load');
const rec = record.load({ type, id }); // ⚡ ~10 units
checkGovernance('after-load');
```

### SuiteQL Field Discovery
```sql
-- Find all columns for a record type:
SELECT fieldname, label, fieldtype 
FROM customfield 
WHERE rectype = 'purchaseorder'
AND fieldname LIKE 'custbody_%'

-- Verify a field exists in a table:
SELECT transaction.amount FROM transaction WHERE id = 123
```

---

## DEBUGGING COMPLETION REPORT

```
🔍 DEBUG REPORT: [Issue Title]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Root Cause: [One clear sentence]
Pattern: [Error type / known pattern]

Fix Applied:
  File: [file]
  Change: [what changed]
  Lines: [before → after]

Governance impact: [unchanged / improved by X / minor increase]

Verification:
  ✅ Original bug no longer reproduced
  ✅ [N] regression tests passing
  ✅ Execution Log clean (no new errors)

Prevention: [How to avoid this in the future]
```
