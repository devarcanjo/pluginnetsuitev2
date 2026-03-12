---
name: review-governance
type: domain
trigger: When analyzing governance consumption of scripts
---

# Review Governance — Governance Consumption Analysis

## PURPOSE
Perform detailed analysis of a script's governance consumption. Identify optimization opportunities, calculate actual vs estimated costs, and provide a refactoring plan if needed.

---

## GOVERNANCE COST TABLE

| API Call | Units | Notes |
|----------|-------|-------|
| `record.load()` | ~10 | Expensive — avoid for read-only |
| `record.save()` | ~20 | Most expensive single operation |
| `record.submitFields()` | ~5 | Cheaper than load+save |
| `record.copy()` | ~10 | Same as load |
| `search.lookupFields()` | ~1 | Best for single-record reads |
| `search.create().run()` per page | ~5-10 | Depends on result count |
| `query.runSuiteQL()` | ~1 | Most efficient for data reads |
| `email.send()` | ~10 | Same as HTTP request |
| `N/https request` | ~10 | HTTP calls |
| `N/file.load()` | ~10 | File cabinet access |
| `N/file.save()` | ~20 | File cabinet write |
| `record.submitFields()` multi | ~5 per call | Each call costs 5 |
| `task.create().submit()` | ~5 | Creating tasks |

---

## SCRIPT TYPE LIMITS

| Script Type | Limit | 80% Target |
|-------------|-------|------------|
| User Event | 1,000 | 800 |
| Client Script | 1,000 | 800 |
| Suitelet | 1,000 | 800 |
| RESTlet | 5,000 | 4,000 |
| Scheduled Script | 10,000 | 8,000 |
| Map/Reduce | 10,000/stage | 8,000/stage |
| Mass Update | 10,000 | 8,000 |
| Workflow Action | 1,000 | 800 |

---

## GOVERNANCE ANALYSIS REPORT TEMPLATE

```
⚡ GOVERNANCE ANALYSIS: [Script Name]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Script type: [type] | Limit: [X,XXX] units | Budget target: [X,XXX] units

CURRENT CONSUMPTION:
┌─────────────────────────────────┬──────────┬──────────┬──────────┐
│ Operation                       │ Quantity │ Cost/ea  │ Total    │
├─────────────────────────────────┼──────────┼──────────┼──────────┤
│ record.load()                   │ 2        │ ~10 un.  │ ~20 un.  │
│ search.lookupFields()           │ 1        │ ~1 un.   │ ~1 un.   │
│ record.submitFields()           │ 1        │ ~5 un.   │ ~5 un.   │
│ query.runSuiteQL()              │ 1        │ ~1 un.   │ ~1 un.   │
├─────────────────────────────────┼──────────┼──────────┼──────────┤
│ TOTAL                           │          │          │ ~27 un.  │
└─────────────────────────────────┴──────────┴──────────┴──────────┘

Usage: 27 / 1,000 units (2.7%) ✅ Well within budget

OPTIMIZATION OPPORTUNITIES:
┌─────────────────────────────────┬──────────────┬──────────────┐
│ Current                         │ Optimized    │ Savings      │
├─────────────────────────────────┼──────────────┼──────────────┤
│ record.load() × 2 = ~20 un.    │ lookupFields │ -19 units    │
│ (read-only access)              │ × 1 = ~1 un. │              │
├─────────────────────────────────┼──────────────┼──────────────┤
│ Total potential savings         │              │ -19 units    │
└─────────────────────────────────┴──────────────┴──────────────┘

OPTIMIZED TOTAL: ~8 units (0.8%)

VERDICT: ✅ Current: acceptable | Optimized: excellent
```

---

## OPTIMIZATION PATTERNS

### Pattern 1: Replace record.load() with lookupFields()
```javascript
// ❌ ⚡ ~10 units
const rec = record.load({ type: record.Type.PURCHASE_ORDER, id: poId });
const amount = rec.getValue({ fieldId: 'amount' });
const vendor = rec.getValue({ fieldId: 'entity' });

// ✅ ⚡ ~1 unit (save 9 units)
const { amount, entity: vendor } = search.lookupFields({
  type: record.Type.PURCHASE_ORDER,
  id: poId,
  columns: ['amount', 'entity']
});
```

### Pattern 2: Replace record.load() + save() with submitFields()
```javascript
// ❌ ⚡ ~30 units (load + save)
const rec = record.load({ type: 'salesorder', id });
rec.setValue({ fieldId: 'custbody_status', value: 'APPROVED' });
rec.save();

// ✅ ⚡ ~5 units (save 25 units)
record.submitFields({
  type: 'salesorder',
  id,
  values: { custbody_status: 'APPROVED' }
});
```

### Pattern 3: Replace N/search with SuiteQL
```javascript
// ❌ ⚡ ~5-10 units
const results = search.create({
  type: 'purchaseorder',
  filters: [['status', 'is', 'pendingapproval']],
  columns: ['internalid', 'amount', 'entity']
}).run().getRange({ start: 0, end: 100 });

// ✅ ⚡ ~1 unit (save 4-9 units)
const results = query.runSuiteQL({
  query: `SELECT id, amount, entity FROM transaction 
          WHERE type = 'PurchOrd' AND status = 'PurchOrd:B'`,
  params: []
}).asMappedResults();
```

### Pattern 4: Batch SuiteQL instead of loop
```javascript
// ❌ ⚡ ~10 units × N records
const ids = [1, 2, 3, 4, 5];
ids.forEach(id => {
  const rec = record.load({ type: 'purchaseorder', id }); // ⚡ ~10 un each
  // ...
});

// ✅ ⚡ ~1 unit total
const results = query.runSuiteQL({
  query: `SELECT id, amount FROM transaction WHERE id IN (1,2,3,4,5) AND type = 'PurchOrd'`,
  params: []
}).asMappedResults();
```

### Pattern 5: Add usage guard for bulk operations
```javascript
// ✅ Add governance guard in Map/Reduce or loops
const map = (context) => {
  const remaining = runtime.getCurrentScript().getRemainingUsage();
  if (remaining < 200) {
    log.audit({ 
      title: 'Governance guard triggered',
      details: `Only ${remaining} units remaining — stopping early`
    });
    return; // Skip remaining items (they'll be retried or handled in summarize)
  }
  // ... main logic
};
```

---

## WHEN GOVERNANCE IS CRITICAL

Alert immediately if:
- Any script exceeds 80% of its limit
- A single operation exceeds 500 units on a UE/CS script
- Map/Reduce has stages exceeding 8,000 units with real data
- A loop multiplies expensive operations (N calls × M records)
