# FlashCredit Smart Contract

A Clarity smart contract for the Stacks blockchain that enables businesses to delegate credit lines to employees for business expenses with automated tracking and repayment.

## Overview

FlashCredit allows companies to manage employee spending through on-chain credit lines. Businesses can allocate credit limits to employees, track their spending in real-time, and manage repayments automatically.

## Features

- **Business Registration**: Companies can register on the platform
- **Credit Delegation**: Assign credit limits to individual employees
- **Real-time Tracking**: Monitor credit usage and available balance
- **Flexible Repayment**: Both businesses and employees can make repayments
- **Transaction History**: All spending is recorded on-chain
- **Access Control**: Activate/deactivate employee access as needed

## Contract Functions

### Business Management

#### `register-business`
Register your company on the FlashCredit platform.

```clarity
(contract-call? .flash-credit register-business "My Company Inc")
```

**Parameters:**
- `name` (string-ascii 50): Your business name

**Returns:** `(ok true)` on success

---

#### `delegate-credit`
Allocate a credit line to an employee.

```clarity
(contract-call? .flash-credit delegate-credit 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u5000000)
```

**Parameters:**
- `employee` (principal): Employee's wallet address
- `credit-limit` (uint): Maximum credit amount in micro-STX

**Returns:** `(ok true)` on success

---

#### `update-credit-limit`
Modify an employee's credit limit.

```clarity
(contract-call? .flash-credit update-credit-limit 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u10000000)
```

**Parameters:**
- `employee` (principal): Employee's wallet address
- `new-limit` (uint): New credit limit

**Returns:** `(ok true)` on success

---

#### `deactivate-employee`
Disable an employee's access to their credit line.

```clarity
(contract-call? .flash-credit deactivate-employee 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Parameters:**
- `employee` (principal): Employee's wallet address

**Returns:** `(ok true)` on success

---

### Employee Functions

#### `spend-credit`
Use allocated credit for business expenses.

```clarity
(contract-call? .flash-credit spend-credit 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG u1000000)
```

**Parameters:**
- `business` (principal): Business's wallet address
- `amount` (uint): Amount to spend in micro-STX

**Returns:** `(ok tx-id)` - Transaction ID on success

---

#### `repay-credit`
Repay used credit (can be called by employee or business).

```clarity
(contract-call? .flash-credit repay-credit 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  u500000)
```

**Parameters:**
- `business` (principal): Business's wallet address
- `employee` (principal): Employee's wallet address
- `amount` (uint): Amount to repay in micro-STX

**Returns:** `(ok new-balance)` - Remaining credit used after repayment

---

### Read-Only Functions

#### `get-business-info`
Retrieve business information.

```clarity
(contract-call? .flash-credit get-business-info 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

**Returns:** Business details or none

---

#### `get-employee-credit`
Get employee's credit information.

```clarity
(contract-call? .flash-credit get-employee-credit 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns:** Employee credit details including limit, used amount, and active status

---

#### `get-available-credit`
Check remaining available credit for an employee.

```clarity
(contract-call? .flash-credit get-available-credit 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns:** `(ok available-amount)` or error

---

#### `get-transaction`
Retrieve transaction details by ID.

```clarity
(contract-call? .flash-credit get-transaction u0)
```

**Returns:** Transaction details or none

---

#### `get-total-businesses`
Get total number of registered businesses.

```clarity
(contract-call? .flash-credit get-total-businesses)
```

**Returns:** `(ok count)`

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action requires contract owner |
| u101 | `err-not-found` | Resource not found |
| u102 | `err-unauthorized` | Unauthorized access |
| u103 | `err-insufficient-credit` | Credit limit exceeded |
| u104 | `err-already-exists` | Resource already exists |
| u105 | `err-invalid-amount` | Invalid amount provided |

## Usage Example

### Step 1: Business Registration
```clarity
;; Business registers
(contract-call? .flash-credit register-business "TechCorp Solutions")
```

### Step 2: Delegate Credit to Employee
```clarity
;; Allocate 5 STX credit line to employee
(contract-call? .flash-credit delegate-credit 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u5000000)
```

### Step 3: Employee Spends Credit
```clarity
;; Employee spends 1 STX
(contract-call? .flash-credit spend-credit 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG u1000000)
```

### Step 4: Check Available Credit
```clarity
;; Check remaining credit
(contract-call? .flash-credit get-available-credit 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (ok u4000000) - 4 STX remaining
```

### Step 5: Repay Credit
```clarity
;; Employee repays 0.5 STX
(contract-call? .flash-credit repay-credit 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  u500000)
```

## Deployment

### Using Clarinet

1. **Initialize Project**
```bash
clarinet new flash-credit
cd flash-credit
```

2. **Add Contract**
Copy the FlashCredit contract to `contracts/flash-credit.clar`

3. **Check Contract**
```bash
clarinet check
```

4. **Test Contract**
```bash
clarinet test
```

5. **Deploy to Testnet**
```bash
clarinet deploy --testnet
```

6. **Deploy to Mainnet**
```bash
clarinet deploy --mainnet
```

## Security Considerations

- Only registered businesses can delegate credit
- Employees can only spend up to their allocated limit
- Both business and employee can initiate repayments
- All transactions are permanently recorded on-chain
- Businesses can deactivate employee access at any time

## Use Cases

1. **Corporate Expense Management**: Companies allocate credit lines for employee business expenses
2. **Travel Allowances**: Set specific credit limits for business trips
3. **Department Budgets**: Manage team spending with individual credit lines
4. **Contractor Payments**: Provide credit lines to contractors for project expenses
5. **Petty Cash Management**: Digital alternative to traditional petty cash systems

## Amount Format

All amounts are in **micro-STX** (1 STX = 1,000,000 micro-STX):
- 1 STX = `u1000000`
- 0.5 STX = `u500000`
- 10 STX = `u10000000`

## Contributing

Contributions are welcome! Please ensure:
- All functions include proper error handling
- Code follows Clarity best practices
- Tests cover new functionality
- Documentation is updated

## Support

For issues or questions:
- Open an issue on GitHub
- Check the Stacks documentation: https://docs.stacks.co
- Join the Stacks Discord community

