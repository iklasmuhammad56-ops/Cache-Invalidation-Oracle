# Cache-Invalidation-Oracle

**Predicts the two hard things before they happen.**

## Overview

The Cache-Invalidation-Oracle is a smart contract system built on the Stacks blockchain using Clarity. This project tackles one of computer science's notorious challenges: cache invalidation. By leveraging blockchain technology, it provides a decentralized, transparent, and predictive approach to managing cache keys and detecting stale data.

## Problem Statement

Cache invalidation is famously cited as one of the "two hard things in computer science" alongside naming things. Traditional caching systems struggle with:

- **Unpredictable data changes**: Knowing when cached data becomes stale
- **Complex dependency chains**: Understanding which cache keys are affected by specific changes
- **Ghost data**: Stale cache entries that continue serving outdated information to users
- **Coordination**: Multiple services need to coordinate cache invalidation

## Solution

The Cache-Invalidation-Oracle provides two specialized smart contracts that work together to solve cache invalidation challenges:

### 1. Key-Design-Cartographer

Maps cache keys to change vectors, creating a comprehensive relationship graph between data entities and their cache representations. This contract:

- Tracks cache key patterns and their data dependencies
- Records change vectors that indicate which cache keys must be invalidated
- Provides a query interface for determining invalidation cascades
- Maintains a historical record of key design patterns

### 2. Staleness-Detector

Monitors and flags ghost data that haunts users by continuing to serve outdated information. This contract:

- Tracks freshness timestamps for cache entries
- Implements configurable staleness thresholds
- Flags potentially stale data for review or automatic invalidation
- Provides analytics on cache hit/miss patterns related to staleness

## Architecture

```
┌─────────────────────────────────────┐
│  Cache-Invalidation-Oracle System   │
├─────────────────────────────────────┤
│                                     │
│  ┌────────────────────────────┐    │
│  │ Key-Design-Cartographer    │    │
│  │                            │    │
│  │ - Cache Key Mapping        │    │
│  │ - Change Vector Tracking   │    │
│  │ - Dependency Graphs        │    │
│  └────────────────────────────┘    │
│              │                      │
│              │                      │
│  ┌────────────────────────────┐    │
│  │  Staleness-Detector        │    │
│  │                            │    │
│  │ - Freshness Monitoring     │    │
│  │ - Ghost Data Detection     │    │
│  │ - Threshold Management     │    │
│  └────────────────────────────┘    │
│                                     │
└─────────────────────────────────────┘
```

## Features

### Key-Design-Cartographer Features

- **Cache Key Registration**: Register and categorize cache keys with metadata
- **Vector Mapping**: Associate change vectors with cache key patterns
- **Dependency Tracking**: Build relationships between cache keys
- **Query Interface**: Retrieve all affected keys for a given change
- **Pattern Analysis**: Analyze common key design patterns

### Staleness-Detector Features

- **Timestamp Management**: Track creation and last-access times
- **Configurable Thresholds**: Set custom staleness rules per key type
- **Automatic Flagging**: Identify stale entries based on age and access patterns
- **Health Reporting**: Generate reports on cache health metrics
- **Historical Analytics**: Track staleness trends over time

## Use Cases

1. **E-commerce Product Catalogs**: Invalidate product cache when inventory or pricing changes
2. **Social Media Feeds**: Detect and flag stale user timeline caches
3. **API Response Caching**: Coordinate cache invalidation across distributed API gateways
4. **Content Management Systems**: Track content version changes and invalidate related caches
5. **Microservices Architecture**: Coordinate cache strategies across service boundaries

## Technical Specifications

- **Language**: Clarity (Stacks blockchain)
- **Blockchain**: Stacks
- **Contract Architecture**: Two independent contracts with no cross-contract calls
- **Data Storage**: On-chain maps and variables
- **Access Control**: Principal-based authorization

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Cache-Invalidation-Oracle

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Basic Usage

Deploy the contracts to your preferred Stacks network (testnet/mainnet) and interact with them using:

- Stacks CLI
- Stacks.js library
- Hiro Wallet
- Custom frontend application

## Contract Functions

### Key-Design-Cartographer

- `register-cache-key`: Register a new cache key with metadata
- `map-change-vector`: Associate a change vector with cache keys
- `get-affected-keys`: Query all keys affected by a change
- `update-key-metadata`: Update cache key information

### Staleness-Detector

- `track-cache-entry`: Begin monitoring a cache entry
- `update-access-time`: Record cache access
- `set-staleness-threshold`: Configure staleness rules
- `get-stale-entries`: Retrieve list of stale cache keys
- `flag-as-stale`: Manually flag an entry

## Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Check contracts
clarinet check

# Run tests
clarinet test

# Console (REPL)
clarinet console
```

## Testing

The project includes comprehensive test suites for both contracts:

```bash
npm test
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet check`
5. Submit a pull request

## Security Considerations

- All contract functions include proper authorization checks
- Data validation is performed on all inputs
- No cross-contract calls minimize attack surface
- Immutable data structures ensure consistency

## Future Enhancements

- Time-to-live (TTL) automation
- Integration with popular caching systems (Redis, Memcached)
- Machine learning-based staleness prediction
- Multi-chain cache coordination
- GraphQL API for complex queries

## License

MIT License - see LICENSE file for details

## Acknowledgments

Special thanks to the Stacks and Clarity communities for their excellent tooling and documentation.

## Contact

For questions, issues, or contributions, please open an issue on GitHub or reach out to the maintainers.

---

**Remember**: "There are only two hard things in Computer Science: cache invalidation and naming things." - Phil Karlton

This project tackles the first one. You're on your own for the second.
