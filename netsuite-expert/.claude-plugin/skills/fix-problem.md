---
name: fix-problem
type: domain
trigger: When fixing a specific bug or issue with minimum code change
---

# Fix Problem — Surgical Code Corrections

## PURPOSE
Apply minimum-blast-radius fixes. Understand the root cause fully before touching any code. One change at a time, with regression testing after each change.

---

## PRE-FIX PROTOCOL

Before changing anything:

```
PROBLEM ANALYSIS:
  Issue: [exact description]
  Symptom: [what the user sees]
  Root cause: [actual underlying cause]
  
  Files affected: [list — be specific]
  Lines affected: [estimate]
  Other code depending on changed code: [list]
  
  Governance impact: [will this change the governance cost?]
  Test impact: [which tests will be affected?]
  
  Risk level: [Low / Medium / High]
  Reason: [why this risk level]
```

---

## FIX PROTOCOL

1. **Understand first** — never touch code you don't understand
2. **One change at a time** — don't fix multiple things in one edit
3. **Test after each change** — confirm each change works
4. **Document the change** — comment WHY, not WHAT

---

## FIX TEMPLATES BY ERROR TYPE

### Null Reference Fix
```javascript
// ❌ BEFORE: Null reference error
const amount = context.newRecord.getValue({ fieldId: 'amount' });
if (amount > 50000) { ... }

// ✅ AFTER: Null-safe access
const amount = context.newRecord.getValue({ fieldId: 'amount' }) || 0;
if (amount > 50000) { ... }
```

### Governance Fix (record.load → lookupFields)
```javascript
// ❌ BEFORE: ⚡ ~10 units — too expensive for read-only
const rec = record.load({ type: record.Type.PURCHASE_ORDER, id: poId });
const amount = rec.getValue({ fieldId: 'amount' });
const vendor = rec.getValue({ fieldId: 'entity' });

// ✅ AFTER: ⚡ ~1 unit — lookupFields for read-only
const fields = search.lookupFields({
  type: record.Type.PURCHASE_ORDER,
  id: poId,
  columns: ['amount', 'entity']
});
const { amount, entity: vendor } = fields;
```

### afterSubmit Re-Save Fix
```javascript
// ❌ BEFORE: Infinite loop in afterSubmit
const afterSubmit = (context) => {
  const rec = context.newRecord;
  record.submitFields({ // ⚡ This triggers afterSubmit again!
    type: 'purchaseorder',
    id: rec.id,
    values: { custbody_processed: true }
  });
};

// ✅ AFTER: Move field update to beforeSubmit
const beforeSubmit = (context) => {
  // ⚡ ~0 units — direct field set before save
  context.newRecord.setValue({
    fieldId: 'custbody_processed',
    value: true
  });
};

const afterSubmit = (context) => {
  // ⚡ Use afterSubmit ONLY for external integrations
  // e.g., send email, call external API
};
```

### Missing Error Handling Fix
```javascript
// ❌ BEFORE: No error handling
const beforeSubmit = (context) => {
  const amount = context.newRecord.getValue({ fieldId: 'amount' });
  if (amount > 50000) {
    context.newRecord.setValue({ fieldId: 'custbody_flag', value: true });
  }
};

// ✅ AFTER: Proper error handling
const beforeSubmit = (context) => {
  try {
    const amount = context.newRecord.getValue({ fieldId: 'amount' }) || 0;
    const flagValue = parseFloat(amount) > 50000;
    context.newRecord.setValue({ fieldId: 'custbody_flag', value: flagValue });
    log.debug({ title: 'beforeSubmit', details: `Flag set to: ${flagValue}` });
  } catch (e) {
    log.error({ title: 'beforeSubmit error', details: `${e.name}: ${e.message}` });
    throw error.create({ name: 'VALIDATION_ERROR', message: e.message });
  }
};
```

### SuiteQL Fix (N/search → N/query)
```javascript
// ❌ BEFORE: ⚡ ~5-10 units — N/search
const results = search.create({
  type: search.Type.PURCHASE_ORDER,
  filters: [['internalid', 'is', poId]],
  columns: ['amount', 'entity']
}).run().getRange({ start: 0, end: 1 });

// ✅ AFTER: ⚡ ~1 unit — SuiteQL
const results = query.runSuiteQL({
  query: `SELECT amount, entity FROM transaction WHERE id = ? AND type = 'PurchOrd'`,
  params: [poId]
}).asMappedResults();
```

---

## FIX COMPLETION REPORT

```
🔧 FIX APPLIED: [Issue Title]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Root Cause: [One sentence]

Change Made:
  File: [filename]
  Lines: [before] → [after] (approximate)
  
  Before:
    [code snippet]
  
  After:
    [code snippet]
  
  Why: [explanation of WHY this fixes the issue]

Side Effects: [None / describe any]
Governance Impact: [unchanged / saved X units / added X units]

Verification:
  ✅ Original bug no longer reproduced
  ✅ [N] tests passing (including regression tests)
  ✅ No governance limit exceeded
```

---

## WHAT NOT TO DO

❌ Do not change unrelated code while fixing the bug
❌ Do not "improve" other parts of the file while you're there
❌ Do not add features as part of a bug fix
❌ Do not skip testing because "the fix is obvious"
❌ Do not remove error handling to make the code "simpler"
