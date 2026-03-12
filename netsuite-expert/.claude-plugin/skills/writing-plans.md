---
name: writing-plans
type: workflow
trigger: After brainstorm design is approved
template: rigid
---

# Writing Plans — Implementation Plan Generator

## PURPOSE
Transform an approved design into a complete, structured implementation plan. Each task must be self-contained, clearly scoped, and include governance estimates and deployment artifacts.

**Pre-condition:** A brainstorm design must have been approved. If not, use `netsuite-brainstorming` first.

---

## PLAN TEMPLATE

```
📋 IMPLEMENTATION PLAN: [Feature Name]
Version: [date]
Based on: Design approved [date/session reference]

Total Governance: ~XX units | Limit: X,XXX un. | Margin: XX%
Total Tasks: N | Estimated time: ~XX min.
Dependencies: [list any cross-task dependencies]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## TASK TEMPLATE (repeat for each task)

```
Task [N]: [Task Name]
─────────────────────────────────────────────
📁 File: src/FileCabinet/SuiteScripts/[AppName]/[script_name].js
📦 Deploy: Objects/customscript_[id].xml

⚡ Governance estimate:
  - [API call] × [frequency] = ~[X] units
  - [API call] × [frequency] = ~[X] units
  Total: ~[X] units of [limit] limit ([X]% usage)

📝 Spec:
  [Numbered list of exact requirements this task must satisfy]
  1. [Requirement]
  2. [Requirement]
  ...

🔗 Dependencies: [Task N must complete before this / None]

✅ Done criteria:
  - [ ] File exists at correct path
  - [ ] All spec items implemented
  - [ ] Tests pass (if applicable)
  - [ ] Governance within budget
  - [ ] Deployment XML valid
```

---

## TASK TYPES & ORDER

Always sequence tasks in this order:
1. **Library/utility modules** (no dependencies)
2. **Main scripts** (depend on libraries)
3. **Tests** (depend on main scripts)
4. **Deployment XML** (depend on main scripts)
5. **Documentation** (optional, last)

---

## GOVERNANCE RULES FOR PLANS

- If total governance > 80% of limit → flag with ⚠️ and propose optimization
- If any single task > 50% of limit → split into sub-tasks
- Always calculate worst-case governance (max records, max iterations)

---

## VALIDATION CHECKLIST

Before presenting the plan, verify:

- [ ] Every task has a unique, meaningful name
- [ ] Every task has a specific file path (not "somewhere in SuiteScripts")
- [ ] Every task has a governance estimate
- [ ] Every task has deployment XML (or notes why it doesn't need one)
- [ ] Tasks are ordered by dependency
- [ ] Total governance is within 80% of limit
- [ ] SuiteQL is used instead of N/search where possible
- [ ] File naming follows conventions (ue_, cs_, sl_, rl_, mr_, ss_, wa_, lib_)
- [ ] Custom field IDs use correct prefixes (custbody_, custcol_, etc.)

---

## PLAN CONFIRMATION

After presenting the plan:

```
Plan ready for review.

Options:
1. ✅ Approve → use /execute-plan or subagent-driven-development
2. 🔄 Modify task [N] → [describe change]
3. ➕ Add task: [description]
4. ❌ Restart brainstorm → [what changed]
```

**Do NOT start implementing without explicit approval.**

---

## EXAMPLE OUTPUT

```
📋 IMPLEMENTATION PLAN: PO Approval Validation
Version: 2026-03-12
Based on: Approved design (User Event + submitFields approach)

Total Governance: ~21 units | Limit: 1,000 un. | Margin: 97.9%
Total Tasks: 4 | Estimated time: ~20 min.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Task 1: Create validation library
📁 File: src/FileCabinet/SuiteScripts/POApproval/lib/lib_po_validation.js
📦 Deploy: N/A (library module, no deploy needed)

⚡ Governance estimate: 0 units (pure logic, no API calls)

📝 Spec:
  1. Export validateAmount(amount, threshold) → Boolean
  2. Export formatCurrency(amount, currencyCode) → String
  3. Export getPOThreshold(subsidiaryId) → Number

✅ Done criteria:
  - [ ] All 3 functions exported
  - [ ] 100% unit test coverage
  - [ ] No N/* module imports (pure JS)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Task 2: Create User Event beforeSubmit
📁 File: src/FileCabinet/SuiteScripts/POApproval/ue_po_approval.js
📦 Deploy: Objects/customscript_ue_po_approval.xml

⚡ Governance estimate:
  - search.lookupFields() × 2 = ~2 units
  - record.submitFields() × 1 = ~5 units
  Total: ~7 units of 1,000 limit (0.7% usage)

📝 Spec:
  1. Trigger on beforeSubmit for purchaseorder record
  2. Load PO amount via lookupFields (not record.load)
  3. Compare amount vs threshold from lib_po_validation
  4. If amount > threshold: set custbody_requires_approval = true
  5. If amount ≤ threshold: set custbody_requires_approval = false

✅ Done criteria:
  - [ ] @NApiVersion 2.1
  - [ ] Uses N/query for lookups (not N/search)
  - [ ] Tests: 5/5 passing
  - [ ] Deploy XML matches script ID
```
