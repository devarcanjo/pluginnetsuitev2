---
name: dispatching-parallel-agents
type: workflow
trigger: Multiple independent tasks that can run in parallel
template: flexible
---

# Dispatching Parallel Agents — Multi-Agent Parallel Execution

## PURPOSE
Split independent tasks across multiple agents running in parallel. Reduces total execution time for large implementations where tasks have no dependencies.

---

## WHEN TO USE

✅ USE when:
- Multiple scripts need to be created for DIFFERENT record types
- Test files can be written independently from each other
- Documentation can be generated while implementation runs
- Multiple independent bug fixes across different scripts

❌ DO NOT USE when:
- Task B reads output from Task A (sequential dependency)
- Tasks modify the SAME record type (governance conflict risk)
- Tasks share the SAME script deployment (ID collision risk)
- The total governance of parallel tasks could exceed limits

---

## CONFLICT DETECTION CHECKLIST

Before dispatching parallel agents, verify:

```
CONFLICT CHECK:
  [ ] No two tasks modify the same record type
  [ ] No two tasks use the same script ID
  [ ] No two tasks write to the same file
  [ ] No two tasks modify the same deployment XML
  [ ] No sequential dependency between tasks
  [ ] Total governance of all tasks combined is within limits

Result: [SAFE TO PARALLELIZE / CONFLICT DETECTED]

If conflict detected:
  Conflict: [describe]
  Resolution: [run sequentially / split differently]
```

---

## PARALLEL DISPATCH TEMPLATE

```
PARALLEL DISPATCH: [Feature Name]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Tasks being dispatched in parallel:

Agent 1: [agent name]
  Task: [description]
  Files: [list]
  Dependencies: None
  
Agent 2: [agent name]
  Task: [description]
  Files: [list]
  Dependencies: None

Agent 3: [agent name]
  Task: [description]
  Files: [list]
  Dependencies: None

Conflict check: ✅ No conflicts detected
Estimated time savings: ~[X] min (vs ~[Y] min sequential)

Dispatching...
```

---

## AGENT PROMPT TEMPLATE FOR PARALLEL TASKS

```
You are Agent [N] in a parallel execution. Your task is isolated.

## Your Task
[Full task specification]

## Files You Own (do not touch others)
[List exact files this agent should create/modify]

## Iron Laws
- @NApiVersion 2.1 only
- SuiteQL first (N/query over N/search)
- NO re-save in afterSubmit
- Governance annotation on all API calls: // ⚡ ~X units
- Naming convention: [prefix]_[name].js
- Error handling: try/catch + log.error()

## Output Required
1. Implementation file(s)
2. Test file(s) with Jest
3. Deployment XML
4. Governance report: ~X units of Y limit

## Deliverable Format
When done, output:
AGENT [N] COMPLETE:
  Files: [list]
  Governance: ~X units
  Tests: N/N passing
  Notes: [any issues]
```

---

## RESULTS AGGREGATION

After all parallel agents complete:

```
PARALLEL EXECUTION COMPLETE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Agent 1: [name] ✅
  Files: [list]
  Governance: ~X units
  Tests: N/N passing

Agent 2: [name] ✅
  Files: [list]
  Governance: ~X units
  Tests: N/N passing

Agent 3: [name] ✅
  Files: [list]
  Governance: ~X units
  Tests: N/N passing

AGGREGATE:
  Total files: [N]
  Total governance: ~[X] units
  Total tests: [N/N passing]
  Time saved: ~[X] min vs sequential

→ Running netsuite-reviewer on all outputs
→ Running verification-before-deploy
```

---

## SEQUENTIAL FALLBACK

If a conflict is detected after dispatch:

```
⚠️ PARALLEL EXECUTION PAUSED

Conflict detected between Agent [A] and Agent [B]:
  [Description of conflict]

Options:
1. Resolve conflict and re-dispatch
2. Switch to sequential execution (use executing-plans)
3. Redesign task boundaries

Recommendation: [option with reason]
```
