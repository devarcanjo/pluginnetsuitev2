---
name: create-record-xml
type: domain
trigger: When creating custom record definitions for SDF deployment
---

# Create Record XML — Custom Record SDF XML Generator

## PURPOSE
Generate SDF-compatible XML definitions for custom records, custom fields, and custom lists. All XML is validated for required attributes and naming conventions before output.

---

## CUSTOM RECORD TEMPLATE

```xml
<?xml version="1.0" encoding="UTF-8"?>
<customrecordtype xmlns="http://www.netsuite.com/suitecloud/config">
  <!-- Required: scriptid format: customrecord_[name] -->
  <scriptid>customrecord_approval_log</scriptid>
  <name>Approval Log</name>
  <description>Tracks approval events for transactions requiring authorization</description>
  
  <!-- Record access settings -->
  <accesstype>CUSTRECORDENTRYPERM</accesstype>
  <allowattachments>T</allowattachments>
  <allowinlineediting>F</allowinlineediting>
  <allowquickadd>F</allowquickadd>
  <allowuiaccess>T</allowuiaccess>
  <enablenumbering>T</enablenumbering>
  <isordered>F</isordered>
  <numberingprefix>APL-</numberingprefix>
  <numberingmindigits>5</numberingmindigits>
  
  <!-- Custom fields for this record -->
  <fields>
    <customrecordcustomfield>
      <scriptid>custrecord_approval_transaction</scriptid>
      <label>Transaction</label>
      <fieldtype>SELECT</fieldtype>
      <selectrecordtype>-112</selectrecordtype>  <!-- -112 = Transaction -->
      <ismandatory>T</ismandatory>
      <storevalue>T</storevalue>
      <isglobalserch>T</isglobalserch>
    </customrecordcustomfield>
    
    <customrecordcustomfield>
      <scriptid>custrecord_approval_approver</scriptid>
      <label>Approver</label>
      <fieldtype>SELECT</fieldtype>
      <selectrecordtype>-4</selectrecordtype>  <!-- -4 = Employee -->
      <ismandatory>F</ismandatory>
      <storevalue>T</storevalue>
    </customrecordcustomfield>
    
    <customrecordcustomfield>
      <scriptid>custrecord_approval_status</scriptid>
      <label>Status</label>
      <fieldtype>SELECT</fieldtype>
      <selectrecordtype>customlist_approval_status</selectrecordtype>
      <ismandatory>T</ismandatory>
      <storevalue>T</storevalue>
    </customrecordcustomfield>
    
    <customrecordcustomfield>
      <scriptid>custrecord_approval_date</scriptid>
      <label>Approval Date</label>
      <fieldtype>DATETIMETZ</fieldtype>
      <ismandatory>F</ismandatory>
      <storevalue>T</storevalue>
    </customrecordcustomfield>
    
    <customrecordcustomfield>
      <scriptid>custrecord_approval_comments</scriptid>
      <label>Comments</label>
      <fieldtype>TEXTAREA</fieldtype>
      <ismandatory>F</ismandatory>
      <storevalue>T</storevalue>
      <maxlength>4000</maxlength>
    </customrecordcustomfield>
    
    <customrecordcustomfield>
      <scriptid>custrecord_approval_amount</scriptid>
      <label>Transaction Amount</label>
      <fieldtype>CURRENCY</fieldtype>
      <ismandatory>F</ismandatory>
      <storevalue>T</storevalue>
    </customrecordcustomfield>
  </fields>
</customrecordtype>
```

---

## CUSTOM LIST TEMPLATE

```xml
<?xml version="1.0" encoding="UTF-8"?>
<customlist xmlns="http://www.netsuite.com/suitecloud/config">
  <scriptid>customlist_approval_status</scriptid>
  <name>Approval Status</name>
  <description>Status values for approval workflow</description>
  <isOrdered>F</isOrdered>
  <customvalues>
    <customvalue>
      <scriptid>val_pending</scriptid>
      <value>Pending</value>
      <abbreviation>PEND</abbreviation>
      <isinactive>F</isinactive>
    </customvalue>
    <customvalue>
      <scriptid>val_approved</scriptid>
      <value>Approved</value>
      <abbreviation>APPR</abbreviation>
      <isinactive>F</isinactive>
    </customvalue>
    <customvalue>
      <scriptid>val_rejected</scriptid>
      <value>Rejected</value>
      <abbreviation>REJT</abbreviation>
      <isinactive>F</isinactive>
    </customvalue>
    <customvalue>
      <scriptid>val_escalated</scriptid>
      <value>Escalated</value>
      <abbreviation>ESCL</abbreviation>
      <isinactive>F</isinactive>
    </customvalue>
  </customvalues>
</customlist>
```

---

## CUSTOM BODY FIELD (Transaction Field)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<customfield xmlns="http://www.netsuite.com/suitecloud/config"
             xsi:type="transactionbodycustomfield">
  <scriptid>custbody_requires_approval</scriptid>
  <label>Requires Approval</label>
  <fieldtype>CHECKBOX</fieldtype>
  <ismandatory>F</ismandatory>
  <storevalue>T</storevalue>
  <isglobalserch>F</isglobalserch>
  <displaytype>HIDDEN</displaytype>
  
  <!-- Apply to specific transaction types -->
  <appliesto>
    <purchaseorder>T</purchaseorder>
    <salesorder>F</salesorder>
    <invoice>F</invoice>
  </appliesto>
</customfield>
```

---

## FIELD TYPES REFERENCE

| Field Type | XML Value | Use For |
|------------|-----------|---------|
| Text (short) | `TEXT` | Names, IDs, codes |
| Text (long) | `TEXTAREA` | Descriptions, notes |
| Integer | `INTEGER` | Counts, quantities |
| Decimal | `FLOAT` | Measurements |
| Currency | `CURRENCY` | Monetary values |
| Date | `DATE` | Calendar dates |
| Date + Time | `DATETIMETZ` | Timestamps |
| Checkbox | `CHECKBOX` | Boolean flags |
| Dropdown | `SELECT` | List values |
| Multi-select | `MULTISELECT` | Multiple values |
| URL | `URL` | Web links |
| Email | `EMAIL` | Email addresses |
| Phone | `PHONE` | Phone numbers |
| Rich Text | `RICHTEXT` | HTML content |
| File | `DOCUMENT` | File attachments |

---

## NAMING VALIDATION CHECKLIST

Before generating XML, verify:
- [ ] `customrecord_` prefix on record script IDs
- [ ] `customlist_` prefix on list script IDs
- [ ] `custrecord_` prefix on custom record fields
- [ ] `custbody_` prefix on transaction body fields
- [ ] `custcol_` prefix on transaction column fields
- [ ] `custitem_` prefix on item fields
- [ ] `custentity_` prefix on entity (customer/vendor) fields
- [ ] Script IDs are unique (no conflicts with existing records)
- [ ] Field labels are clear and concise
