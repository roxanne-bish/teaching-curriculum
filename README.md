# Teaching Curriculum

A decentralized smart contract for managing intellectual property rights of educational curriculum and course content on the Stacks blockchain. This contract enables educators to register, manage, transfer, and license their educational materials with verifiable on-chain ownership.

## Overview

Teaching Curriculum is an IP registry smart contract that provides educators with a secure, transparent, and immutable system for protecting their intellectual property rights. The contract allows curriculum creators to establish provable ownership, control distribution through licensing, and transfer rights when needed.

## Features

- **Curriculum Registration**: Register educational curriculum with metadata including title, description, content hash, subject area, and grade level
- **Ownership Management**: Transfer ownership of registered curriculum to other principals
- **Licensing System**: Grant time-based licenses to other users for curriculum usage
- **License Management**: Revoke licenses and validate license status
- **Content Verification**: Store content hashes for integrity verification
- **Curriculum Lifecycle**: Activate and deactivate curriculum items
- **Ownership Tracking**: Query ownership status and curriculum details
- **Timestamping**: Automatic creation and update timestamps using block height

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Type**: IP Registry

### Data Structures

#### Curriculum Record
- `owner`: principal - The owner of the curriculum
- `title`: string-ascii (max 256 chars) - Curriculum title
- `description`: string-utf8 (max 1024 chars) - Detailed description
- `content-hash`: string-ascii (64 chars) - Hash of the content for verification
- `subject-area`: string-ascii (64 chars) - Academic subject area
- `grade-level`: string-ascii (32 chars) - Target grade level
- `created-at`: uint - Block height when created
- `updated-at`: uint - Block height of last update
- `is-active`: bool - Active status flag

#### License Record
- `curriculum-id`: uint - Reference to the curriculum
- `licensee`: principal - The license recipient
- `licensor`: principal - The license grantor
- `license-type`: string-ascii (32 chars) - Type of license granted
- `granted-at`: uint - Block height when granted
- `expires-at`: uint - Block height when license expires
- `is-active`: bool - Active status flag

### Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: Caller is not authorized for this operation
- `ERR-CURRICULUM-NOT-FOUND (u101)`: Curriculum ID does not exist
- `ERR-CURRICULUM-ALREADY-EXISTS (u102)`: Curriculum already registered
- `ERR-INVALID-PARAMETERS (u103)`: Invalid input parameters provided
- `ERR-TRANSFER-FAILED (u104)`: Ownership transfer failed
- `ERR-LICENSE-NOT-FOUND (u105)`: License ID does not exist

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd teaching-curriculum
```

2. Navigate to the contract directory:
```bash
cd teaching-curriculum_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests (if available):
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Register a New Curriculum

```clarity
(contract-call? .teaching-curriculum register-curriculum
  "Introduction to Blockchain"
  u"A comprehensive course covering blockchain fundamentals, smart contracts, and decentralized applications"
  "a3f5e8d9c2b1a4f6e7d8c9b0a1f2e3d4c5b6a7f8e9d0c1b2a3f4e5d6c7b8a9f0"
  "Computer Science"
  "Undergraduate")
```

Returns: `(ok u1)` - The curriculum ID

### Update Curriculum Metadata

```clarity
(contract-call? .teaching-curriculum update-curriculum
  u1
  "Introduction to Blockchain Technology"
  u"An updated comprehensive course covering blockchain fundamentals, smart contracts, DeFi, and dApps"
  "Computer Science"
  "Undergraduate")
```

Returns: `(ok true)` on success

### Transfer Curriculum Ownership

```clarity
(contract-call? .teaching-curriculum transfer-ownership
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Returns: `(ok true)` on success

### Grant a License

```clarity
(contract-call? .teaching-curriculum grant-license
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "commercial"
  u52560) ;; Duration in blocks (approximately 1 year)
