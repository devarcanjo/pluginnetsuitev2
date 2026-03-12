---
name: create-script
type: domain
trigger: When creating any SuiteScript 2.1 script
---

# Create Script — SuiteScript 2.1 Generator

## PURPOSE
Generate complete, production-ready SuiteScript 2.1 scripts. All generated scripts include governance annotations, error handling, proper file naming, and deployment XML.

---

## PRE-GENERATION CHECKLIST

Before generating any script, confirm:
1. Script type selection (see decision matrix below)
2. File naming convention applied
3. Governance budget estimated
4. Required N/* modules identified
5. Deployment XML ID planned

---

## SCRIPT TYPE TEMPLATES

### User Event Script
```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType UserEventScript
 * @NModuleScope SameAccount
 */
define(['N/record', 'N/query', 'N/log', 'N/error'], (record, query, log, error) => {

  /**
   * Fires before record is submitted.
   * @param {Object} context
   * @param {record.Record} context.newRecord
   * @param {record.Record} context.oldRecord
   * @param {string} context.type - UserEventType enum
   */
  const beforeSubmit = (context) => {
    try {
      if (context.type !== context.UserEventType.CREATE &&
          context.type !== context.UserEventType.EDIT) {
        return;
      }
      // ⚡ ~1 unit — lookupFields is preferred over record.load for reading
      // Implementation here
      log.debug({ title: 'beforeSubmit', details: 'Completed successfully' });
    } catch (e) {
      log.error({ title: 'beforeSubmit error', details: e.message });
      throw error.create({ name: 'SCRIPT_ERROR', message: e.message });
    }
  };

  /**
   * Fires after record is submitted.
   * Use ONLY for external integrations, notifications, or reads.
   * NEVER call record.save() or submitRecord() here (infinite loop).
   */
  const afterSubmit = (context) => {
    try {
      // ⚡ External calls or reads only — NO save/submitRecord
      log.debug({ title: 'afterSubmit', details: 'Completed successfully' });
    } catch (e) {
      log.error({ title: 'afterSubmit error', details: e.message });
    }
  };

  /**
   * Fires when record is loaded in UI.
   */
  const beforeLoad = (context) => {
    try {
      // ⚡ Form customization only
    } catch (e) {
      log.error({ title: 'beforeLoad error', details: e.message });
    }
  };

  return { beforeLoad, beforeSubmit, afterSubmit };
});
```

### RESTlet Script
```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType Restlet
 * @NModuleScope SameAccount
 */
define(['N/record', 'N/query', 'N/log', 'N/error'], (record, query, log, error) => {

  const get = (requestParams) => {
    try {
      const { id, type } = requestParams;
      if (!id || !type) {
        throw error.create({ name: 'MISSING_PARAMS', message: 'id and type are required' });
      }
      // ⚡ ~1 unit — SuiteQL lookup
      const results = query.runSuiteQL({
        query: `SELECT id, trandate, amount FROM transaction WHERE id = ?`,
        params: [id]
      });
      return { success: true, data: results.asMappedResults() };
    } catch (e) {
      log.error({ title: 'GET error', details: e.message });
      return { success: false, error: e.message };
    }
  };

  const post = (requestBody) => {
    try {
      // ⚡ ~20 units — record.save()
      log.audit({ title: 'POST', details: JSON.stringify(requestBody) });
      return { success: true };
    } catch (e) {
      log.error({ title: 'POST error', details: e.message });
      return { success: false, error: e.message };
    }
  };

  const put = (requestBody) => {
    try {
      return { success: true };
    } catch (e) {
      log.error({ title: 'PUT error', details: e.message });
      return { success: false, error: e.message };
    }
  };

  const doDelete = (requestParams) => {
    try {
      return { success: true };
    } catch (e) {
      log.error({ title: 'DELETE error', details: e.message });
      return { success: false, error: e.message };
    }
  };

  return { get, post, put, 'delete': doDelete };
});
```

### Map/Reduce Script
```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType MapReduceScript
 * @NModuleScope SameAccount
 */
