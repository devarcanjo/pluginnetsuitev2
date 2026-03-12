#!/usr/bin/env bash
# Hook: PostToolUse (Write|Edit)
# Validates SuiteScript conventions after each file is written or edited.
# Only validates .js files inside SuiteScripts/ directories.

# Get the file path from environment (Claude Code passes this as env var)
FILE_PATH="${CLAUDE_TOOL_OUTPUT_FILE:-}"

# If no file path, try to get it from stdin or skip
if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Only validate JavaScript files in SuiteScripts directory
if [[ "$FILE_PATH" != *"SuiteScripts"* ]] || [[ "$FILE_PATH" != *.js ]]; then
  exit 0
fi

FILENAME=$(basename "$FILE_PATH")
VIOLATIONS=()
WARNINGS=()

# Check 1: @NApiVersion must be 2.1
if grep -q "@NApiVersion" "$FILE_PATH" 2>/dev/null; then
  if ! grep -q "@NApiVersion 2.1" "$FILE_PATH" 2>/dev/null; then
    VIOLATIONS+=("CRITICAL: @NApiVersion must be 2.1 (found different version)")
  fi
else
  VIOLATIONS+=("CRITICAL: Missing @NApiVersion 2.1 annotation")
fi

# Check 2: No SELECT * in SuiteQL
if grep -qiE "SELECT\s+\*" "$FILE_PATH" 2>/dev/null; then
  VIOLATIONS+=("CRITICAL: SELECT * found in SuiteQL query — always list explicit columns")
fi

# Check 3: No var declarations (use const/let)
if grep -qE "^\s*var\s+" "$FILE_PATH" 2>/dev/null; then
  WARNINGS+=("WARNING: 'var' declaration found — use 'const' or 'let' in SuiteScript 2.1")
fi

# Check 4: No N/search without N/query (SuiteQL-first mandate)
if grep -q "require('N/search')" "$FILE_PATH" 2>/dev/null || grep -q 'require("N/search")' "$FILE_PATH" 2>/dev/null; then
  if ! grep -q "require('N/query')" "$FILE_PATH" 2>/dev/null && ! grep -q 'require("N/query")' "$FILE_PATH" 2>/dev/null; then
    WARNINGS+=("WARNING: N/search used without N/query — consider SuiteQL (N/query) for better performance")
  fi
fi

# Check 5: No re-save in afterSubmit
if grep -q "afterSubmit" "$FILE_PATH" 2>/dev/null; then
  # Check for submitFields or save() calls inside afterSubmit
  AFTERSAVE=$(awk '/afterSubmit/,/^  \}/' "$FILE_PATH" 2>/dev/null | grep -E "submitFields|\.save\(")
  if [ -n "$AFTERSAVE" ]; then
    VIOLATIONS+=("CRITICAL: record.save() or submitFields() found in afterSubmit — causes infinite loop!")
  fi
fi

# Check 6: File naming convention
SCRIPT_TYPE=""
if grep -q "@NScriptType UserEventScript" "$FILE_PATH" 2>/dev/null; then
  SCRIPT_TYPE="ue_"
elif grep -q "@NScriptType ClientScript" "$FILE_PATH" 2>/dev/null; then
  SCRIPT_TYPE="cs_"
elif grep -q "@NScriptType Suitelet" "$FILE_PATH" 2>/dev/null; then
  SCRIPT_TYPE="sl_"
elif grep -q "@NScriptType Restlet" "$FILE_PATH" 2>/dev/null; then
  SCRIPT_TYPE="rl_"
elif grep -q "@NScriptType MapReduceScript" "$FILE_PATH" 2>/dev/null; then
  SCRIPT_TYPE="mr_"
elif grep -q "@NScriptType ScheduledScript" "$FILE_PATH" 2>/dev/null; then
  SCRIPT_TYPE="ss_"
elif grep -q "@NScriptType WorkflowActionScript" "$FILE_PATH" 2>/dev/null; then
  SCRIPT_TYPE="wa_"
fi

if [ -n "$SCRIPT_TYPE" ] && [[ "$FILENAME" != ${SCRIPT_TYPE}* ]]; then
  WARNINGS+=("WARNING: File '$FILENAME' should start with '${SCRIPT_TYPE}' for this script type")
fi

# Check 7: No console.log (use log.debug)
if grep -qE "console\.(log|error|warn|info)" "$FILE_PATH" 2>/dev/null; then
  VIOLATIONS+=("CRITICAL: console.log/error/warn found — use log.debug/audit/error instead")
fi

# Output results
if [ ${#VIOLATIONS[@]} -gt 0 ] || [ ${#WARNINGS[@]} -gt 0 ]; then
  echo ""
  echo "⚠️  SUITESCRIPT VALIDATION: $FILE_PATH"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  
  for v in "${VIOLATIONS[@]}"; do
    echo "  🔴 $v"
  done
  
  for w in "${WARNINGS[@]}"; do
    echo "  🟡 $w"
  done
  
  if [ ${#VIOLATIONS[@]} -gt 0 ]; then
    echo ""
    echo "  🛑 ${#VIOLATIONS[@]} CRITICAL violation(s) found. Fix before proceeding."
    exit 1  # Non-zero exit to signal violations to Claude
  fi
  
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
fi

exit 0
