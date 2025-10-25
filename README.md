# ExhibitionChain

A blockchain-based platform for managing temporary digital exhibition spaces for product launches and trade shows on the Stacks blockchain. ExhibitionChain enables organizers to create time-bound digital exhibitions, manage booth registrations, and track visitor engagement in a decentralized manner.

## Overview

ExhibitionChain provides a trustless, transparent infrastructure for virtual trade shows and product launch events. By leveraging smart contracts on the Stacks blockchain, the platform ensures immutable record-keeping of exhibitions, booth assignments, and visitor attendance without requiring intermediaries.

## Features

- **Time-Bound Exhibition Management**: Create exhibitions with specific start and end blocks, ensuring automatic time enforcement
- **Booth Registration System**: Exhibitors can register for available booths with company information and product categories
- **Visitor Tracking**: Record and track visitor attendance with automatic counting of unique visitors and total visits
- **Capacity Control**: Set maximum booth limits per exhibition to manage space allocation
- **Owner Controls**: Exhibition owners can manage and close their exhibitions
- **Real-Time Statistics**: Access live statistics on visitor counts and exhibition engagement
- **Immutable Records**: All exhibition data, booth registrations, and visitor records are permanently stored on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Contract Version**: 1.0.0
- **Network Compatibility**: Mainnet, Testnet, Devnet

### Contract Architecture

The ExhibitionChain smart contract utilizes the following data structures:

**Data Variables:**
- `exhibition-counter`: Tracks the total number of exhibitions created
- `booth-counter`: Tracks booth registrations across exhibitions

**Data Maps:**
- `exhibitions`: Stores exhibition details (owner, name, description, duration, capacity)
- `booths`: Maps exhibition and booth IDs to exhibitor information
- `exhibitor-booths`: Tracks booth assignments per exhibitor
- `exhibition-visitors`: Records visitor attendance and visit counts
- `exhibition-stats`: Maintains aggregate statistics per exhibition

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16.0.0 or higher
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/ExhibitionChain.git
cd ExhibitionChain
```

2. Navigate to the contract directory:
```bash
cd ExhibitionChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests with Clarinet:
```bash
clarinet test
```

5. Start a local development environment:
```bash
clarinet integrate
```

## Usage Examples

### Creating an Exhibition

Create a new exhibition with specified parameters:

```clarity
(contract-call? .ExhibitionChain create-exhibition
    "Tech Product Launch 2024"
    u"Showcasing the latest innovations in consumer technology"
    u1000  ;; start-block
    u2000  ;; end-block
    u50    ;; max-booths
)
;; Returns: (ok u1) - Exhibition ID
```

### Registering a Booth

Exhibitors can register for available booth spaces:

```clarity
(contract-call? .ExhibitionChain register-booth
    u1  ;; exhibition-id
    "TechCorp Industries"
    "Consumer Electronics"
)
;; Returns: (ok u1) - Booth ID
```

### Recording Visitor Attendance

Track visitor engagement at exhibitions:

```clarity
(contract-call? .ExhibitionChain visit-exhibition u1)
;; Returns: (ok true)
```

### Querying Exhibition Information

Retrieve exhibition details:

```clarity
(contract-call? .ExhibitionChain get-exhibition u1)
;; Returns exhibition details including owner, name, dates, and booth count
```

### Checking Exhibition Status

Verify if an exhibition is currently live:

```clarity
(contract-call? .ExhibitionChain is-exhibition-live u1)
;; Returns: (ok true) or (ok false)
```

### Getting Exhibition Statistics

Access visitor and engagement metrics:

```clarity
(contract-call? .ExhibitionChain get-exhibition-stats u1)
;; Returns: total-visitors and total-visits count
```

## Contract Functions Documentation

### Public Functions

#### `create-exhibition`
Creates a new exhibition space.

**Parameters:**
- `name` (string-ascii 100): Exhibition name
- `description` (string-utf8 500): Exhibition description
- `start-block` (uint): Block height when exhibition starts
- `end-block` (uint): Block height when exhibition ends
- `max-booths` (uint): Maximum number of booths available

**Returns:** `(ok uint)` - Exhibition ID

**Errors:**
- `ERR-INVALID-DATES` (u107): Invalid start/end blocks

#### `register-booth`
Registers an exhibitor for a booth at an exhibition.

**Parameters:**
- `exhibition-id` (uint): Target exhibition ID
- `company-name` (string-ascii 100): Exhibitor company name
- `product-category` (string-ascii 50): Product category being showcased

**Returns:** `(ok uint)` - Booth ID

**Errors:**
- `ERR-EXHIBITION-NOT-FOUND` (u101): Exhibition does not exist
- `ERR-EXHIBITION-ENDED` (u103): Exhibition has ended or is inactive
- `ERR-BOOTH-NOT-AVAILABLE` (u105): No booths available
- `ERR-BOOTH-ALREADY-REGISTERED` (u106): Exhibitor already registered