```

Returns: `(ok u1)` - The license ID

### Revoke a License

```clarity
(contract-call? .teaching-curriculum revoke-license u1)
```

Returns: `(ok true)` on success

### Query Curriculum Details

```clarity
(contract-call? .teaching-curriculum get-curriculum u1)
```

Returns: Curriculum data or none

### Check License Validity

```clarity
(contract-call? .teaching-curriculum is-license-valid u1)
```

Returns: `true` if license exists, is active, and not expired

### Verify Ownership

```clarity
(contract-call? .teaching-curriculum is-curriculum-owner
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1)
```

Returns: `true` if the principal owns the curriculum

## Contract Functions

### Public Functions

#### register-curriculum
Registers a new curriculum in the registry.

**Parameters:**
- `title` (string-ascii 256): Curriculum title
- `description` (string-utf8 1024): Detailed description
- `content-hash` (string-ascii 64): Content verification hash
- `subject-area` (string-ascii 64): Academic subject area
- `grade-level` (string-ascii 32): Target grade level

**Returns:** `(response uint uint)` - New curriculum ID on success

**Authorization:** Any principal can register curriculum

#### update-curriculum
Updates metadata for an existing curriculum.

**Parameters:**
- `curriculum-id` (uint): ID of curriculum to update
- `title` (string-ascii 256): New title
- `description` (string-utf8 1024): New description
- `subject-area` (string-ascii 64): New subject area
- `grade-level` (string-ascii 32): New grade level

**Returns:** `(response bool uint)` - true on success

**Authorization:** Only the curriculum owner

#### transfer-ownership
Transfers curriculum ownership to a new principal.

**Parameters:**
- `curriculum-id` (uint): ID of curriculum to transfer
- `new-owner` (principal): Address of new owner

**Returns:** `(response bool uint)` - true on success

**Authorization:** Only the current owner

#### grant-license
Grants a time-limited license for curriculum usage.

**Parameters:**
- `curriculum-id` (uint): ID of curriculum to license
- `licensee` (principal): Address receiving the license
- `license-type` (string-ascii 32): Type of license (e.g., "commercial", "educational")
- `duration` (uint): License duration in blocks

**Returns:** `(response uint uint)` - New license ID on success

**Authorization:** Only the curriculum owner

#### revoke-license
Revokes an active license.

**Parameters:**
- `license-id` (uint): ID of license to revoke

**Returns:** `(response bool uint)` - true on success

**Authorization:** Only the license grantor

#### deactivate-curriculum
Deactivates a curriculum (soft delete).

**Parameters:**
- `curriculum-id` (uint): ID of curriculum to deactivate

**Returns:** `(response bool uint)` - true on success

**Authorization:** Only the curriculum owner

#### reactivate-curriculum
Reactivates a previously deactivated curriculum.

**Parameters:**
- `curriculum-id` (uint): ID of curriculum to reactivate

**Returns:** `(response bool uint)` - true on success

**Authorization:** Only the curriculum owner

### Read-Only Functions

#### get-curriculum
Retrieves full curriculum details.

**Parameters:**
- `curriculum-id` (uint): ID of curriculum to query

**Returns:** `(response (optional curriculum-data) uint)`

#### get-license
Retrieves full license details.

**Parameters:**
- `license-id` (uint): ID of license to query

**Returns:** `(response (optional license-data) uint)`

#### is-curriculum-owner
Checks if a principal owns a specific curriculum.

**Parameters:**
- `owner` (principal): Address to check
- `curriculum-id` (uint): Curriculum ID to verify

**Returns:** `bool` - true if owner matches

#### is-license-valid
Validates if a license is active and not expired.

**Parameters:**
- `license-id` (uint): License ID to validate

**Returns:** `bool` - true if valid

#### is-curriculum-active
Checks if a curriculum is currently active.

**Parameters:**
- `curriculum-id` (uint): Curriculum ID to check

**Returns:** `bool` - true if active

#### get-curriculum-nonce
Returns the current curriculum ID counter.

**Returns:** `(response uint uint)` - Current nonce value

#### get-license-nonce
Returns the current license ID counter.

**Returns:** `(response uint uint)` - Current nonce value

## Deployment Guide

### Local Deployment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .teaching-curriculum register-curriculum ...)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Best Practices

1. **Content Hash Verification**: Always store and verify content hashes off-chain to ensure curriculum integrity
2. **License Duration**: Choose appropriate license durations based on your use case (1 block ≈ 10 minutes on Stacks)
3. **Ownership Transfers**: Verify recipient addresses carefully before transferring ownership
4. **License Types**: Use clear, standardized license type identifiers for consistency

### Security Considerations

- **Immutable Records**: Once registered, curriculum content hashes cannot be modified. Use the update function for metadata changes only.
- **Authorization Checks**: All sensitive operations include authorization checks to prevent unauthorized access
- **No Admin Override**: The contract owner cannot modify or transfer curriculum owned by others
- **License Expiration**: Licenses are time-based using block heights. Ensure proper duration calculations.
- **No Deletion**: Curriculum records are never deleted, only deactivated, maintaining historical records

### Limitations

- Content hash format is not validated - ensure you use consistent hashing algorithms
- No built-in royalty or payment mechanisms - implement separately if needed
- License transfers between licensees are not supported
- No bulk operations - each curriculum/license requires individual transactions
- String fields have fixed maximum lengths - plan content accordingly

## Project Structure

```
teaching-curriculum/
├── README.md
└── teaching-curriculum_contract/
    ├── contracts/
    │   └── teaching-curriculum.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── Clarinet.toml
    ├── package.json
    └── tsconfig.json
```

## Contributing

Contributions are welcome. Please ensure all changes include appropriate tests and documentation updates.

## License

Refer to the project license file for licensing information.

## Support

For issues, questions, or contributions, please open an issue in the project repository.
