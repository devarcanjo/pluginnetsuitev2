---
name: debug-error
type: domain
trigger: When investigating a specific NetSuite error
---

# Debug Error — NetSuite Error Diagnosis

## PURPOSE
Diagnose specific NetSuite errors using Execution Log analysis, governance profiling, and systematic investigation. Returns a diagnosis report with root cause and fix recommendation.

---

## DIAGNOSIS WORKFLOW

```
Input: Error message + context
  ↓
1. Parse error type and code
2. Map to known error patterns
3. Request evidence (Execution Log)
4. Form diagnosis
5. Recommend fix
```

---

## ERROR ANALYSIS TEMPLATE

```
ERROR ANALYSIS REQUEST:
  
  Error code: [SSS_MISSING_REQD_ARGUMENT / UNEXPECTED_ERROR / etc.]
  Error message: "[exact text]"
  
  Script ID: [customscript_...]
  Function: [beforeSubmit / afterSubmit / map / etc.]
  Line: [if available]
  
  Execution Log entry: [paste the full log entry]
  
  What was happening: [user action that triggered it]
  How often: [every time / intermittent]
  When started: [always / after change on date]
```

---

## NETSUITE-SPECIFIC ERROR PATTERNS

### SSS_MISSING_REQD_ARGUMENT
```
Common causes:
  - record.load() called without type or id
  - email.send() missing author or recipients
  - search.create() without type
  - query.runSuiteQL() without query string

Diagnosis:
  1. Find the API call that throws this
  2. Check which parameter is missing (error message usually says)
  3. Trace back to where the variable should have been set

Fix pattern:
  - Add validation before the API call
  - Use default values for optional params
  - Check for null/undefined before passing to API
```

### UNEXPECTED_ERROR (null reference)
```
Common causes:
  - getValue() on a field that doesn't exist on this record type
  - Accessing properties of null/undefined
  - Type mismatch in SuiteQL params

Diagnosis:
  1. Check the line number if available
  2. Look for getValue/getText calls near that line
  3. Verify the field exists on this record type

Fix pattern:
  - Add null check: || 0 or || '' or ?. operator
  - Verify field IDs against record type documentation
  - Use try/catch to identify the exact failing line
```

### RECORD_ALREADY_BEING_EDITED
```
Almost always caused by:
  - record.submitFields() or record.save() inside afterSubmit
  - This triggers the UE again → infinite loop

Diagnosis:
  1. Search for submitFields or save inside afterSubmit
  2. This is the root cause 99% of the time

Fix pattern:
  - Move field modifications to beforeSubmit
  - Use context.newRecord.setValue() instead of submitFields
  - In afterSubmit, only do reads or external integrations
```

### SSS_REQUEST_LIMIT_EXCEEDED
```
Governance limit exceeded.

Diagnosis:
  1. Add governance checkpoints to the script
  2. Run with a representative data set
  3. Find which API calls are most expensive

Fix pattern:
  - Replace record.load() with search.lookupFields() or SuiteQL
  - Replace N/search with N/query (SuiteQL) where possible
  - Batch operations (submitFields is cheaper than load+save)
  - Add usage.getRemainingUsage() guards
  - For Map/Reduce: reduce records per job run
```

### INVALID_SEARCH_COLUMN_NAME
```
Field doesn't exist in N/search for this record type.

Diagnosis:
  1. Check the column/filter field ID
  2. Verify it exists for this search type
  3. Check join syntax (entity.entityid vs just entityid)

Fix pattern:
  - Use SuiteQL to verify field names: 
    SELECT fieldname FROM customfield WHERE rectype = '[type]'
  - Check N/search API docs for exact column names
  - Use join syntax for joined fields: 'join.fieldname'
```

### USER_ERROR
```
A throw/error.create() in the script itself (intentional).

Diagnosis:
  1. Search for error.create or throw in the script
  2. Find which validation condition triggered it
  3. Check if the validation logic is correct

Fix pattern:
  - Review business logic for the condition
  - The error is intentional — is the validation correct?
  - If user is confused: improve error message
```

---

## GOVERNANCE PROFILING SCRIPT

Add this to any script temporarily to identify governance consumption:

```javascript
/**
 * Governance profiler — add temporarily to debug SSS_REQUEST_LIMIT_EXCEEDED
 * Remove before production deployment
 */
const GovernanceProfiler = (() => {
  const checkpoints = [];
  const getUsed = () => {
    const script = runtime.getCurrentScript();
    const limit = script.id.includes('userevent') ? 1000 : 10000;
    return limit - script.getRemainingUsage();
  };
  
  return {
    checkpoint: (label) => {
      const used = getUsed();
      const delta = checkpoints.length > 0 ? used - checkpoints[checkpoints.length - 1].used : 0;
      checkpoints.push({ label, used, delta });
      log.debug({ title: `⚡ [${label}]`, details: `Total: ${used} | Delta: +${delta}` });
    },
    summary: () => {
      log.audit({ 
        title: '⚡ GOVERNANCE SUMMARY', 
        details: checkpoints.map(c => `${c.label}: ${c.used} (+${c.delta})`).join('\n')
      });
    }
  };
})();

// Usage:
GovernanceProfiler.checkpoint('start');
const rec = record.load({ type, id }); // ⚡ ~10 units
GovernanceProfiler.checkpoint('after-load');
// ... more operations
GovernanceProfiler.summary();
```

---

## DIAGNOSIS REPORT TEMPLATE

```
🔍 ERROR DIAGNOSIS: [Error Type]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Error Code: [code]
Location: [script:function:line]

Root Cause:
  [One clear sentence explaining exactly what caused the error]

Evidence:
  [Execution log entry or code analysis that confirms the root cause]

Recommended Fix:
  File: [file]
  Change: [description]
  Code: [before/after snippet]

Prevention:
  [How to avoid this class of error in the future]

Governance Impact: [if applicable]
Testing Required: [what to test to confirm fix]
```
