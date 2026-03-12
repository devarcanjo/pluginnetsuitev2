---
name: verification-before-deploy
type: workflow
trigger: Before saying any work is "done", "ready", or "working"
template: rigid
checkpoints: 7
---

# Verification Before Deploy — 7-Point Deployment Readiness Check

## PURPOSE
Provide real evidence (not assumptions) that an implementation is ready for deployment. Claude cannot say "done", "ready", "should work", or "provavelmente funciona" without completing this checklist.

**IRON LAW:** Every checkpoint requires REAL evidence. Statements like "I believe this works" or "this should be correct" are forbidden.

---

## ANTI-RATIONALIZATION TABLE

| Forbidden phrase | Translation | Required action |
|-----------------|-------------|-----------------|
| "This should work" | I haven't tested | RUN TESTS → show output |
| "I believe it's correct" | I haven't verified | VERIFY → show evidence |
| "It's probably fine" | I'm guessing | TEST → show results |
| "Looks good to me" | I'm rationalizing | SHOW actual test output |
| "The logic is sound" | Untested code | RUN the code |
| "No issues found" | Haven't actually checked | RUN the checklist |

---

## VERIFICATION CHECKLIST

```
✅ VERIFICATION PRÉ-DEPLOY
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. PROJECT VALIDATION
   ─────────────────────────────────────────
   [ ] All require() paths resolve to existing files
   [ ] No circular dependencies
   [ ] @NApiVersion 2.1 on all scripts
   [ ] @NScriptType matches deployment
   
   Evidence: [show file tree or grep output]

2. TEST SUITE
   ─────────────────────────────────────────
   [ ] All tests pass
   [ ] No skipped tests
   [ ] Coverage ≥ 80% lines
   
   Evidence: [show actual Jest/test output — not a summary]
   ```
   PASS test/ue_po_approval.test.js
     ✓ should set approval flag when amount > threshold (5ms)
     ✓ should not set flag when amount ≤ threshold (2ms)
     ✓ should handle missing amount gracefully (1ms)
   Tests: 3 passed, 3 total
   Coverage: Lines: 94.2%
   ```

3. GOVERNANCE BUDGET
   ─────────────────────────────────────────
   [ ] Each script is within 80% of its governance limit
   [ ] No re-save in afterSubmit
   [ ] SuiteQL used where possible
   
   Evidence: [show governance calculation table]
   ```
   | Script          | Type | Limit     | Cost   | Usage |
   |-----------------|------|-----------|--------|-------|
   | ue_po_approval  | UE   | 1,000 un. | 7 un.  | 0.7%  ✅ |
   ```

4. SUITEQL FIELD VALIDATION
   ─────────────────────────────────────────
   [ ] All fields used in SuiteQL queries actually exist
   [ ] All field IDs use correct prefixes (custbody_, custcol_, etc.)
   [ ] No SELECT * queries
   [ ] No 'contains' operator (use LIKE instead)
   
   Evidence: [show each field ID and confirm it exists]
   ```
   Field: amount → ✅ exists in 'transaction' table
   Field: entity → ✅ exists in 'transaction' table  
   Field: custbody_requires_approval → ✅ custom field, verified in Objects/
   ```

5. DEPLOYMENT XML
   ─────────────────────────────────────────
   [ ] All scripts have corresponding deployment XML
   [ ] Script IDs match between JS and XML
   [ ] Deployment is scoped to correct record types
   [ ] Custom record IDs are unique (no conflicts)
   
   Evidence: [show XML content or key fields]
   ```
   customscript_ue_po_approval:
     scriptId: "customscript_ue_po_approval" ✅ matches JS
     scriptFile: "SuiteScripts/POApproval/ue_po_approval.js" ✅
     deployments:
       - id: "customdeploy_ue_po_approval"
         recordType: "purchaseorder" ✅
         status: "RELEASED" ✅
   ```

6. SAFE GUIDE v2026.1 COMPLIANCE
   ─────────────────────────────────────────
   [ ] No re-save in afterSubmit
   [ ] Script type is minimum-privilege for the requirement
   [ ] All error cases have proper error handling
   [ ] Logs use log.debug/audit/error (not console.log)
   [ ] If SuiteTax: tax fields handled correctly
   [ ] If OneWorld: subsidiary filtering applied
   [ ] If AI integration: getRemainingFreeUsage + sanitize + validate + human-in-the-loop
   
   Evidence: [show code snippets for each checked item]

7. NAMING CONVENTIONS
   ─────────────────────────────────────────
   [ ] Script file names use correct prefix (ue_, cs_, sl_, rl_, mr_, ss_, wa_, lib_)
   [ ] Custom fields use correct prefix (custbody_, custcol_, custitem_, custentity_)
   [ ] Script IDs use customscript_ prefix
   [ ] Deploy IDs use customdeploy_ prefix
   [ ] Custom records use customrecord_ prefix
   
   Evidence: [list all files and IDs with prefix check]
```

---

## RESULTS TEMPLATE

```
📊 VERIFICAÇÃO COMPLETA

┌──────────────────────────────┬────────┬──────────────────────────┐
│ Checkpoint                   │ Status │ Evidence                 │
├──────────────────────────────┼────────┼──────────────────────────┤
│ 1. Project Validation        │ ✅     │ [brief summary]          │
│ 2. Test Suite                │ ✅     │ 5/5 passing, 94% cov.   │
│ 3. Governance Budget         │ ✅     │ 7 of 1,000 units (0.7%) │
│ 4. SuiteQL Fields            │ ✅     │ 3 fields verified        │
│ 5. Deployment XML            │ ✅     │ 1 script, 1 deploy       │
│ 6. SAFE Guide                │ ✅     │ All checks passed        │
│ 7. Naming Conventions        │ ✅     │ All prefixes correct      │
└──────────────────────────────┴────────┴──────────────────────────┘

RESULTADO: ✅ APROVADO PARA DEPLOY

Proceed with: /finishing-deployment (or `finishing-deployment` skill)
```

---

## FAILURE PROTOCOL

If any checkpoint fails:
1. Mark it ❌ with the specific failure
2. Fix the issue
3. Re-run ONLY the failed checkpoint
4. Do not skip to the next step until the checkpoint passes

```
RESULTADO: ❌ BLOQUEADO

Failed checkpoints:
  ❌ Checkpoint 2: 1 test failing
    → test/ue_po_approval.test.js: "should handle missing amount" FAILED
    → Error: Cannot read property 'getValue' of undefined
    
  ❌ Checkpoint 5: Missing deployment XML
    → No XML found for customscript_ue_po_approval

Action required: Fix failures before deployment.
```