#### `visit-exhibition`
Records a visitor's attendance at an exhibition.

**Parameters:**
- `exhibition-id` (uint): Exhibition to visit

**Returns:** `(ok true)`

**Errors:**
- `ERR-EXHIBITION-NOT-FOUND` (u101): Exhibition does not exist
- `ERR-EXHIBITION-NOT-STARTED` (u104): Exhibition has not started yet
- `ERR-EXHIBITION-ENDED` (u103): Exhibition has ended

#### `close-exhibition`
Closes an exhibition early (owner only).

**Parameters:**
- `exhibition-id` (uint): Exhibition to close

**Returns:** `(ok true)`

**Errors:**
- `ERR-EXHIBITION-NOT-FOUND` (u101): Exhibition does not exist
- `ERR-NOT-AUTHORIZED` (u100): Caller is not the exhibition owner
- `ERR-EXHIBITION-ENDED` (u103): Exhibition already closed

### Read-Only Functions

#### `get-exhibition`
Retrieves exhibition details.

**Parameters:** `exhibition-id` (uint)

**Returns:** Exhibition data or none

#### `get-booth`
Retrieves booth information.

**Parameters:**
- `exhibition-id` (uint)
- `booth-id` (uint)

**Returns:** Booth data or none

#### `get-exhibitor-booth`
Gets an exhibitor's booth assignment.

**Parameters:**
- `exhibition-id` (uint)
- `exhibitor` (principal)

**Returns:** Booth assignment data or none

#### `get-visitor-info`
Retrieves visitor attendance information.

**Parameters:**
- `exhibition-id` (uint)
- `visitor` (principal)

**Returns:** Visitor data or none

#### `get-exhibition-stats`
Gets aggregate exhibition statistics.

**Parameters:** `exhibition-id` (uint)

**Returns:** Statistics including total-visitors and total-visits

#### `get-exhibition-counter`
Returns the total number of exhibitions created.

**Returns:** `(ok uint)` - Current exhibition count

#### `is-exhibition-live`
Checks if an exhibition is currently active and running.

**Parameters:** `exhibition-id` (uint)

**Returns:** `(ok bool)` - true if live, false otherwise

#### `get-contract-owner`
Returns the contract owner's principal.

**Returns:** `(ok principal)` - Contract owner

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet for testnet:
```bash
stx make_keychain -t > testnet-keychain.json
```

2. Update `settings/Testnet.toml` with your deployment address.

3. Deploy the contract:
```bash
clarinet deployments apply -p settings/Testnet.toml
```

### Mainnet Deployment

1. Configure your mainnet wallet credentials in `settings/Mainnet.toml`.

2. Review and test all contract functionality thoroughly on testnet first.

3. Deploy to mainnet:
```bash
clarinet deployments apply -p settings/Mainnet.toml
```

4. Verify the deployment:
```bash
stx balance <your-address>
clarinet deployments check -p settings/Mainnet.toml
```

### Post-Deployment Verification

After deployment, verify the contract is functioning correctly:

```bash
# Check contract deployment
clarinet contract-call <contract-name> get-contract-owner

# Verify exhibition counter starts at 0
clarinet contract-call <contract-name> get-exhibition-counter
```

## Security Notes

### Access Control
- Exhibition owners have exclusive rights to close their exhibitions
- Booth registration is limited to one booth per exhibitor per exhibition
- Only the contract owner (deployer) is recorded at deployment

### Validation Mechanisms
- **Time Validation**: Start blocks must be in the future; end blocks must be after start blocks
- **Capacity Enforcement**: Booth registrations are limited by the maximum booth capacity
- **State Checks**: Functions verify exhibition existence, active status, and timing constraints
- **Double Registration Prevention**: Exhibitors cannot register multiple booths in the same exhibition

### Best Practices
- Always verify exhibition timing before registering booths or visiting
- Monitor exhibition statistics to track engagement
- Test all interactions on testnet before mainnet deployment
- Use appropriate start/end blocks based on expected event duration
- Consider Stacks block time (approximately 10 minutes) when planning exhibition schedules

### Known Limitations
- Exhibition timing is based on block height, not wall-clock time
- Once an exhibition is created, its parameters (name, dates, capacity) cannot be modified
- Visitor records persist indefinitely on-chain
- No mechanism for booth cancellation or transfer

### Audit Recommendations
- Conduct thorough testing of all edge cases before mainnet deployment
- Verify time-based logic with various block height scenarios
- Test capacity limits and overflow conditions
- Validate access control mechanisms for all privileged functions

## License

This project is released under the MIT License. See LICENSE file for details.

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Support

For questions, issues, or feature requests, please open an issue on the GitHub repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
