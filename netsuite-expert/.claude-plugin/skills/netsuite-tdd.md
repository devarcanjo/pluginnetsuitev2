---
name: netsuite-tdd
type: workflow
trigger: When creating tests or doing test-driven development
template: rigid
cycle: Red-Green-Refactor
---

# NetSuite TDD — Test-Driven Development for SuiteScript

## PURPOSE
Apply Test-Driven Development to SuiteScript 2.1. Tests are written BEFORE the implementation. The cycle is Red → Green → Refactor, always.

**IRON LAW:** Write the test first. If the test is written after the code, you're doing it wrong.

---

## JEST CONFIGURATION

```javascript
// jest.config.js
module.exports = {
  testEnvironment: 'node',
  moduleNameMapper: {
    '^N/(.*)$': '<rootDir>/test/__mocks__/N/$1'
  },
  testMatch: ['**/test/**/*.test.js'],
  collectCoverageFrom: [
    'src/**/*.js',
    '!src/**/lib_*.js' // optionally exclude utility libs
  ],
  coverageThreshold: {
    global: {
      branches: 80,
      functions: 90,
      lines: 90,
      statements: 90
    }
  }
};
```

---

## N/* MODULE MOCKS

Create these in `test/__mocks__/N/`:

### `test/__mocks__/N/record.js`
```javascript
const record = {
  load: jest.fn(),
  create: jest.fn(),
  save: jest.fn(),
  submitFields: jest.fn(),
  Type: {
    SALES_ORDER: 'salesorder',
    PURCHASE_ORDER: 'purchaseorder',
    INVOICE: 'invoice',
    CUSTOMER: 'customer',
    VENDOR: 'vendor',
    ITEM: 'item',
    INVENTORY_ITEM: 'inventoryitem'
  }
};
module.exports = record;
```

### `test/__mocks__/N/search.js`
```javascript
const search = {
  create: jest.fn(),
  load: jest.fn(),
  lookupFields: jest.fn(),
  Type: {
    SALES_ORDER: 'SalesOrder',
    PURCHASE_ORDER: 'PurchaseOrder',
    TRANSACTION: 'Transaction'
  },
  Operator: {
    IS: 'IS',
    ISNOTEMPTY: 'ISNOTEMPTY',
    GREATERTHAN: 'GREATERTHAN',
    LESSTHAN: 'LESSTHAN',
    STARTSWITH: 'STARTSWITH'
  },
  Filter: jest.fn(),
  Column: jest.fn()
};
module.exports = search;
```

### `test/__mocks__/N/query.js`
```javascript
const query = {
  runSuiteQL: jest.fn(),
  create: jest.fn(),
  load: jest.fn()
};
module.exports = query;
```

### `test/__mocks__/N/runtime.js`
```javascript
const runtime = {
  getCurrentScript: jest.fn(() => ({
    getParameter: jest.fn(),
    getRemainingUsage: jest.fn(() => 900),
    id: 'customscript_test',
    deploymentId: 'customdeploy_test'
  })),
  getCurrentUser: jest.fn(() => ({
    id: 1,
    name: 'Test User',
    email: 'test@example.com',
    role: 3, // Administrator
    subsidiary: 1
  })),
  getCurrentSession: jest.fn(() => ({
    get: jest.fn(),
    set: jest.fn()
  })),
  ExecutionContext: {
    USER_INTERFACE: 'userinterface',
    SCHEDULED: 'scheduled',
    MAP_REDUCE: 'mapreduce'
  }
};
module.exports = runtime;
```

### `test/__mocks__/N/log.js`
```javascript
const log = {
  debug: jest.fn(),
  audit: jest.fn(),
  error: jest.fn(),
  emergency: jest.fn()
};
module.exports = log;
```

### `test/__mocks__/N/email.js`
```javascript
const email = {
  send: jest.fn(),
  sendBulk: jest.fn()
};
module.exports = email;
```

