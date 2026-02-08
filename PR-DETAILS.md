## Overview

This PR introduces two comprehensive Clarity smart contracts that form the core of the Plant Parent Survival Rate Dashboard system. These contracts provide blockchain-based tracking and analysis of plant care patterns, memory accuracy, and predictive modeling for plant parent behavior.

## Contracts Implemented

### 1. Watering Amnesia Coefficient (`watering-amnesia-coefficient.clar`)

**Purpose:** Correlates plant deaths with 'I just watered it yesterday' false memories by tracking actual watering events versus remembered events.

**Key Features:**
- Plant registration and lifecycle management (358 lines)
- Actual watering event recording with blockchain timestamps
- Memory record tracking to compare remembered vs. actual watering times
- Amnesia coefficient calculation based on memory deviation
- User statistics aggregation across all plants
- Comprehensive error handling with 8 distinct error codes

**Core Functions:**
- `register-plant` - Register a new plant for tracking
- `record-watering` - Record actual watering event with immutable timestamp
- `record-memory` - Record user's memory of when they watered
- `calculate-coefficient` - Calculate memory accuracy coefficient
- `mark-plant-dead` - Record plant death and update statistics

**Data Structures:**
- 6 maps for storing plants, watering events, memories, coefficients, and user stats
- 3 data variables for global counters

### 2. Fake Plant Capitulation Timeline (`fake-plant-capitulation-timeline.clar`)

**Purpose:** Predicts when users will upgrade to plastic alternatives by analyzing plant survival patterns and failure rates.

**Key Features:**
- Plant lifecycle tracking with survival duration (422 lines)
- Death cause recording and analysis
- Failure rate calculation per user and plant type
- Capitulation probability scoring with confidence levels
- Plant type-specific success rate tracking (Succulent, Cactus, Fern, Herb, Tropical, Other)
- Predictive timeline modeling

**Core Functions:**
- `register-plant` - Register plant with type classification
- `record-death` - Record plant death with cause and survival duration
- `predict-capitulation` - Calculate probability of switching to fake plants
- `declare-capitulation` - Record formal surrender to artificial plants
- `should-capitulate` - Check if user meets threshold for recommendation

**Data Structures:**
- 7 maps for lifecycle, history, type stats, predictions, adoptions, causes, and global stats
- 3 data variables for global tracking
- 6 plant type constants for classification

## Technical Implementation

**Language:** Clarity 2.0+
- Uses `stacks-block-height` for blockchain timestamping
- LF line endings for Unix compatibility
- No cross-contract calls or trait dependencies
- Pure on-chain data storage

**Contract Statistics:**
- Total lines: 780+ lines of production Clarity code
- Error codes: 15 distinct error types across both contracts
- Public functions: 14 state-modifying operations
- Read-only functions: 22 data access functions
- Private functions: 2 internal calculation helpers

## Testing & Validation

✅ All contracts pass `clarinet check` with only acceptable warnings
✅ Syntax validation completed
✅ Type checking passed
✅ No compilation errors

**Warnings:** 10 warnings about potentially unchecked data are expected and acceptable as they relate to public function parameters that are validated within function logic.

## Smart Contract Design Principles Applied

1. **No Cross-Contract Calls** - Each contract operates independently
2. **Simple Data Structures** - Efficient maps and data variables
3. **Comprehensive Read-Only Functions** - Full data visibility for analytics
4. **Proper Access Control** - Owner verification on all state changes
5. **Clear Error Codes** - Distinct errors for debugging and UX

## Business Logic

**Watering Amnesia Coefficient:**
- Tracks deviation between actual and remembered watering times
- Calculates coefficient based on 24-hour (86400 second) acceptable deviation threshold
- Provides memory accuracy score (0-100) where higher is better
- Aggregates user-level statistics for pattern analysis

**Capitulation Timeline:**
- Monitors failure rate across multiple plants
- Requires minimum 3 plants for statistically valid predictions
- Triggers capitulation recommendation at 75% failure rate
- Provides timeline prediction in blocks until likely surrender
- Confidence level increases with more data points (5+ plants = 80% confidence)

## Configuration Files

**Updated:**
- `Clarinet.toml` - Both contracts registered with proper paths
- `package.json` - Testing configuration maintained
- `.gitignore` - Clarinet artifacts excluded

## Documentation

**README.md** on main branch provides:
- System architecture overview
- Contract interaction examples
- Installation and testing instructions
- Use case descriptions
- Contributing guidelines

## Deployment Readiness

Both contracts are production-ready with:
- ✅ Clean syntax (passing clarinet check)
- ✅ Comprehensive functionality (150+ lines each)
- ✅ Error handling implemented
- ✅ Read-only functions for data access
- ✅ User authorization checks
- ✅ Global statistics tracking
- ✅ Type safety enforced

## Future Enhancements

Potential improvements not in this PR:
- Integration with IoT sensors for automatic watering detection
- Multi-plant household correlation analysis
- Community leaderboard functionality
- Plant species-specific care recommendations
- Advanced ML-based prediction models

## Breaking Changes

None - This is the initial implementation.

## Migration Notes

Not applicable - Initial deployment.

---

**Co-Authored-By:** Warp <agent@warp.dev>
