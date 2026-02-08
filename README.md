# Plant Parent Survival Rate Dashboard

## Overview

A blockchain-based system for tracking and analyzing plant care patterns, specifically designed to measure the correlation between plant parent intentions and actual survival outcomes. This smart contract platform provides transparent, immutable records of watering schedules, memory patterns, and the inevitable transition to artificial alternatives.

## Description

Memorial service scheduler for succulents promised to be low-maintenance.

The Plant Parent Survival Rate Dashboard is a Clarity smart contract ecosystem that brings accountability and data-driven insights to the world of plant parenting. By leveraging blockchain technology, we create an honest record of care patterns, helping users understand their plant care behaviors and predict outcomes.

## System Architecture

### Core Contracts

#### 1. Watering Amnesia Coefficient Contract
Correlates plant deaths with 'I just watered it yesterday' false memories. This contract tracks:
- Actual watering timestamps vs. remembered watering events
- Memory accuracy scoring over time
- Correlation analysis between false memories and plant mortality
- Historical watering pattern analysis
- Amnesia coefficient calculation based on deviation from reality

#### 2. Fake Plant Capitulation Timeline Contract
Predicts when user upgrades to plastic alternatives. This contract includes:
- Plant survival duration tracking
- Failure pattern recognition across multiple plants
- Capitulation probability scoring
- Timeline prediction algorithms
- Transition recommendation engine

## Features

- **Immutable Care Records**: All watering events and plant status updates stored permanently on-chain
- **Memory Accuracy Tracking**: Compare actual watering timestamps with self-reported memory
- **Survival Analytics**: Track plant longevity and identify patterns leading to failure
- **Predictive Modeling**: Forecast when users will abandon live plants for artificial alternatives
- **Transparent History**: Full audit trail of plant care attempts and outcomes
- **Anonymous Data**: Privacy-preserving while still maintaining accountability

## Technical Stack

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet built-in testing

## Smart Contract Design Principles

1. **No Cross-Contract Calls**: Each contract operates independently for maximum reliability
2. **Simple Data Structures**: Uses maps and data variables for efficient storage
3. **Read-Only Functions**: Extensive getter functions for data analysis
4. **Access Control**: Proper authorization checks for state-modifying operations
5. **Error Handling**: Comprehensive error codes for debugging and user feedback

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm (for testing)
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Plant-Parent-Survival-Rate-Dashboard

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
# Run all tests
clarinet test

# Check specific contract
clarinet check
```

## Contract Interactions

### Watering Amnesia Coefficient

```clarity
;; Record actual watering event
(contract-call? .watering-amnesia-coefficient record-watering plant-id)

;; Record remembered watering
(contract-call? .watering-amnesia-coefficient record-memory plant-id remembered-timestamp)

;; Calculate amnesia coefficient
(contract-call? .watering-amnesia-coefficient calculate-coefficient plant-id)
```

### Fake Plant Capitulation Timeline

```clarity
;; Register new plant
(contract-call? .fake-plant-capitulation-timeline register-plant plant-type)

;; Record plant death
(contract-call? .fake-plant-capitulation-timeline record-death plant-id cause)

;; Get capitulation prediction
(contract-call? .fake-plant-capitulation-timeline predict-capitulation user-principal)
```

## Use Cases

1. **Self-Awareness Tool**: Help plant parents understand their actual vs. perceived care patterns
2. **Research Data**: Aggregate anonymous data for studying human-plant interaction behaviors
3. **Predictive Analytics**: Forecast plant survival likelihood based on historical patterns
4. **Gift Recommendations**: Suggest appropriate plant types based on historical success rates
5. **Humor & Education**: Lighthearted approach to encouraging better plant care habits

## Data Privacy

All data stored on-chain is associated with principals (wallet addresses), not personal identifiable information. Users maintain full control over their data and can choose what to share.

## Future Enhancements

- Integration with IoT soil moisture sensors
- Multi-plant household tracking and analytics
- Community leaderboards for successful plant parents
- Plant species-specific care recommendations
- Seasonal watering pattern adjustments
- Social features for plant parent communities

## Contributing

Contributions are welcome! Please ensure:
- All contracts pass `clarinet check`
- Tests are included for new features
- Code follows existing style patterns
- Documentation is updated accordingly

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarity on the Stacks blockchain, dedicated to all the plants that didn't make it and the optimistic plant parents who keep trying.

---

**Note**: This project is both a functional tracking system and a humorous take on the universal struggle of keeping plants alive. May your plants thrive and your memories be accurate! 🌱
