---
name: create-suiteapp
type: domain
trigger: When creating a complete SuiteApp package
---

# Create SuiteApp — Complete SuiteApp Package Generator

## PURPOSE
Generate a complete SuiteApp project structure with SDF manifest, deploy configuration, folder structure, and all required boilerplate files.

---

## SUITEAPP PROJECT STRUCTURE

```
[AppName]/
├── src/
│   ├── FileCabinet/
│   │   └── SuiteScripts/
│   │       └── [AppName]/
│   │           ├── ue_*.js
│   │           ├── cs_*.js
│   │           ├── sl_*.js
│   │           ├── rl_*.js
│   │           └── lib/
│   │               └── lib_*.js
│   └── Objects/
│       ├── customscript_*.xml
│       ├── customrecord_*.xml
│       ├── customlist_*.xml
│       └── customfield_*.xml
├── test/
│   ├── __mocks__/
│   │   └── N/
│   │       ├── record.js
│   │       ├── query.js
│   │       ├── search.js
│   │       ├── runtime.js
│   │       └── log.js
│   └── [scriptname].test.js
├── suitecloud.config.js
├── manifest.xml
├── deploy.xml
├── package.json
├── jest.config.js
└── README.md
```

---

## manifest.xml

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest projecttype="ACCOUNTCUSTOMIZATION">
  <projectname>[AppName]</projectname>
  <frameworkversion>1.0</frameworkversion>
  <publisheremail>[publisher@email.com]</publisheremail>
  <dependencies>
    <features>
      <feature required="true">SUITECLOUD</feature>
      <!-- Add features as needed: -->
      <!-- <feature required="false">MULTICURRENCY</feature> -->
      <!-- <feature required="false">SUBSIDIARIES</feature> -->
      <!-- <feature required="false">TAX</feature> -->
    </features>
  </dependencies>
</manifest>
```

---

## deploy.xml

```xml
<?xml version="1.0" encoding="UTF-8"?>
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
  <translationimports>
    <path>~/Translations/*</path>
  </translationimports>
</deploy>
```

---

## suitecloud.config.js

```javascript
const { SuiteCloudJestConfiguration } = require('@salto-io/suitecloud-unit-testing');

module.exports = SuiteCloudJestConfiguration.build({
  projectFolder: 'src',
  projectType: SuiteCloudJestConfiguration.ProjectType.ACCOUNT_CUSTOMIZATION
});
```

---

## package.json

```json
{
  "name": "[app-name-kebab]",
  "version": "1.0.0",
  "description": "[App description]",
  "scripts": {
    "test": "jest",
    "test:coverage": "jest --coverage",
    "test:watch": "jest --watch",
    "deploy:sandbox": "suitecloud project:deploy --authid sandbox",
    "deploy:production": "suitecloud project:deploy --authid production",
    "validate:sandbox": "suitecloud project:validate --authid sandbox",
    "validate:production": "suitecloud project:validate --authid production"
  },
  "devDependencies": {
    "@salto-io/suitecloud-unit-testing": "^1.0.0",
    "jest": "^29.0.0"
  }
}
```

---

## jest.config.js

```javascript
const { SuiteCloudJestConfiguration } = require('@salto-io/suitecloud-unit-testing');

module.exports = {
  ...SuiteCloudJestConfiguration.build({
    projectFolder: 'src',
    projectType: SuiteCloudJestConfiguration.ProjectType.ACCOUNT_CUSTOMIZATION
  }),
  testEnvironment: 'node',
  testMatch: ['**/test/**/*.test.js'],
  collectCoverageFrom: ['src/FileCabinet/SuiteScripts/**/*.js'],
  coverageThreshold: {
    global: { branches: 80, functions: 90, lines: 90, statements: 90 }
  }
};
```

---

## README.md TEMPLATE

```markdown
# [AppName] — NetSuite SuiteApp

## Overview
[1-2 sentence description]

## Features
- [Feature 1]
- [Feature 2]

## Scripts
| Script | Type | Purpose | Governance |
|--------|------|---------|------------|
| [filename] | [type] | [purpose] | ~X units |

## Installation
1. Clone this repository
2. `npm install`
3. Configure `suitecloud.config.js` with your account
4. `npm run validate:sandbox`
5. `npm run deploy:sandbox`

## Testing
```bash
npm test
npm run test:coverage
```

## Deployment
```bash
# Sandbox
npm run deploy:sandbox

# Production (after sandbox validation)
npm run deploy:production
```

## SAFE Guide Compliance
- SuiteScript version: 2.1
- Governance limits: [X]% of limit on busiest script
- SuiteTax: [N/A | Compliant]
- OneWorld: [N/A | Compliant]
```

---

## INITIALIZATION STEPS

After generating all files:

```bash
# 1. Initialize SuiteCloud project
suitecloud project:create \
  --type ACCOUNTCUSTOMIZATION \
  --projectname "[AppName]" \
  --publisherid "com.[company]" \
  --projectversion "1.0.0"

# 2. Install dependencies
npm install

# 3. Run initial tests
npm test

# 4. Validate against sandbox
suitecloud project:validate --authid sandbox

# 5. Deploy to sandbox
suitecloud project:deploy --authid sandbox
```
