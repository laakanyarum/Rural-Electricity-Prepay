# ⚡ Rural Electricity Prepay Smart Contract

> 🏘️ A blockchain-based prepaid electricity system for rural communities using Stacks blockchain and Clarity smart contracts.

## 📋 Overview

The Rural Electricity Prepay smart contract enables rural communities to manage electricity distribution through a prepaid token system. Users can register, purchase electricity credits, install meters, and track their consumption history—all secured on the blockchain.

## ✨ Features

- 🔐 **User Registration & Management**: Secure user registration with account status tracking
- 💰 **Prepaid System**: Purchase electricity credits using STX tokens
- 📊 **Meter Management**: Install and manage electricity meters per location
- 📈 **Consumption Tracking**: Real-time electricity usage monitoring
- 💳 **Payment History**: Complete transaction and purchase history
- ⚙️ **Admin Controls**: Contract owner can set rates and manage users
- 🚨 **Emergency Features**: Emergency stop functionality for user accounts

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for interaction

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/Rural-Electricity-Prepay.git
   cd Rural-Electricity-Prepay
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Check contract compilation**
   ```bash
   clarinet check
   ```

4. **Run tests**
   ```bash
   npm test
   ```

## 📚 Contract Functions

### 👤 User Functions

#### `register-user`
Register a new user in the system.
```clarity
(contract-call? .Rural-Electricity-Prepay register-user)
```

#### `purchase-electricity (amount uint)`
Purchase electricity credits by transferring STX tokens.
```clarity
(contract-call? .Rural-Electricity-Prepay purchase-electricity u100)
```

#### `consume-electricity (amount uint) (meter-id uint)`
Consume electricity from your prepaid balance.
```clarity
(contract-call? .Rural-Electricity-Prepay consume-electricity u50 u1)
```

#### `install-meter (location string-ascii)`
Install a new electricity meter at a specified location.
```clarity
(contract-call? .Rural-Electricity-Prepay install-meter "Village House 123")
```

#### `deactivate-meter (meter-id uint)`
Deactivate an owned meter.
```clarity
(contract-call? .Rural-Electricity-Prepay deactivate-meter u1)
```

### 👁️ Read-Only Functions

#### `get-user-info (user principal)`
Retrieve user account information.
```clarity
(contract-call? .Rural-Electricity-Prepay get-user-info 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### `get-user-balance (user principal)`
Get user's current electricity balance.
```clarity
(contract-call? .Rural-Electricity-Prepay get-user-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### `get-electricity-rate`
Get current electricity rate per unit.
```clarity
(contract-call? .Rural-Electricity-Prepay get-electricity-rate)
```

#### `get-meter-info (meter-id uint)`
Retrieve meter information and status.
```clarity
(contract-call? .Rural-Electricity-Prepay get-meter-info u1)
```

#### `calculate-cost (units uint)`
Calculate the STX cost for a given number of electricity units.
```clarity
(contract-call? .Rural-Electricity-Prepay calculate-cost u100)
```

### 🔑 Admin Functions (Contract Owner Only)

#### `set-electricity-rate (new-rate uint)`
Update the electricity rate.
```clarity
(contract-call? .Rural-Electricity-Prepay set-electricity-rate u15)
```

#### `withdraw-revenue (amount uint)`
Withdraw collected revenue from the contract.
```clarity
(contract-call? .Rural-Electricity-Prepay withdraw-revenue u1000)
```

#### `emergency-stop-user (user principal)`
Emergency stop a user account.
```clarity
(contract-call? .Rural-Electricity-Prepay emergency-stop-user 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### `reactivate-user (user principal)`
Reactivate a stopped user account.
```clarity
(contract-call? .Rural-Electricity-Prepay reactivate-user 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## 🏗️ Contract Architecture

### Data Structures

**Users Map**
- `balance`: Current electricity units
- `total-purchased`: Total units purchased
- `total-consumed`: Total units consumed
- `is-active`: Account status
- `registration-block`: Block when registered

**Meters Map**
- `owner`: Principal who owns the meter
- `location`: Physical location description
- `is-active`: Meter status
- `last-reading`: Latest consumption reading
- `installation-block`: Block when installed

**History Maps**
- `consumption-history`: Track usage by user and block
- `purchase-history`: Track all purchases with costs

## 🧪 Testing

Run the test suite:
```bash
npm test
```

Run specific test file:
```bash
npm test -- --testNamePattern="user registration"
```

## 🔧 Development

### Local Development

1. **Start Clarinet console**
   ```bash
   clarinet console
   ```

2. **Deploy contract locally**
   ```clarity
   ::deploy_contract
   ```

3. **Interact with contract**
   ```clarity
   (contract-call? .Rural-Electricity-Prepay register-user)
   ```

### Code Style

- Uses LF (Unix) line endings only
- Clean, minimal code without unnecessary comments
- Follows Clarity best practices
- Comprehensive error handling

## 📊 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| `u401` | `ERR_NOT_AUTHORIZED` | Unauthorized action |
| `u402` | `ERR_INSUFFICIENT_BALANCE` | Insufficient electricity balance |
| `u403` | `ERR_USER_NOT_FOUND` | User not registered |
| `u404` | `ERR_INVALID_AMOUNT` | Invalid amount (zero or negative) |
| `u405` | `ERR_ALREADY_REGISTERED` | User already registered |
| `u406` | `ERR_METER_NOT_FOUND` | Meter doesn't exist |
| `u407` | `ERR_METER_INACTIVE` | Meter is deactivated |
| `u408` | `ERR_INVALID_RATE` | Invalid electricity rate |


## 📄 License

This project is licensed under the MIT License 


---

**⚡ Bringing electricity to rural communities, one block at a time! 🏘️**

