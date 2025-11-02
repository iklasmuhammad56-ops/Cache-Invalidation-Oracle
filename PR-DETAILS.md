## Description

This pull request introduces two smart contracts that tackle cache invalidation challenges on the Stacks blockchain. The system provides a decentralized approach to managing cache keys and detecting stale data.

## What's New

### Key-Design-Cartographer Contract (286 lines)

A comprehensive cache key mapping system that creates relationship graphs between data entities and their cache representations.

**Key Features:**
- **Cache Key Registration**: Register and track cache key patterns with metadata
- **Change Vector Mapping**: Associate change vectors with cache keys for invalidation cascades
- **Dependency Tracking**: Build parent-child relationships between cache keys
- **Pattern Indexing**: Quick lookups using hash-based pattern matching
- **Metadata Management**: Store descriptions, tags, and analytics for each key

**Public Functions:**
- `register-cache-key` - Register a new cache key with pattern and type
- `register-change-vector` - Create a change vector for tracking invalidations
- `map-key-to-vector` - Associate cache keys with change vectors
- `add-key-dependency` - Define relationships between cache keys
- `update-key-metadata` - Update descriptive information and tags
- `deactivate-cache-key` - Safely deactivate cache keys

**Read-Only Functions:**
- `get-cache-key` - Retrieve cache key information
- `get-change-vector` - Get change vector details
- `is-key-mapped-to-vector` - Check mapping relationships
- `get-key-dependency` - Query dependency information
- `get-total-cache-keys` - Get system statistics

### Staleness-Detector Contract (369 lines)

A sophisticated monitoring system that tracks cache entry freshness and identifies ghost data haunting users.

**Key Features:**
- **Freshness Monitoring**: Track creation and last-access timestamps
- **Configurable Thresholds**: Set custom staleness rules per cache type or globally
- **Automatic Flagging**: Identify stale entries based on access patterns
- **Health Scoring**: Calculate freshness and usage scores for cache entries
- **Access Analytics**: Track lifetime access counts and patterns

**Public Functions:**
- `track-cache-entry` - Begin monitoring a cache entry
- `update-access-time` - Record cache access and reset staleness
- `set-type-threshold` - Configure staleness threshold for specific cache types
- `set-global-threshold` - Set system-wide staleness threshold (owner only)
- `flag-if-stale` - Automatically flag entries exceeding threshold
- `manual-flag-stale` - Manually flag with custom reason
- `calculate-health-score` - Compute freshness and usage metrics
- `deactivate-entry` - Deactivate monitoring for an entry

**Read-Only Functions:**
- `get-cache-entry` - Retrieve cache entry information
- `get-staleness-flag` - Get flagging details and reasons
- `get-access-metrics` - Query lifetime access statistics
- `get-health-score` - Retrieve calculated health metrics
- `is-entry-stale` - Check staleness status
- `get-total-stale-entries` - System-wide staleness statistics

## Technical Details

### Contract Architecture
- **No Cross-Contract Calls**: Both contracts are independent and don't interact with each other
- **Principal-Based Authorization**: Owner verification for sensitive operations
- **Data Integrity**: Comprehensive validation and error handling
- **Gas Optimization**: Efficient data structures and query patterns

### Data Structures
- **Maps for Storage**: Using Clarity maps for efficient key-value storage
- **Hash-Based Indexing**: SHA256 hashing for quick pattern lookups
- **Counter Variables**: Track system-wide statistics
- **Metadata Storage**: Flexible tagging and description system

### Error Handling
Both contracts implement consistent error codes:
- `err-owner-only`: Operation requires contract owner
- `err-not-found`: Requested entity doesn't exist
- `err-already-exists`: Duplicate registration attempt
- `err-invalid-input`: Invalid parameters provided
- `err-unauthorized`: Caller lacks required permissions

## Testing

Both contracts pass Clarity syntax validation:
```
✔ 2 contracts checked
```

The contracts are ready for comprehensive unit testing using the Clarinet test framework.

## Use Cases

1. **E-commerce**: Invalidate product caches when inventory changes
2. **Social Media**: Track and flag stale user timeline data
3. **API Gateways**: Coordinate cache invalidation across distributed systems
4. **Content Management**: Manage content version changes and related caches
5. **Microservices**: Coordinate cache strategies across service boundaries

## Benefits

- **Transparency**: All cache invalidation logic is on-chain and auditable
- **Decentralization**: No single point of failure for cache coordination
- **Predictability**: Deterministic cache invalidation rules
- **Analytics**: Historical tracking of cache patterns and staleness
- **Flexibility**: Configurable thresholds and custom metadata

## Files Changed

- `contracts/key-design-cartographer.clar` - Cache key mapping contract (286 lines)
- `contracts/staleness-detector.clar` - Staleness detection contract (369 lines)
- `tests/key-design-cartographer.test.ts` - Test file for cartographer
- `tests/staleness-detector.test.ts` - Test file for detector
- `Clarinet.toml` - Updated with contract configurations

## Checklist

- [x] Contracts implement required functionality (150+ lines each)
- [x] Clean Clarity syntax without cross-contract calls
- [x] Passed `clarinet check` validation
- [x] Error handling implemented throughout
- [x] Read-only functions for queries
- [x] Authorization checks in place
- [x] Documentation in README.md
- [x] Unique commit messages for each contract

## Future Enhancements

- Time-to-live (TTL) automation based on patterns
- Integration with external caching systems
- Machine learning-based staleness prediction
- GraphQL query interface
- Multi-chain cache coordination

## Notes

This implementation focuses on simplicity and correctness while providing robust cache invalidation primitives. The contracts are designed to be extended and integrated into larger caching systems while maintaining independence and security.