define(['N/record', 'N/query', 'N/runtime', 'N/log', 'N/email'], 
(record, query, runtime, log, email) => {

  /**
   * Returns input data for the Map stage.
   * @returns {Array|Object|search.Search|query.Query}
   */
  const getInputData = () => {
    try {
      // ⚡ ~1 unit — SuiteQL for input data
      return query.runSuiteQL({
        query: `SELECT id FROM transaction WHERE type = 'SalesOrd' AND status = 'SalesOrd:B'`
      });
    } catch (e) {
      log.error({ title: 'getInputData error', details: e.message });
      throw e;
    }
  };

  /**
   * Process each record — runs once per input row.
   * @param {MapReduceScript.MapContext} context
   */
  const map = (context) => {
    try {
      const remaining = runtime.getCurrentScript().getRemainingUsage();
      if (remaining < 100) {
        log.audit({ title: 'Low governance', details: `${remaining} units remaining` });
      }
      const data = JSON.parse(context.value);
      // ⚡ ~5 units — submitFields
      context.write({ key: data.id, value: JSON.stringify({ processed: true }) });
    } catch (e) {
      log.error({ title: `map error id=${context.key}`, details: e.message });
    }
  };

  /**
   * Aggregate map outputs by key.
   * @param {MapReduceScript.ReduceContext} context
   */
  const reduce = (context) => {
    try {
      const values = context.values.map(v => JSON.parse(v));
      log.debug({ title: `reduce key=${context.key}`, details: `${values.length} items` });
      context.write({ key: context.key, value: JSON.stringify({ count: values.length }) });
    } catch (e) {
      log.error({ title: `reduce error key=${context.key}`, details: e.message });
    }
  };

  /**
   * Final stage — runs once after all reduce operations complete.
   * @param {MapReduceScript.SummarizeContext} context
   */
  const summarize = (context) => {
    try {
      log.audit({ title: 'Map/Reduce complete', details: `Errors: ${context.mapSummary.error.count}` });
      if (context.mapSummary.error.count > 0) {
        // ⚡ ~10 units — email notification
        email.send({
          author: runtime.getCurrentUser().id,
          recipients: [runtime.getCurrentUser().email],
          subject: 'Map/Reduce completed with errors',
          body: `${context.mapSummary.error.count} errors encountered`
        });
      }
    } catch (e) {
      log.error({ title: 'summarize error', details: e.message });
    }
  };

  return { getInputData, map, reduce, summarize };
});
```

### Suitelet Script
```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType Suitelet
 * @NModuleScope SameAccount
 */
define(['N/ui/serverWidget', 'N/query', 'N/log', 'N/https'], 
(serverWidget, query, log, https) => {

  const onRequest = (context) => {
    try {
      if (context.request.method === 'GET') {
        handleGet(context);
      } else if (context.request.method === 'POST') {
        handlePost(context);
      }
    } catch (e) {
      log.error({ title: 'onRequest error', details: e.message });
      context.response.write({ output: `Error: ${e.message}` });
    }
  };

  const handleGet = (context) => {
    const form = serverWidget.createForm({ title: 'Dashboard' });
    // Build form...
    context.response.writePage({ pageObject: form });
  };

  const handlePost = (context) => {
    const { params } = context.request.parameters;
    // Process form submission...
    context.response.sendRedirect({
      type: https.RedirectType.SUITELET,
      identifier: runtime.getCurrentScript().id,
      id: runtime.getCurrentScript().deploymentId
    });
  };

  return { onRequest };
});
```

### Client Script
```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType ClientScript
 * @NModuleScope SameAccount
 */
define(['N/currentRecord', 'N/log', 'N/url'], (currentRecord, log, url) => {

  const pageInit = (context) => {
    log.debug({ title: 'pageInit', details: `mode: ${context.mode}` });
  };

  const fieldChanged = (context) => {
    try {
      const { currentRecord: rec, fieldId } = context;
      if (fieldId === 'amount') {
        const amount = rec.getValue({ fieldId: 'amount' });
        // React to field change
        log.debug({ title: 'fieldChanged', details: `amount: ${amount}` });
      }
    } catch (e) {
      log.error({ title: 'fieldChanged error', details: e.message });
    }
  };

  const saveRecord = (context) => {
    try {
      const { currentRecord: rec } = context;
      // Validate before save — return false to prevent save
      return true;
    } catch (e) {
      log.error({ title: 'saveRecord error', details: e.message });
      return false;
    }
  };

  return { pageInit, fieldChanged, saveRecord };
});
```

---

## DEPLOYMENT XML TEMPLATE

```xml
<?xml version="1.0" encoding="UTF-8"?>
<script xmlns="http://www.netsuite.com/suitecloud/config">
  <name>[Script Display Name]</name>
  <scriptid>customscript_[id]</scriptid>
  <scriptfile>[./SuiteScripts/[AppName]/[filename].js]</scriptfile>
  <scripttype>[USEREVENT|RESTLET|MAPREDUCE|SUITELET|CLIENTSCRIPT|SCHEDULEDSCRIPT]</scripttype>
  <isinactive>F</isinactive>
  <deploymentmodels>
    <deployment>
      <scriptid>customdeploy_[id]</scriptid>
      <title>[Deployment Name]</title>
      <isdeployed>T</isdeployed>
      <status>RELEASED</status>
      <recordtype>[purchaseorder|salesorder|invoice|etc]</recordtype>
      <executioneventtype>[BEFORESUBMIT|AFTERSUBMIT|BEFORELOAD]</executioneventtype>
    </deployment>
  </deploymentmodels>
</script>
```

---

## GOVERNANCE ANNOTATION STANDARDS

Every API call MUST have a governance comment:

```javascript
// ⚡ ~10 units
const rec = record.load({ type: record.Type.SALES_ORDER, id: soId });

// ⚡ ~1 unit (prefer over record.load for read-only access)
const fields = search.lookupFields({ type: 'salesorder', id: soId, columns: ['amount'] });

// ⚡ ~5 units
record.submitFields({ type: 'salesorder', id: soId, values: { status: 'SalesOrd:D' } });

// ⚡ ~1 unit
const results = query.runSuiteQL({ query: 'SELECT id, amount FROM transaction WHERE id = ?', params: [soId] });

// ⚡ ~20 units
const savedId = rec.save();
```
