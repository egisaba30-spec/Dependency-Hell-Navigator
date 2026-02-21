# Dependency Hell Navigator

A comprehensive Clarity smart contract system that tracks and analyzes the chaos of modern dependency management. This project documents the journey from 'npm install' to 47 security vulnerabilities and 200MB node_modules directories through blockchain-based metrics and analytics.

## Overview

Dependency Hell Navigator is a dual-contract system built on Stacks blockchain using Clarity smart contracts. It provides immutable tracking and analysis of two critical dependency management phenomena that plague modern software development:

1. **Package JSON Bloat Coefficient**: Tracks dependencies added for single functions you could've written in 10 lines
2. **Breaking Change Cascade Analyzer**: Predicts how many hours you'll lose when one package updates

## Project Structure

```
Dependency-Hell-Navigator/
├── contracts/
│   ├── package-json-bloat-coefficient.clar
│   └── breaking-change-cascade-analyzer.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contracts

### 1. Package JSON Bloat Coefficient

This contract tracks and analyzes the bloat introduced by unnecessary dependencies in modern JavaScript projects.

**Features:**
- Records dependency additions with metadata (package name, lines of code it replaces, actual dependency size)
- Calculates bloat coefficient (dependency size / lines of code you could have written)
- Tracks total project bloat over time
- Provides analytics on worst offenders
- Historical tracking of bloat introduction dates

**Use Cases:**
- Auditing package.json for unnecessary dependencies
- Calculating technical debt from over-reliance on external packages
- Educational tool for understanding dependency costs
- Code review metrics for dependency additions

### 2. Breaking Change Cascade Analyzer

This contract predicts and tracks the cascading effects of breaking changes in dependency chains.

**Features:**
- Records breaking changes with impact metrics
- Calculates cascade depth (how many levels deep the breaking change propagates)
- Predicts time loss based on historical data
- Tracks dependency chains and their interconnections
- Maintains breaking change history for pattern analysis

**Use Cases:**
- Risk assessment before updating dependencies
- Project planning and sprint estimation
- Post-mortem analysis of dependency-related incidents
- Dependency update strategy optimization

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Node.js](https://nodejs.org/) - For package.json management
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/egisaba30-spec/Dependency-Hell-Navigator.git
cd Dependency-Hell-Navigator
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Development

### Creating New Contracts

```bash
clarinet contract new <contract-name>
```

### Testing Contracts

```bash
clarinet test
```

### Console Testing

```bash
clarinet console
```

## Deployment

### Devnet (Local)

```bash
clarinet integrate
```

### Testnet

Update `settings/Testnet.toml` with your configuration and deploy:

```bash
clarinet deploy --testnet
```

### Mainnet

Update `settings/Mainnet.toml` with your configuration and deploy:

```bash
clarinet deploy --mainnet
```

## Contract Interactions

### Package JSON Bloat Coefficient

```clarity
;; Add a dependency record
(contract-call? .package-json-bloat-coefficient add-dependency 
  "left-pad" 
  u5 
  u2000)

;; Get bloat coefficient
(contract-call? .package-json-bloat-coefficient get-bloat-coefficient 
  "left-pad")

;; Get total project bloat
(contract-call? .package-json-bloat-coefficient get-total-bloat)
```

### Breaking Change Cascade Analyzer

```clarity
;; Record a breaking change
(contract-call? .breaking-change-cascade-analyzer record-breaking-change 
  "react" 
  "17.0.0" 
  "18.0.0" 
  u3 
  u16)

;; Predict impact
(contract-call? .breaking-change-cascade-analyzer predict-impact 
  "react" 
  u3)

;; Get cascade depth
(contract-call? .breaking-change-cascade-analyzer get-cascade-depth 
  "react")
```

## Technical Details

### Blockchain: Stacks
- **Language**: Clarity
- **Network**: Stacks Mainnet / Testnet
- **Consensus**: Proof of Transfer (PoX)

### Smart Contract Features
- Immutable audit trails
- Transparent calculations
- Community-driven metrics
- Historical data preservation

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Use Cases & Benefits

### For Development Teams
- Quantify dependency management overhead
- Make data-driven decisions about package additions
- Estimate risks before major updates
- Track technical debt accumulation

### For Project Managers
- Better sprint planning with historical impact data
- Risk assessment for dependency updates
- Resource allocation based on predicted time loss

### For Educators
- Demonstrate real costs of dependency overuse
- Teaching tool for software engineering best practices
- Case studies in technical debt

### For Auditors
- Immutable records of dependency decisions
- Historical analysis of project evolution
- Compliance and security tracking

## Roadmap

- [ ] Integration with npm registry API
- [ ] Automated bloat detection CI/CD plugin
- [ ] Visual dependency graph generator
- [ ] Machine learning-based impact predictions
- [ ] Cross-chain oracle integration for real-time package data
- [ ] Community-driven bloat coefficient standards

## License

This project is licensed under the MIT License.

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet)
- Powered by [Stacks Blockchain](https://www.stacks.co/)
- Inspired by every developer who has cursed at `npm install`

## Contact

- GitHub: [@egisaba30-spec](https://github.com/egisaba30-spec)
- Project Link: [https://github.com/egisaba30-spec/Dependency-Hell-Navigator](https://github.com/egisaba30-spec/Dependency-Hell-Navigator)

---

*"Because tracking your dependency hell on the blockchain is somehow less painful than npm install."*
