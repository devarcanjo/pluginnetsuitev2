---
name: executing-plans
type: workflow
trigger: When an approved plan exists and it's time to implement
template: rigid
batch-size: 3
---

# Executing Plans — Batch Implementation with Checkpoints

## PURPOSE
Implement an approved plan task-by-task in batches of 3 tasks, pausing for user approval after each batch.

**Pre-condition:** An approved plan from `writing-plans` must exist.

---

## EXECUTION RULES

1. Take **3 tasks at a time** (or fewer if < 3 remain)
2. Implement each task **completely** (not pseudocode, not TODOs)
3. Run tests after each task if applicable
4. After completing the batch, show a **batch completion report**
5. **PAUSE and ask for approval** before starting the next batch
6. Update the plan status after each batch

---

## IMPLEMENTATION STANDARDS

For every file created:
- ✅ Include `@NApiVersion 2.1` and `@NScriptType` annotations
- ✅ All require() paths must resolve to actual files
- ✅ No `var` — only `const` and `let`
- ✅ Error handling with try/catch
- ✅ Governance annotation on every API call: `// ⚡ ~X units`
- ✅ File path comment at top of file
- ✅ Structured logging: `log.debug/audit/error` (never console.log)

---

## BATCH COMPLETION REPORT TEMPLATE

```
✅ BATCH [N] COMPLETE (Tasks [X]-[Y] of [Total])
────────────────────────────────────────────────

Task [X]: [Task Name] ✅
  📁 [file path]
  ⚡ Governance: [actual] units (estimated: [estimate])
  🧪 Tests: [N/N passing] | [command to run]
  📝 Notes: [any deviations from plan]

Task [X+1]: [Task Name] ✅
  📁 [file path]
  ⚡ Governance: [actual] units (estimated: [estimate])
  🧪 Tests: [N/N passing] | [command to run]
  📝 Notes: [any deviations from plan]

Task [X+2]: [Task Name] ✅
  📁 [file path]
  ⚡ Governance: [actual] units (estimated: [estimate])
  🧪 Tests: [N/N passing] | [command to run]
  📝 Notes: [any deviations from plan]

────────────────────────────────────────────────
📊 BATCH SUMMARY:
  Tasks completed: [N] of [Total]
  Total governance so far: ~[X] units
  Estimated remaining: ~[X] units
  
  [Progress bar: ████████░░ 80% complete]

Continue with batch [N+1] (Tasks [A]-[B])?
  1. ✅ Yes, continue
  2. ✋ Pause — I want to review
  3. 🔄 Re-do task [N] — [reason]
  4. ➕ Add task: [description]
```

---

## FINAL BATCH REPORT

When all tasks are complete:

```
🎉 ALL TASKS COMPLETE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Files created:
  📁 [file 1]
  📁 [file 2]
  ...

Total governance: ~[X] units (estimated: ~[Y] units)
Tests: [N/N passing]

Next step: Run /verify-deploy before saying this is done.

Would you like to:
  1. 🔍 Run /verify-deploy now
  2. 📝 Review the code first
  3. 🧪 Run the full test suite
```

---

## ROLLBACK PROTOCOL

If a task fails or produces incorrect output:

1. Document what went wrong
2. Revert only the affected file(s)
3. Re-attempt with corrected approach
4. Note the deviation in the batch report

**Never silently fix something and pretend it worked the first time.**

---

## GOVERNANCE TRACKING

Throughout execution, maintain a running governance tally:

```
⚡ GOVERNANCE TRACKER:
  Task 1 (lib_po_validation.js): 0 units
  Task 2 (ue_po_approval.js): 7 units
  Task 3 (test suite): 0 units
  ─────────────────────────────────────
  Running total: 7 of 1,000 units (0.7%)
```

Alert if any single script approaches 80% of its limit.
