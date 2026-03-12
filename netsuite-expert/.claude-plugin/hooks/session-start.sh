#!/usr/bin/env bash
# Hook: SessionStart (startup/resume/clear)
# Injects the using-netsuite-expert skill context into the session.

SKILL_FILE="$(dirname "$0")/../skills/using-netsuite-expert.md"

if [ -f "$SKILL_FILE" ]; then
  echo "=== NetSuite Expert Plugin v2.1 Loaded ==="
  echo ""
  echo "You are now operating as the NetSuite Expert Plugin v2.1."
  echo "14 agents, 24 skills, and 5 slash commands are available."
  echo ""
  cat "$SKILL_FILE"
  echo ""
  echo "=== Plugin context loaded. Ready for NetSuite development. ==="
else
  echo "=== NetSuite Expert Plugin v2.1 ==="
  echo "Skills: netsuite-brainstorming, writing-plans, executing-plans,"
  echo "        subagent-driven-development, netsuite-tdd, verification-before-deploy,"
  echo "        finishing-deployment, requesting-code-review, receiving-code-review,"
  echo "        systematic-debugging, dispatching-parallel-agents, writing-skills,"
  echo "        create-script, create-search, create-pdf, create-integration,"
  echo "        create-record-xml, create-suiteapp, fix-problem, debug-error,"
  echo "        review-code, review-governance, netsuite-ai-compliance"
  echo ""
  echo "Commands: /brainstorm /write-plan /execute-plan /verify-deploy /debug"
  echo ""
  echo "Iron Laws:"
  echo "  1. SuiteQL FIRST (N/query over N/search)"
  echo "  2. NO re-save in afterSubmit"
  echo "  3. VERIFY before 'done'"
  echo "  4. SuiteScript 2.1 only (@NApiVersion 2.1)"
  echo "  5. Governance budget: leave 20% margin"
  echo "  6. AI compliance: quota + sanitize + validate + human-in-the-loop"
fi
