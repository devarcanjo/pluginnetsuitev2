---
name: create-search
type: domain
trigger: When creating Saved Searches or SuiteQL queries
---

# Create Search — Saved Searches and SuiteQL Generator

## PURPOSE
Generate validated Saved Searches and SuiteQL queries for NetSuite. Always validates that fields exist before using them. SuiteQL is preferred over N/search for server-side queries.

---

## SuiteQL vs N/search Decision

| Use SuiteQL (N/query) when... | Use N/search when... |
|-------------------------------|---------------------|
| Server-side data retrieval | Creating a Saved Search for UI display |
| Performance is important (1 unit vs 5-10) | Need keyword search capabilities |
| Simple data lookups | Complex filters not expressible in SQL |
| Scheduled/Map-Reduce scripts | Portlets or dashboards |
| RESTlet data queries | N/search has specific feature not in SuiteQL |

---

## SUITEQL TEMPLATES

### Basic Query
```javascript
/**
 * @NApiVersion 2.1
 */
define(['N/query', 'N/log'], (query, log) => {

  const searchTransactions = (type, status, fromDate) => {
    try {
      // ⚡ ~1 unit per SuiteQL execution
      const results = query.runSuiteQL({
        query: `
          SELECT 
            t.id,
            t.trandate,
            t.amount,
            t.entity,
            t.status
          FROM transaction t
          WHERE t.type = ?
            AND t.status = ?
            AND t.trandate >= ?
          ORDER BY t.trandate DESC
        `,
        params: [type, status, fromDate]
      });
      
      return results.asMappedResults();
    } catch (e) {
      log.error({ title: 'searchTransactions error', details: e.message });
      return [];
    }
  };

  return { searchTransactions };
});
```

### SuiteQL with JOINs
```javascript
const searchWithJoins = () => {
  // ⚡ ~1 unit
  const results = query.runSuiteQL({
    query: `
      SELECT 
        t.id AS transactionId,
        t.trandate,
        t.amount,
        e.entityid AS vendorId,
        e.companyname AS vendorName,
        tl.item,
        tl.quantity,
        tl.rate,
        tl.amount AS lineAmount
      FROM transaction t
      INNER JOIN entity e ON e.id = t.entity
      INNER JOIN transactionLine tl ON tl.transaction = t.id
      WHERE t.type = 'PurchOrd'
        AND t.status IN ('PurchOrd:B', 'PurchOrd:D')
        AND tl.mainline = 'F'
      ORDER BY t.trandate DESC
    `,
    params: []
  });
  
  return results.asMappedResults();
};
```

### SuiteQL with Custom Fields
```javascript
const searchWithCustomFields = () => {
  // Custom fields in SuiteQL: use the field's script ID (not internal ID)
  // ⚡ ~1 unit
  const results = query.runSuiteQL({
    query: `
      SELECT 
        t.id,
        t.trandate,
        t.custbody_approval_status,    -- Custom body field
        tl.custcol_item_category        -- Custom column field
      FROM transaction t
      INNER JOIN transactionLine tl ON tl.transaction = t.id
      WHERE t.custbody_approval_status = 'PENDING'
        AND tl.mainline = 'F'
    `,
    params: []
  });
  
  return results.asMappedResults();
};
```

---

## N/SEARCH TEMPLATES

### Saved Search Creation
```javascript
/**
 * @NApiVersion 2.1
 */
define(['N/search', 'N/log'], (search, log) => {

  const createPOSearch = () => {
    try {
      // ⚡ ~5-10 units per result page
      const mySearch = search.create({
        type: search.Type.PURCHASE_ORDER,
        filters: [
          search.createFilter({
            name: 'mainline',
            operator: search.Operator.IS,
            values: ['T']
          }),
          search.createFilter({
            name: 'status',
            operator: search.Operator.ANYOF,
            values: ['PurchOrd:B', 'PurchOrd:D']  // Pending Supervisor, Pending Receipt
          }),
          search.createFilter({
            name: 'trandate',
            operator: search.Operator.ONORAFTER,
            values: ['30 days ago']
          })
        ],
        columns: [
          search.createColumn({ name: 'tranid', label: 'PO Number' }),
          search.createColumn({ name: 'trandate', label: 'Date', sort: search.Sort.DESC }),
          search.createColumn({ name: 'entity', label: 'Vendor' }),
          search.createColumn({ name: 'amount', label: 'Amount' }),
          search.createColumn({ name: 'status', label: 'Status' })
        ]
      });
      
      const allResults = [];
      let start = 0;
      const PAGE_SIZE = 1000;
      
      // Paginated result fetch
      let results = mySearch.run().getRange({ start, end: start + PAGE_SIZE });
      while (results && results.length > 0) {
        allResults.push(...results);
        if (results.length < PAGE_SIZE) break;
        start += PAGE_SIZE;
        results = mySearch.run().getRange({ start, end: start + PAGE_SIZE });
      }
      
      return allResults.map(r => ({
        id: r.id,
        poNumber: r.getValue({ name: 'tranid' }),
        date: r.getValue({ name: 'trandate' }),
        vendor: r.getText({ name: 'entity' }),
        amount: r.getValue({ name: 'amount' }),
        status: r.getText({ name: 'status' })
      }));
    } catch (e) {
      log.error({ title: 'createPOSearch error', details: e.message });
      return [];
    }
  };

  return { createPOSearch };
});
```

---

## FIELD VALIDATION RULES

**BEFORE using any field in a query, verify it exists:**

```sql
-- Verify table columns exist:
SELECT fieldname FROM customfield WHERE rectype = 'purchaseorder'

-- Common NetSuite table → field mappings:
-- transaction: id, trandate, amount, entity, type, status, tranid, memo
-- transactionLine: id, transaction, item, quantity, rate, amount, mainline
-- entity: id, entityid, companyname, email, phone
-- item: id, itemid, displayname, description, salesprice
-- employee: id, entityid, firstname, lastname, email
```

**NEVER:**
- `SELECT *` — always list explicit columns
- Use `CONTAINS` operator — use `LIKE '%value%'` instead
- Use field IDs without verifying they exist
- Skip null checks on optional fields

---

## COMMON SUITEQL TABLE NAMES

| Record Type | SuiteQL Table |
|-------------|---------------|
| Transaction (all) | `transaction` |
| Transaction lines | `transactionLine` |
| Customer/Vendor | `entity` |
| Item | `item` |
| Employee | `employee` |
| Custom Record | `customrecord_[id]` |
| File Cabinet | `file` |
| Department | `department` |
| Class | `classification` |
| Location | `location` |
| Subsidiary | `subsidiary` |
| Currency | `currency` |
