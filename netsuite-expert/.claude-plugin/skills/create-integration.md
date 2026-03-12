---
name: create-integration
type: domain
trigger: When creating integrations with external systems, RESTlets, or APIs
---

# Create Integration — RESTlet + External Client Generator

## PURPOSE
Generate complete integrations between NetSuite and external systems. Includes the RESTlet endpoint, OAuth authentication, external client code, and error handling.

---

## INTEGRATION ARCHITECTURE TEMPLATE

```
External System ←→ NetSuite RESTlet ←→ NetSuite Records
     │                    │
     ↓                    ↓
OAuth 2.0/TBA      SuiteScript 2.1
Error handling     Governance tracking
Retry logic        Input validation
```

---

## RESTLET ENDPOINT (SERVER SIDE)

```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType Restlet
 * @NModuleScope SameAccount
 *
 * RESTlet for external system integration
 * Endpoint: https://[account].restlets.api.netsuite.com/app/site/hosting/restlet.nl
 *           ?script=[scriptId]&deploy=[deployId]
 */
define(['N/record', 'N/query', 'N/runtime', 'N/log', 'N/error'], 
(record, query, runtime, log, error) => {

  // Input validation helper
  const validateRequired = (params, fields) => {
    const missing = fields.filter(f => !params[f]);
    if (missing.length > 0) {
      throw error.create({
        name: 'MISSING_PARAMS',
        message: `Required parameters missing: ${missing.join(', ')}`
      });
    }
  };

  /**
   * GET — Retrieve data from NetSuite
   * Query params: type, id (or filters)
   */
  const get = (requestParams) => {
    try {
      log.audit({ title: 'RESTlet GET', details: JSON.stringify(requestParams) });
      
      const { type, id } = requestParams;
      validateRequired(requestParams, ['type', 'id']);
      
      // ⚡ ~1 unit — SuiteQL preferred over record.load
      const results = query.runSuiteQL({
        query: `SELECT id, tranid, trandate, amount, status FROM transaction WHERE id = ? AND type = ?`,
        params: [id, type]
      });
      
      const data = results.asMappedResults();
      if (!data || data.length === 0) {
        throw error.create({ name: 'NOT_FOUND', message: `Record ${type} ${id} not found` });
      }
      
      return { success: true, data: data[0] };
    } catch (e) {
      log.error({ title: 'RESTlet GET error', details: e.message });
      return { success: false, error: e.name, message: e.message };
    }
  };

  /**
   * POST — Create or update record in NetSuite
   * Body: { type, fields: {...}, lines: [...] }
   */
  const post = (requestBody) => {
    try {
      log.audit({ title: 'RESTlet POST', details: JSON.stringify(requestBody) });
      
      validateRequired(requestBody, ['type', 'fields']);
      
      const { type, fields, lines } = requestBody;
      
      // ⚡ ~20 units — record create + save
      const rec = record.create({ type, isDynamic: false });
      
      // Set header fields
      Object.entries(fields).forEach(([key, value]) => {
        rec.setValue({ fieldId: key, value });
      });
      
      // Set line items if provided
      if (lines && Array.isArray(lines)) {
        lines.forEach((line, index) => {
          Object.entries(line).forEach(([key, value]) => {
            rec.setSublistValue({ sublistId: 'item', fieldId: key, line: index, value });
          });
        });
      }
      
      const savedId = rec.save(); // ⚡ ~20 units
      
      return { success: true, id: savedId };
    } catch (e) {
      log.error({ title: 'RESTlet POST error', details: e.message });
      return { success: false, error: e.name, message: e.message };
    }
  };

  /**
   * PUT — Update existing record
   * Body: { type, id, fields: {...} }
   */
  const put = (requestBody) => {
    try {
      log.audit({ title: 'RESTlet PUT', details: JSON.stringify(requestBody) });
      
      validateRequired(requestBody, ['type', 'id', 'fields']);
      
      const { type, id, fields } = requestBody;
      
      // ⚡ ~5 units — submitFields preferred over record.load + save
      record.submitFields({
        type,
        id,
        values: fields
      });
      
      return { success: true, id };
    } catch (e) {
      log.error({ title: 'RESTlet PUT error', details: e.message });
      return { success: false, error: e.name, message: e.message };
    }
  };

  return { get, post, put };
});
```

---

## EXTERNAL CLIENT (CALLING NETSUITE)

