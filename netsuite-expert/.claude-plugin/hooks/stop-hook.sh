#!/usr/bin/env bash
# Hook: Stop
# Verifies that verification-before-deploy was run before Claude says "done".
# Outputs a reminder if the session involved SuiteScript files but no verification.

# Check if we're in a NetSuite project (look for SuiteScripts directory)
if [ ! -d "src/FileCabinet/SuiteScripts" ] && [ ! -d "SuiteScripts" ]; then
  # Not a NetSuite project, skip check
  exit 0
fi

# Check for JS files that were recently modified (within this session context)
MODIFIED_JS=$(find . -name "*.js" -path "*/SuiteScripts/*" -newer "$(git rev-parse --show-toplevel 2>/dev/null || echo '.')/.git/index" 2>/dev/null | head -5)

if [ -n "$MODIFIED_JS" ]; then
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "⚠️  STOP CHECK: NetSuite files were modified this session."
  echo ""
  echo "Modified SuiteScript files:"
  echo "$MODIFIED_JS" | while read -r f; do echo "  📁 $f"; done
  echo ""
  echo "IRON LAW: You cannot say 'done' or 'ready' without running"
  echo "          verification-before-deploy (/verify-deploy)."
  echo ""
  echo "If verification was already run and passed:"
  echo "  → Confirm: 'Verification was completed — [APROVADO/PASSED]'"
  echo ""
  echo "If verification was NOT run:"
  echo "  → Run: /verify-deploy"
  echo "  → Do NOT say the work is done until all 7 checkpoints pass"
  echo ""
  echo "Anti-rationalization reminder:"
  echo "  ❌ 'This should work' → Run tests and show output"
  echo "  ❌ 'I believe it's correct' → Verify and show evidence"
  echo "  ❌ 'Looks good to me' → Complete the verification checklist"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
fi

exit 0
