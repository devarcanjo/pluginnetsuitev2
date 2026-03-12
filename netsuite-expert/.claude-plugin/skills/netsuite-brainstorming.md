---
name: netsuite-brainstorming
type: workflow
trigger: Any request to create, build, develop, or implement something new
hard-gate: NO CODE in this phase
---

# NetSuite Brainstorming — Socratic Design Session

## PURPOSE
Run a structured design conversation BEFORE writing any code. Understand the requirement fully, identify risks, estimate governance, and propose an architecture.

**HARD GATE:** If you start generating code during this phase, STOP. This skill explicitly forbids code generation.

---

## PHASE 1: CONTEXT GATHERING

Ask the following questions (adapt based on what's already known):

### Business Context
1. "What business problem does this solve? What happens today without this script?"
2. "Who triggers this? User action, scheduled, external API call, or workflow?"
3. "What record type(s) are involved? (Sales Order, Purchase Order, Invoice, Custom Record...)"
4. "Is this OneWorld? Which subsidiary/subsidiaries?"
5. "Is SuiteTax enabled on this account?"

### Technical Context
6. "At what point should the logic run? (before save, after save, on load, scheduled, triggered by REST call...)"
7. "What data does it need to READ? From which records/tables?"
8. "What data does it need to WRITE? Which fields/records?"
9. "Are there any external systems involved? (email, HTTP, 3rd party API)"
10. "Is there a volume concern? How many records per execution?"

### Constraints
11. "Any existing scripts on this record type I should know about? (governance conflicts)"
12. "Are there existing libraries or utilities I should reuse?"
13. "What's the target environment? Sandbox only → Production? Both?"

---

## PHASE 2: DESIGN PROPOSAL

After gathering context, present a structured design:

```
📐 DESIGN: [Feature Name]

Script Type: [UE / RL / MR / SL / CS / SS / WA]
  Rationale: [why this type was chosen over alternatives]

Architecture:
  [Description of the approach]

Modules Required:
  - N/record — [why]
  - N/query — [why]  
  - [other modules...]

Governance Budget:
┌─────────────────┬────────┬────────────┬──────────┬────────┐
│ Script          │ Type   │ Limit      │ Est.Cost │ Margin │
├─────────────────┼────────┼────────────┼──────────┼────────┤
│ [script_name]   │ [type] │ X,XXX un.  │ ~XX un.  │ XX%    │
└─────────────────┴────────┴────────────┴──────────┴────────┘

Governance breakdown:
  - record.load() × N = ~XX units
  - query.run() × N = ~XX units
  - submitFields() × N = ~XX units

SuiteTax impact: [Yes/No — explain]
OneWorld impact: [Yes/No — explain]
SAFE Guide concerns: [list any]

Risk Assessment:
  ⚠️ [Risk 1] — mitigation: [...]
  ⚠️ [Risk 2] — mitigation: [...]

Alternatives Considered:
  ❌ [Alternative 1] — rejected because: [...]
  ❌ [Alternative 2] — rejected because: [...]
```

---

## PHASE 3: DESIGN CONFIRMATION

After presenting the design:

```
Does this design meet your requirements?

1. ✅ Approve design → proceed to /write-plan
2. 🔄 Modify design → [describe what to change]
3. ❓ I have questions → [ask your questions]
4. ❌ Start over → [describe different approach]
```

**Do NOT proceed to write-plan without explicit approval.**

---

## DECISION MATRIX — Which Script Type?

| Trigger | Requirement | Best Type |
|---------|-------------|-----------|
| Record save | Validate before saving | User Event (beforeSubmit) |
| Record save | Notify after saving | User Event (afterSubmit) |
| Form load | Pre-populate fields | User Event (beforeLoad) |
| User clicks | Dynamic form behavior | Client Script |
| External system | Receive data via REST | RESTlet |
| External system | Send data via REST | Scheduled + N/https |
| Bulk processing | Process 1000+ records | Map/Reduce |
| Scheduled job | Daily/weekly processing | Scheduled Script |
| Custom UI page | Interactive dashboard | Suitelet |
| Document generation | Invoice/PO PDF | Advanced PDF template |
| Workflow step | Custom workflow action | Workflow Action Script |

---

## WHAT NOT TO DO

❌ DO NOT write any code
❌ DO NOT paste "here's what the script might look like"
❌ DO NOT say "I'll start with..." and then write code
❌ DO NOT skip questions because "the answer is obvious"
❌ DO NOT propose more than 1 architecture without explaining trade-offs
