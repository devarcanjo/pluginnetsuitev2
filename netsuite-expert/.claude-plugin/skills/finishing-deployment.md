---
name: finishing-deployment
type: workflow
trigger: After verification-before-deploy passes
template: rigid
options: 5
---

# Finishing Deployment — Deploy Options After Verification

## PURPOSE
Present structured deployment options after the verification checklist passes. Guide the user through deploying to Sandbox, Production, generating an SDF package, or handling other outcomes.

**Pre-condition:** `verification-before-deploy` must have passed (APROVADO status).

---

## OPTION MENU TEMPLATE

```
✅ Verification passed. Implementation is ready.

What would you like to do with this work?

1. 🧪 Deploy to Sandbox
2. 🚀 Deploy to Production  
3. 📦 Generate SDF Package (deploy manually later)
4. 📝 Keep as-is (commit to repo without deploying)
5. 🗑️ Discard this work

Which option? (1-5)
```

---

## OPTION 1: DEPLOY TO SANDBOX

```
🧪 SANDBOX DEPLOYMENT CHECKLIST
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Prerequisites:
  [ ] SuiteCloud CLI installed: npm install -g @salto-io/suitecloud-cli
  [ ] Sandbox account credentials configured
  [ ] SDF project initialized (suitecloud project:create)

Deployment Steps:
  1. Stage the project
     $ suitecloud project:validate --authid sandbox
     
  2. Deploy to sandbox
     $ suitecloud project:deploy --authid sandbox
     
  3. Verify in Sandbox NetSuite UI:
     - Navigate to: Customization → Scripts → Scripts
     - Confirm scripts are present and status = "Released"
     - Run a test transaction to trigger the script
     - Check Execution Log for errors

Post-deploy validation:
  [ ] Scripts visible in Customization → Scripts
  [ ] Deployments active and scoped correctly
  [ ] Test transaction completed without errors
  [ ] Execution Log shows expected log entries
  [ ] Governance consumption matches estimate

SDF commands:
  suitecloud project:validate --authid sandbox
  suitecloud project:deploy --authid sandbox
  suitecloud object:list --authid sandbox
```

---

## OPTION 2: DEPLOY TO PRODUCTION

```
🚀 PRODUCTION DEPLOYMENT CHECKLIST
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⚠️ WARNING: Production deployment affects live data. Proceed carefully.

Prerequisites:
  [ ] Sandbox deployment completed and validated
  [ ] Sandbox test results documented
  [ ] Change management approval obtained (if required)
  [ ] Maintenance window scheduled (if required)
  [ ] Rollback plan documented

Deployment Steps:
  1. Validate against production
     $ suitecloud project:validate --authid production
     
  2. Create deployment backup note
     Document: date, scripts deployed, version, deployer
     
  3. Deploy to production
     $ suitecloud project:deploy --authid production
     
  4. Immediate post-deploy checks (within 15 minutes):
     [ ] No new errors in System Notes
     [ ] No script error emails generated
     [ ] Test transaction completes successfully
     [ ] Governance consumption within expected range

Rollback procedure (if issues found):
  1. $ suitecloud object:delete --authid production --scriptid [ids]
  2. OR: Re-deploy previous version from version control

Documentation:
  [ ] Update release notes / CHANGELOG.md
  [ ] Notify stakeholders of deployment
  [ ] Close related tickets/issues
```

---

## OPTION 3: GENERATE SDF PACKAGE

```
📦 SDF PACKAGE GENERATION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Creating deployment package...

Package contents:
  📁 src/
    FileCabinet/SuiteScripts/[AppName]/
      [list all JS files]
  📁 Objects/
    [list all XML files]
  📄 manifest.xml
  📄 deploy.xml

manifest.xml (generated):
  ```xml
  <manifest projecttype="ACCOUNTCUSTOMIZATION">
    <projectname>[AppName]</projectname>
    <frameworkversion>1.0</frameworkversion>
    <dependencies>
      <features>
        <feature required="true">SUITECLOUD</feature>
      </features>
    </dependencies>
  </manifest>
  ```

deploy.xml (generated):
  ```xml
  <deploy>
    <configuration>
      <path>~/AccountConfiguration/*</path>
    </configuration>
    <files>
      <path>~/FileCabinet/*</path>
    </files>
    <objects>
      <path>~/Objects/*</path>
    </objects>
  </deploy>
  ```

To deploy later:
  $ suitecloud project:deploy --authid [authid]
  
Package saved to: ./[AppName]-sdf-package/
```

---

## OPTION 4: KEEP AS-IS

```
📝 COMMITTING TO REPOSITORY
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Files ready for commit:
  [list all created/modified files]

Suggested commit message:
  feat([AppName]): add [feature description]
  
  - [Script type]: [what it does]
  - Governance: ~[X] units of [Y] limit
  - Tests: [N] tests, [X]% coverage
  - SAFE Guide v2026.1 compliant

Commit with:
  git add .
  git commit -m "feat([AppName]): [description]"
  git push origin [branch]
```

---

## POST-DEPLOY REPORT TEMPLATE

```
📊 DEPLOYMENT REPORT: [AppName]
Date: [date]
Environment: [Sandbox/Production]
Deployed by: [name]

Scripts deployed:
  | Script               | Type | Governance (est → actual) |
  |----------------------|------|--------------------------|
  | ue_po_approval.js    | UE   | ~7 un. → [actual] un.    |

Issues encountered: [None / list]
Rollback needed: [No / Yes — reason]

Status: ✅ DEPLOYMENT SUCCESSFUL
```
