# OracleStrike Protocol

> **Next-Generation Prediction Market Protocol**  
> Revolutionary peer-to-peer forecasting platform powered by Bitcoin's security layer

[![License](https://img.shields.io/badge/license-ISC-blue.svg)](LICENSE)
[![Clarity Version](https://img.shields.io/badge/clarity-3.0-purple.svg)](https://docs.stacks.co/clarity)
[![Stacks](https://img.shields.io/badge/stacks-blockchain-orange.svg)](https://stacks.co)

## 🎯 Overview

OracleStrike transforms traditional betting into sophisticated financial instruments by leveraging Stacks' smart contract capabilities and Bitcoin's immutable settlement layer. This protocol creates liquid prediction markets where participants can monetize their insights on asset price movements through cryptographically secured wagering mechanisms.

### Key Features

- 🏗️ **Institutional-Grade Infrastructure**: Built with enterprise-level risk management and security
- 📊 **Dynamic Fee Optimization**: Adaptive fee structures for optimal market efficiency
- 🔗 **Decentralized Oracle Integration**: Trustless price data verification and settlement
- 💎 **Bitcoin Security**: Leverages Bitcoin's security through Stacks blockchain
- ⚡ **Capital Efficiency**: Optimized liquidity pools and reward distribution
- 🎪 **Transparent Markets**: Full on-chain visibility and verifiable outcomes

## 🏗️ System Architecture

### Core Components

```mermaid
graph TB
    A[User Interface] --> B[OracleStrike Contract]
    B --> C[Market Registry]
    B --> D[Position Ledger]
    B --> E[Oracle System]
    E --> F[Price Data]
    B --> G[Fee Management]
    B --> H[Treasury]
    
    C --> I[Market Creation]
    C --> J[Market Resolution]
    D --> K[Position Tracking]
    D --> L[Reward Distribution]
```

### Contract Architecture

The OracleStrike protocol consists of a single, comprehensive smart contract that manages:

#### 1. **Market Infrastructure**

- Market creation with customizable parameters
- Temporal controls (start/end blocks)
- Price reference points and settlement mechanisms

#### 2. **Position Management**

- User prediction tracking
- Stake validation and custody
- Proportional reward calculations

#### 3. **Oracle Integration**

- Decentralized price feed integration
- Settlement authority management
- Data integrity verification

#### 4. **Treasury Operations**

- Fee collection and distribution
- Protocol sustainability mechanisms
- Administrative fund management

## 📊 Data Flow

### Market Lifecycle

```mermaid
sequenceDiagram
    participant O as Owner
    participant U as User
    participant C as Contract
    participant Or as Oracle
    
    O->>C: create-market(start-price, blocks)
    Note over C: Market opens for predictions
    
    U->>C: make-prediction(direction, stake)
    C->>C: Transfer STX to contract
    C->>C: Update market liquidity pools
    
    Note over C: Market trading period
    
    Or->>C: resolve-market(end-price)
    C->>C: Determine winning predictions
    
    U->>C: claim-winnings()
    C->>U: Transfer proportional rewards
    C->>O: Transfer protocol fees
```

## 🔧 Core Functions

### Market Management

#### `create-market`

```clarity
(define-public (create-market
    (start-price uint)
    (start-block uint)
    (end-block uint)
))
```

Creates a new prediction market with specified parameters.

#### `make-prediction`

```clarity
(define-public (make-prediction
    (market-id uint)
    (prediction (string-ascii 4))
    (stake uint)
))
```

Allows users to place directional bets on price movements.

#### `resolve-market`

```clarity
(define-public (resolve-market
    (market-id uint)
    (end-price uint)
))
```

Oracle-triggered function to settle markets with verified price data.

#### `claim-winnings`

```clarity
(define-public (claim-winnings (market-id uint)))
```

Distributes proportional rewards to successful predictors.

### Data Structures

#### Market Registry

```clarity
{
  start-price: uint,        ;; Initial asset price
  end-price: uint,          ;; Settlement price
  total-up-stake: uint,     ;; Bullish position capital
  total-down-stake: uint,   ;; Bearish position capital
  start-block: uint,        ;; Market open block
  end-block: uint,          ;; Market close block
  resolved: bool            ;; Settlement status
}
```

#### Position Ledger

```clarity
{
  prediction: (string-ascii 4),  ;; "up" or "down"
  stake: uint,                   ;; Capital commitment
  claimed: bool                  ;; Reward claim status
}
```

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development tool
- [Node.js](https://nodejs.org/) (v18+)
- [Stacks CLI](https://docs.stacks.co/stacks-cli)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/vdirisu/oracle-strike.git
   cd oracle-strike
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Run tests**

   ```bash
   npm test
   ```

4. **Check contracts**

   ```bash
   clarinet check
   ```

### Development Workflow

#### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

#### Contract Validation

```bash
# Check contract syntax and types
clarinet check

# Interactive REPL for testing
clarinet console
```

## 📈 Economic Model

### Fee Structure

- **Protocol Fee**: 2% of winnings (configurable)
- **Minimum Stake**: 1 STX (adjustable)
- **Winner Takes All**: Proportional distribution based on stake

### Reward Calculation

```
Individual Payout = (User Stake / Winning Pool) × Total Pool - Protocol Fee
```

### Risk Management

- Temporal market controls prevent late entries
- Minimum stake requirements ensure serious participation
- Oracle-verified settlements eliminate manipulation

## 🔐 Security Features

### Access Control

- **Owner-only functions**: Market creation, parameter adjustment
- **Oracle authority**: Only designated oracle can resolve markets
- **User permissions**: Position management and reward claims

### Error Handling

```clarity
ERR_OWNER_ONLY (u100)         ;; Unauthorized access
ERR_NOT_FOUND (u101)          ;; Market/position not found
ERR_INVALID_PREDICTION (u102) ;; Invalid prediction parameters
ERR_MARKET_CLOSED (u103)      ;; Market outside trading window
ERR_ALREADY_CLAIMED (u104)    ;; Duplicate reward claim
ERR_INSUFFICIENT_BALANCE (u105) ;; Insufficient funds
ERR_INVALID_PARAMETER (u106)  ;; Invalid function parameters
```

## 🛠️ Configuration

### Protocol Parameters

- **Oracle Address**: Configurable price data provider
- **Minimum Stake**: Adjustable participation threshold
- **Fee Percentage**: Dynamic fee optimization
- **Market Duration**: Flexible trading windows

### Governance Functions

```clarity
set-oracle-address     ;; Update price data provider
set-minimum-stake      ;; Adjust participation threshold
set-fee-percentage     ;; Optimize protocol fees
withdraw-fees          ;; Treasury management
```

## 📚 API Reference

### Read-Only Functions

#### `get-market`

Returns market information for a given market ID.

#### `get-user-prediction`

Retrieves user position data for a specific market.

#### `get-contract-balance`

Returns the current protocol treasury balance.

### Public Functions

All public functions return `(response ok err)` types for proper error handling.

## 🧪 Testing

The protocol includes comprehensive test coverage:

- Market creation and validation
- Position entry and stake management
- Oracle settlement mechanisms
- Reward distribution accuracy
- Error condition handling
- Access control verification

## 🚢 Deployment

### Mainnet Deployment

1. Configure oracle address for production
2. Set appropriate minimum stakes
3. Deploy via Stacks CLI or web wallet
4. Verify contract deployment

### Network Configuration

- **Devnet**: Local development and testing
- **Testnet**: Pre-production validation
- **Mainnet**: Production deployment

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Submit a pull request with detailed description

### Development Guidelines

- Follow Clarity best practices
- Maintain comprehensive test coverage
- Document all public functions
- Use semantic versioning

## 📄 License

This project is licensed under the ISC License - see the [LICENSE](LICENSE) file for details.

## 🔗 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Clarinet Development Tool](https://github.com/hirosystems/clarinet)
- [Stacks Blockchain Explorer](https://explorer.stacks.co/)

---

**OracleStrike** - Democratizing Financial Forecasting Through Decentralized Prediction Markets