### Node.js Client with TBA (Token-Based Authentication)
```javascript
// netsuite-client.js
const crypto = require('crypto');
const https = require('https');

class NetSuiteClient {
  constructor(config) {
    this.accountId = config.accountId;    // e.g., '1234567'
    this.consumerKey = config.consumerKey;
    this.consumerSecret = config.consumerSecret;
    this.tokenId = config.tokenId;
    this.tokenSecret = config.tokenSecret;
    this.scriptId = config.scriptId;       // customscript_id
    this.deployId = config.deployId;       // customdeploy_id
  }

  generateAuthHeader(method, url) {
    const timestamp = Math.floor(Date.now() / 1000);
    const nonce = crypto.randomBytes(16).toString('hex');
    
    const baseParams = {
      oauth_consumer_key: this.consumerKey,
      oauth_token: this.tokenId,
      oauth_signature_method: 'HMAC-SHA256',
      oauth_timestamp: timestamp,
      oauth_nonce: nonce,
      oauth_version: '1.0'
    };
    
    // Sort and encode params
    const sortedParams = Object.entries(baseParams)
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(v)}`)
      .join('&');
    
    const signatureBase = [
      method.toUpperCase(),
      encodeURIComponent(url.split('?')[0]),
      encodeURIComponent(sortedParams)
    ].join('&');
    
    const signingKey = `${encodeURIComponent(this.consumerSecret)}&${encodeURIComponent(this.tokenSecret)}`;
    const signature = crypto.createHmac('sha256', signingKey).update(signatureBase).digest('base64');
    
    const authParams = { ...baseParams, oauth_signature: signature, realm: this.accountId };
    const headerValue = 'OAuth ' + Object.entries(authParams)
      .map(([k, v]) => `${encodeURIComponent(k)}="${encodeURIComponent(v)}"`)
      .join(', ');
    
    return headerValue;
  }

  async request(method, params = {}, body = null) {
    const baseUrl = `https://${this.accountId}.restlets.api.netsuite.com/app/site/hosting/restlet.nl`;
    const queryParams = new URLSearchParams({
      script: this.scriptId,
      deploy: this.deployId,
      ...params
    });
    const url = `${baseUrl}?${queryParams}`;
    
    const headers = {
      'Authorization': this.generateAuthHeader(method, url),
      'Content-Type': 'application/json',
      'Accept': 'application/json'
    };
    
    const response = await fetch(url, {
      method,
      headers,
      body: body ? JSON.stringify(body) : undefined
    });
    
    if (!response.ok) {
      throw new Error(`NetSuite API error: ${response.status} ${response.statusText}`);
    }
    
    return response.json();
  }

  async getRecord(type, id) {
    return this.request('GET', { type, id });
  }

  async createRecord(type, fields, lines = []) {
    return this.request('POST', {}, { type, fields, lines });
  }

  async updateRecord(type, id, fields) {
    return this.request('PUT', {}, { type, id, fields });
  }
}

module.exports = NetSuiteClient;
```

---

## WEBHOOK HANDLER (INBOUND)

```javascript
/**
 * @NApiVersion 2.1
 * @NScriptType Restlet
 * Handles inbound webhooks from external systems
 */
define(['N/record', 'N/query', 'N/log', 'N/crypto', 'N/runtime'],
(record, query, log, crypto, runtime) => {

  // Verify webhook signature (HMAC validation)
  const verifySignature = (payload, signature, secret) => {
    const expected = crypto.createHmac({
      algorithm: crypto.HashAlg.SHA256,
      key: crypto.createSecretKey({ secret })
    }).update({ input: payload }).digest({ outputEncoding: crypto.Encoding.HEX });
    
    return expected === signature;
  };

  const post = (requestBody) => {
    try {
      const webhookSecret = runtime.getCurrentScript().getParameter({
        name: 'custscript_webhook_secret'
      });
      
      // Validate webhook signature if provided
      if (requestBody._signature && webhookSecret) {
        const payload = JSON.stringify(requestBody.data);
        if (!verifySignature(payload, requestBody._signature, webhookSecret)) {
          log.error({ title: 'Webhook', details: 'Invalid signature' });
          return { success: false, error: 'INVALID_SIGNATURE' };
        }
      }
      
      log.audit({ title: 'Webhook received', details: JSON.stringify(requestBody) });
      
      // Process webhook payload
      // ... implementation

      return { success: true, received: true };
    } catch (e) {
      log.error({ title: 'Webhook error', details: e.message });
      return { success: false, error: e.message };
    }
  };

  return { post };
});
```
