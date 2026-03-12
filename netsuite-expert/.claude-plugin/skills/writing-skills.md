---
name: writing-skills
type: workflow
trigger: When creating a new skill for the NetSuite Expert plugin
template: flexible
---

# Writing Skills — Guide for Creating New Plugin Skills

## PURPOSE
Create a new skill for the NetSuite Expert plugin v2.1. Skills are markdown files that provide structured prompts for Claude to follow.

---

## SKILL FILE TEMPLATE

```markdown
---
name: [skill-name-kebab-case]
type: [workflow | domain]
trigger: [when this skill should activate]
template: [rigid | flexible]
---

# [Skill Name] — [One-line description]

## PURPOSE
[1-3 sentences explaining what this skill does and why it exists]

## [SECTION 1]
[Content...]

## [SECTION 2]
[Content...]

## [OUTPUT TEMPLATE]
[Template for the skill's output format]
```

---

## NAMING CONVENTIONS FOR SKILLS

| Skill category | Pattern | Examples |
|----------------|---------|----------|
| Creating artifacts | `create-*` | `create-script`, `create-pdf` |
| Reviewing artifacts | `review-*` | `review-code`, `review-governance` |
| Debugging | `debug-*` | `debug-error` |
| Fixing | `fix-*` | `fix-problem` |
| Workflow management | `[noun]-[verb]` | `netsuite-brainstorming`, `writing-plans` |
| Agent coordination | `[action]-[target]` | `dispatching-parallel-agents` |

---

## REQUIRED SECTIONS FOR ALL SKILLS

1. **PURPOSE** — What the skill does and when to use it
2. **TRIGGER** — Exact conditions that activate this skill
3. **MAIN CONTENT** — The skill's actual instructions/templates
4. **OUTPUT FORMAT** — What the output should look like
5. **IRON LAWS** — Any absolute rules this skill enforces

---

## NETSUITE-SPECIFIC CHECKLIST FOR NEW SKILLS

Before finalizing any skill, verify it handles:

- [ ] Governance cost implications (does the skill's output consider API unit costs?)
- [ ] SuiteQL-first requirement (does the skill promote SuiteQL over N/search?)
- [ ] SAFE Guide compliance (does the skill reference relevant SAFE Guide rules?)
- [ ] Naming conventions (does the skill enforce file naming prefixes?)
- [ ] @NApiVersion 2.1 (does the skill specify this for any generated code?)
- [ ] Error handling (does the skill require try/catch in generated code?)
- [ ] OneWorld/SuiteTax awareness (does the skill ask about these when relevant?)

---

## ADDING THE SKILL TO THE PLUGIN

After writing the skill:

1. Save to: `netsuite-expert/.claude-plugin/skills/[skill-name].md`
2. Add to `plugin.json` in the `skills` array:
   ```json
   {
     "name": "[skill-name]",
     "description": "[brief description]",
     "prompt": "skills/[skill-name].md"
   }
   ```
3. Add to `CLAUDE.md` in the Available Skills section
4. Add to `using-netsuite-expert.md` in the activation rules

---

## TESTING A NEW SKILL

To verify a skill works correctly:

```
Test 1: Manual trigger
  → Ask Claude to use [skill-name]
  → Verify Claude follows the skill's template
  → Check that iron laws are enforced

Test 2: Auto-trigger
  → Use a phrase from the skill's trigger conditions
  → Verify Claude activates the skill automatically
  → Check for correct output format

Test 3: Edge cases
  → Test with minimal input
  → Test with conflicting requirements
  → Verify graceful handling
```

---

## EXAMPLE: CREATING A SKILL

```
User: "I need a skill for creating custom workflow states"

Claude (following writing-skills):

1. Identifies: this is a domain skill (create-*)
2. Names it: create-workflow-state
3. Creates: .claude-plugin/skills/create-workflow-state.md
4. Updates: plugin.json skills array
5. Updates: CLAUDE.md available skills list
6. Updates: using-netsuite-expert.md activation rules
7. Tests: verifies skill activates correctly
```
