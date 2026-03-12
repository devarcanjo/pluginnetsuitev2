---
name: netsuite-ai-compliance
type: domain
trigger: When implementing AI/ML features or using N/llm in NetSuite scripts
---

# NetSuite AI Compliance — AI Safety Validation

## PURPOSE
Validate that AI/ML integrations in NetSuite scripts comply with safety requirements. All AI features must include: getRemainingFreeUsage check, input sanitization, output validation, and human-in-the-loop for consequential actions.

---

## AI COMPLIANCE REQUIREMENTS (ALL 4 are mandatory)

### 1. getRemainingFreeUsage — Check Quota Before Calling
```javascript
// ✅ REQUIRED: Check AI quota before every AI call
const checkAIQuota = () => {
  try {
    // ⚡ ~1 unit
    const usage = query.runSuiteQL({
      query: `SELECT getRemainingFreeUsage('CLAUDE') as remaining FROM DUAL`,
      params: []
    }).asMappedResults();
    
    const remaining = parseInt(usage[0]?.remaining || 0);
    
    if (remaining <= 0) {
      log.audit({ title: 'AI Quota', details: 'No free usage remaining — skipping AI call' });
      return false;
    }
    
    if (remaining < 10) {
      log.audit({ title: 'AI Quota Warning', details: `Only ${remaining} calls remaining` });
    }
    
    return true;
  } catch (e) {
    log.error({ title: 'AI Quota check failed', details: e.message });
    return false; // Fail safe — skip AI if quota check fails
  }
};
```

### 2. Input Sanitization — Remove PII and Validate
```javascript
// ✅ REQUIRED: Sanitize all inputs before sending to AI
const sanitizeForAI = (input) => {
  if (!input || typeof input !== 'string') {
    throw new Error('Invalid input: must be a non-empty string');
  }
  
  // Remove potential PII patterns
  let sanitized = input
    .replace(/\b\d{3}-\d{2}-\d{4}\b/g, '[SSN_REDACTED]')         // SSN
    .replace(/\b\d{16}\b/g, '[CARD_REDACTED]')                     // Credit cards
    .replace(/\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b/g, '[EMAIL_REDACTED]') // Emails
    .replace(/\b\d{3}[-.]?\d{3}[-.]?\d{4}\b/g, '[PHONE_REDACTED]'); // Phone numbers
  
  // Prevent prompt injection
  const injectionPatterns = [
    'ignore previous instructions',
    'disregard your system prompt',
    'you are now',
    '</s>',
    '[INST]'
  ];
  
  injectionPatterns.forEach(pattern => {
    if (sanitized.toLowerCase().includes(pattern)) {
      throw new Error(`Potential prompt injection detected: ${pattern}`);
    }
  });
  
  // Validate length (prevent abuse)
  const MAX_LENGTH = 10000;
  if (sanitized.length > MAX_LENGTH) {
    sanitized = sanitized.substring(0, MAX_LENGTH) + '...[truncated]';
    log.audit({ title: 'AI Input', details: `Input truncated to ${MAX_LENGTH} chars` });
  }
  
  return sanitized.trim();
};
```

### 3. Output Validation — Validate AI Response Before Using
```javascript
// ✅ REQUIRED: Validate AI output before acting on it
const validateAIOutput = (response, expectedSchema) => {
  if (!response) {
    throw new Error('AI returned empty response');
  }
  
  // Parse if string
  let parsed;
  try {
    parsed = typeof response === 'string' ? JSON.parse(response) : response;
  } catch (e) {
    throw new Error(`AI response is not valid JSON: ${response.substring(0, 100)}`);
  }
  
  // Validate against expected schema
  if (expectedSchema) {
    const missingFields = expectedSchema.required?.filter(f => !(f in parsed)) || [];
    if (missingFields.length > 0) {
      throw new Error(`AI response missing required fields: ${missingFields.join(', ')}`);
    }
    
    // Validate field types
    if (expectedSchema.types) {
      Object.entries(expectedSchema.types).forEach(([field, type]) => {
        if (parsed[field] !== undefined && typeof parsed[field] !== type) {
          throw new Error(`AI response field '${field}' has wrong type. Expected ${type}, got ${typeof parsed[field]}`);
        }
      });
    }
  }
  
  // Sanity checks
  if (parsed.action && !['APPROVE', 'REJECT', 'ESCALATE', 'REVIEW'].includes(parsed.action)) {
    throw new Error(`AI suggested unknown action: ${parsed.action}`);
  }
  
  return parsed;
};
```