### `test/__mocks__/N/https.js`
```javascript
const https = {
  get: jest.fn(),
  post: jest.fn(),
  put: jest.fn(),
  delete: jest.fn(),
  requestRestlet: jest.fn(),
  Method: {
    GET: 'GET',
    POST: 'POST',
    PUT: 'PUT',
    DELETE: 'DELETE'
  }
};
module.exports = https;
```

### `test/__mocks__/N/error.js`
```javascript
const error = {
  create: jest.fn(({ name, message, notifyOff }) => {
    const err = new Error(message);
    err.name = name;
    return err;
  }),
  Type: {
    SSS_MISSING_REQD_ARGUMENT: 'SSS_MISSING_REQD_ARGUMENT',
    UNEXPECTED_ERROR: 'UNEXPECTED_ERROR'
  }
};
module.exports = error;
```

---

## TEST PATTERNS BY SCRIPT TYPE

### User Event Test Pattern
```javascript
// test/ue_example.test.js
const record = require('N/record');
const log = require('N/log');

// Import the module under test
const { beforeSubmit, afterSubmit } = require('../src/FileCabinet/SuiteScripts/ue_example');

describe('ue_example — beforeSubmit', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  test('should set approval flag when amount exceeds threshold', () => {
    // Arrange
    const mockRecord = {
      getValue: jest.fn((options) => {
        if (options.fieldId === 'amount') return 50001;
        return null;
      }),
      setValue: jest.fn()
    };
    const context = { newRecord: mockRecord, type: 'edit' };

    // Act
    beforeSubmit(context);

    // Assert
    expect(mockRecord.setValue).toHaveBeenCalledWith({
      fieldId: 'custbody_requires_approval',
      value: true
    });
  });

  test('should NOT set approval flag when amount is below threshold', () => {
    // Arrange
    const mockRecord = {
      getValue: jest.fn(() => 49999),
      setValue: jest.fn()
    };
    const context = { newRecord: mockRecord, type: 'edit' };

    // Act
    beforeSubmit(context);

    // Assert
    expect(mockRecord.setValue).toHaveBeenCalledWith({
      fieldId: 'custbody_requires_approval',
      value: false
    });
  });
});
```

### RESTlet Test Pattern
```javascript
// test/rl_example.test.js
const { get, post } = require('../src/FileCabinet/SuiteScripts/rl_example');

describe('rl_example — GET', () => {
  test('should return record data for valid ID', () => {
    const result = get({ id: '123' });
    expect(result).toHaveProperty('id');
    expect(result).toHaveProperty('status');
  });

  test('should throw error for missing ID', () => {
    expect(() => get({})).toThrow();
  });
});
```

---

## RED-GREEN-REFACTOR CYCLE

### RED Phase (write failing test first)
```
1. Write the test that describes desired behavior
2. Run test: it MUST fail (if it passes, test is wrong)
3. Confirm: "❌ RED: Test fails as expected"
```

### GREEN Phase (write minimum code to pass)
```
1. Write the MINIMUM code to make the test pass
2. Run test: it MUST pass
3. No over-engineering — just enough to pass
4. Confirm: "✅ GREEN: Test passes"
```

### REFACTOR Phase (clean up without breaking)
```
1. Improve code structure, naming, remove duplication
2. Run test after EVERY change
3. Test MUST continue to pass throughout refactor
4. Confirm: "✅ REFACTOR: Tests still passing, code improved"
```

---

## TDD COMPLETION REPORT

```
🧪 TDD SESSION COMPLETE: [Feature Name]

Cycles completed: [N]
Tests written: [N]
Coverage: [X]% lines | [X]% branches | [X]% functions

Test Results:
  ✅ [N] passing
  ❌ [N] failing (list them)

Files created:
  📁 test/__mocks__/N/[module].js (mocks)
  📁 test/[script_name].test.js
  📁 src/FileCabinet/SuiteScripts/[script_name].js

Run: npm test -- --coverage
```
