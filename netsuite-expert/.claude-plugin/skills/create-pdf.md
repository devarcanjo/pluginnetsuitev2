---
name: create-pdf
type: domain
trigger: When creating PDF templates, invoice templates, or Advanced PDF/HTML documents
---

# Create PDF — Advanced PDF/HTML Template Generator

## PURPOSE
Generate NetSuite Advanced PDF/HTML templates for invoices, purchase orders, packing slips, and other business documents. Templates use FreeMarker for dynamic data binding.

---

## TEMPLATE STRUCTURE

### Basic PDF Template
```xml
<?xml version="1.0"?>
<!DOCTYPE pdf PUBLIC "-//big.faceless.org//report//2.1//EN" "report.dtd">
<pdf>
  <head>
    <style type="text/css">
      body { font-family: sans-serif; font-size: 10pt; }
      table { width: 100%; border-collapse: collapse; }
      th { background-color: #4a4a4a; color: white; padding: 5pt; text-align: left; }
      td { padding: 3pt; border-bottom: 1pt solid #dddddd; }
      .header { font-size: 16pt; font-weight: bold; color: #333333; }
      .label { font-weight: bold; color: #555555; }
      .amount { text-align: right; }
      .total { font-weight: bold; font-size: 11pt; }
    </style>
  </head>
  <body>
    <#-- Company Header -->
    <table>
      <tr>
        <td style="width: 50%;">
          <div class="header">${companyInformation.companyname}</div>
          <div>${companyInformation.addr1}</div>
          <div>${companyInformation.city}, ${companyInformation.state} ${companyInformation.zip}</div>
          <div>Phone: ${companyInformation.phone}</div>
        </td>
        <td style="width: 50%; text-align: right;">
          <div class="header">INVOICE</div>
          <div><span class="label">Invoice #:</span> ${record.tranid}</div>
          <div><span class="label">Date:</span> ${record.trandate?string['MM/dd/yyyy']}</div>
          <div><span class="label">Due Date:</span> ${record.duedate?string['MM/dd/yyyy']}</div>
        </td>
      </tr>
    </table>
    
    <br/>
    
    <#-- Bill To / Ship To -->
    <table>
      <tr>
        <td style="width: 50%;">
          <div class="label">BILL TO:</div>
          <div>${record.billname}</div>
          <div>${record.billaddr1}</div>
          <div>${record.billcity}, ${record.billstate} ${record.billzip}</div>
        </td>
        <td style="width: 50%;">
          <div class="label">SHIP TO:</div>
          <div>${record.shipname}</div>
          <div>${record.shipaddr1}</div>
          <div>${record.shipcity}, ${record.shipstate} ${record.shipzip}</div>
        </td>
      </tr>
    </table>
    
    <br/>
    
    <#-- Line Items -->
    <table>
      <thead>
        <tr>
          <th style="width: 10%;">#</th>
          <th style="width: 40%;">Item Description</th>
          <th style="width: 10%;">Qty</th>
          <th style="width: 15%;">Unit Price</th>
          <th style="width: 25%;" class="amount">Amount</th>
        </tr>
      </thead>
      <tbody>
        <#list record.item as line>
          <#if !line.ismainline?? || !line.ismainline>
            <tr>
              <td>${line_index + 1}</td>
              <td>
                <div>${line.item_display}</div>
                <#if line.description??><div style="color: #666;">${line.description}</div></#if>
              </td>
              <td>${line.quantity?string['0.##']}</td>
              <td class="amount">${line.rate?string['$#,##0.00']}</td>
              <td class="amount">${line.amount?string['$#,##0.00']}</td>
            </tr>
          </#if>
        </#list>
      </tbody>
    </table>
    
    <br/>
    
    <#-- Totals -->
    <table style="width: 40%; margin-left: 60%;">
      <tr>
        <td class="label">Subtotal:</td>
        <td class="amount">${record.subtotal?string['$#,##0.00']}</td>
      </tr>
      <#if record.taxtotal?? && record.taxtotal != 0>
        <tr>
          <td class="label">Tax:</td>
          <td class="amount">${record.taxtotal?string['$#,##0.00']}</td>
        </tr>
      </#if>
      <#if record.shippingcost?? && record.shippingcost != 0>
        <tr>
          <td class="label">Shipping:</td>
          <td class="amount">${record.shippingcost?string['$#,##0.00']}</td>
        </tr>
      </#if>
      <tr style="border-top: 2pt solid #333;">
        <td class="total">TOTAL DUE:</td>
        <td class="amount total">${record.total?string['$#,##0.00']}</td>
      </tr>
    </table>
    
    <#-- Custom Fields -->
    <#if record.memo?? && record.memo != ''>
      <br/>
      <div class="label">Notes:</div>
      <div>${record.memo}</div>
    </#if>
    
    <#-- Payment Terms -->
    <br/>
    <div style="text-align: center; color: #666; font-size: 8pt;">
      Payment terms: ${record.terms_display!''} | Thank you for your business!
    </div>
    
  </body>
</pdf>
```

---

## FREEMARKER COMMON PATTERNS

### Conditional rendering
```xml
<#if record.custbody_requires_approval == 'T'>
  <div style="color: red; font-weight: bold;">⚠ APPROVAL REQUIRED</div>
</#if>
```

### Number formatting
```xml
${record.amount?string['$#,##0.00']}     <!-- $1,234.56 -->
${record.quantity?string['0.###']}        <!-- 1.5 -->
${record.rate?string['#,##0.00']}         <!-- 1,234.56 -->
```

### Date formatting
```xml
${record.trandate?string['MM/dd/yyyy']}  <!-- 03/12/2026 -->
${record.trandate?string['MMMM d, yyyy']} <!-- March 12, 2026 -->
```

### Looping
```xml
<#list record.item as line>
  <#-- Skip mainline -->
  <#if !line.mainline>
    <tr>
      <td>${line.item_display}</td>
      <td>${line.amount?string['$#,##0.00']}</td>
    </tr>
  </#if>
</#list>
```

### Null-safe access
```xml
${record.memo!''?trim}     <!-- Empty string if null, then trim -->
${record.entity_display!'Unknown Vendor'}  <!-- Default value -->
```

---

## ADDING PDF TEMPLATE TO NETSUITE

1. Navigate to: Customization → Forms → PDF/HTML Templates → New
2. Name: `[Template Name]`
3. Script ID: `custform_[name]_pdf`
4. Type: Advanced PDF/HTML Template
5. Template content: paste XML above
6. Associate with: Transactions → [record type]

Or via SDF XML:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<advancedpdftemplate xmlns="http://www.netsuite.com/suitecloud/config">
  <scriptid>custform_invoice_custom_pdf</scriptid>
  <name>Custom Invoice PDF</name>
  <content>[CDATA[...template content...]]</content>
</advancedpdftemplate>
```