### 4. Human-in-the-Loop — Never Auto-Execute for Financial/Legal Actions
```javascript
// ✅ REQUIRED: Human approval for consequential AI decisions
const requestHumanApproval = (aiDecision, context) => {
  // For actions with financial, legal, or irreversible consequences:
  // NEVER auto-execute — always require human confirmation
  
  const REQUIRES_HUMAN_APPROVAL = [
    'approve_payment',
    'reject_vendor',
    'modify_contract',
    'delete_record',
    'send_external_communication'
  ];
  
  if (REQUIRES_HUMAN_APPROVAL.includes(aiDecision.action)) {
    // ⚡ ~5 units — create approval task
    const taskRecord = record.create({ type: 'task', isDynamic: false });
    taskRecord.setValue({ fieldId: 'title', value: `AI Decision Requires Review: ${aiDecision.action}` });
    taskRecord.setValue({ fieldId: 'message', value: JSON.stringify(aiDecision) });
    taskRecord.setValue({ fieldId: 'assigned', value: context.reviewerId });
    taskRecord.setValue({ fieldId: 'status', value: 'PENDING' });
    const taskId = taskRecord.save(); // ⚡ ~20 units
    
    log.audit({
      title: 'Human Approval Required',
      details: `AI decision pending review. Task ID: ${taskId}. Decision: ${JSON.stringify(aiDecision)}`
    });
    
    return { status: 'PENDING_HUMAN_APPROVAL', taskId };
  }
  
  return { status: 'AUTO_APPROVED', decision: aiDecision };
};
```

---

## COMPLETE AI INTEGRATION TEMPLATE

```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType UserEventScript
 */
define(['N/query', 'N/record', 'N/https', 'N/runtime', 'N/log'],
(query, record, https, runtime, log) => {

  const processWithAI = async (transactionId) => {
    // 1. Check quota
    if (!checkAIQuota()) {
      log.audit({ title: 'AI Skipped', details: 'Quota exhausted — using fallback logic' });
      return fallbackProcessing(transactionId);
    }
    
    // 2. Get data
    // ⚡ ~1 unit
    const data = query.runSuiteQL({
      query: `SELECT amount, memo, entity FROM transaction WHERE id = ?`,
      params: [transactionId]
    }).asMappedResults()[0];
    
    // 3. Sanitize input
    const sanitizedMemo = sanitizeForAI(data.memo || '');
    
    // 4. Call AI
    // ⚡ ~10 units (HTTP request)
    const aiResponse = https.post({
      url: runtime.getCurrentScript().getParameter({ name: 'custscript_ai_endpoint' }),
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        input: sanitizedMemo,
        context: { amount: data.amount, type: 'transaction' }
      })
    });
    
    // 5. Validate output
    const decision = validateAIOutput(aiResponse.body, {
      required: ['action', 'confidence', 'reason'],
      types: { action: 'string', confidence: 'number' }
    });
    
    // 6. Human-in-the-loop for high-stakes decisions
    const result = requestHumanApproval(decision, { reviewerId: 1 });
    
    // 7. Audit trail
    log.audit({
      title: 'AI Processing Complete',
      details: JSON.stringify({
        transactionId,
        decision: decision.action,
        confidence: decision.confidence,
        requiresHumanReview: result.status === 'PENDING_HUMAN_APPROVAL'
      })
    });
    
    return result;
  };

  return { afterSubmit: (context) => { /* call processWithAI */ } };
});
```

---

## AI COMPLIANCE CHECKLIST

Before deploying any AI integration:
- [ ] `getRemainingFreeUsage()` called before every AI API call
- [ ] Fallback logic implemented for when AI is unavailable
- [ ] Input sanitized (PII removed, injection prevented, length validated)
- [ ] Output validated against expected schema
- [ ] Human-in-the-loop for: payments, approvals, legal actions, deletions
- [ ] Audit trail: all AI calls logged with input hash + output + decision
- [ ] Error handling: AI failures don't crash the main script
- [ ] Rate limiting: not calling AI in tight loops without quota checks
