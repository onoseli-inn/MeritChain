# MeritChain

A decentralized peer acknowledgment system built on the Stacks blockchain that enables transparent attribution and recognition of contributions within teams and communities.

## Overview

MeritChain is a smart contract platform that allows users to publicly acknowledge and recognize the contributions of their peers across multiple categories. All acknowledgments are permanently recorded on the blockchain, creating an immutable and transparent record of recognition that can be used to build reputation, track contributions, and foster a culture of appreciation.

## Features

- **Peer-to-Peer Acknowledgments**: Send recognition to any principal address on the Stacks blockchain
- **Categorized Recognition**: Organize acknowledgments across 8 predefined categories
- **Duplicate Prevention**: Built-in safeguards prevent duplicate acknowledgments for the same category
- **Transparent Attribution**: All acknowledgments are publicly viewable and permanently recorded
- **Self-Acknowledgment Protection**: Users cannot acknowledge themselves
- **Comprehensive Tracking**: Track both sent and received acknowledgments per user
- **Category Analytics**: View acknowledgment counts per category for reputation building
- **Emergency Controls**: Contract owner can pause operations if necessary
- **Message Validation**: Support for UTF-8 messages up to 500 characters
- **Blockchain Timestamping**: Each acknowledgment includes block height for historical reference

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Contract Name**: MeritChain
- **Version**: 1.0.0
- **Epoch**: Latest
- **Maximum Acknowledgments per User**: 200 (sent and received)
- **Maximum Message Length**: 500 UTF-8 characters
- **Supported Categories**: 8 predefined categories

### Acknowledgment Categories

1. `technical` - Technical contributions and expertise
2. `leadership` - Leadership and initiative
3. `collaboration` - Teamwork and collaborative efforts
4. `mentorship` - Mentoring and knowledge sharing
5. `innovation` - Creative and innovative solutions
6. `support` - Support and assistance provided
7. `communication` - Effective communication skills
8. `other` - Other valuable contributions

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (optional, for additional tooling)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MeritChain
```

2. Navigate to the contract directory:
```bash
cd MeritChain_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Test the contract:
```bash
clarinet test
```

5. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Giving an Acknowledgment

```clarity
(contract-call? .MeritChain give-acknowledgment
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient address
  "technical"                                      ;; category
  u"Thank you for the excellent code review and suggestions on the new feature implementation.")
```

### Querying Acknowledgments

#### Get a Specific Acknowledgment
```clarity
(contract-call? .MeritChain get-acknowledgment u0)
```

#### Get All Acknowledgments Received by a User
```clarity
(contract-call? .MeritChain get-received-acknowledgments 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get All Acknowledgments Sent by a User
```clarity
(contract-call? .MeritChain get-sent-acknowledgments 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Category Count for a User
```clarity
(contract-call? .MeritChain get-category-count
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "technical")
```

#### Get Total Acknowledgments Received
```clarity
(contract-call? .MeritChain get-total-received 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Total Acknowledgments Sent
```clarity
(contract-call? .MeritChain get-total-sent 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Check if Acknowledgment Exists
```clarity
(contract-call? .MeritChain acknowledgment-already-exists
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; from
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; to
  "technical")                                   ;; category
```

## Contract Functions Documentation

### Public Functions

#### `give-acknowledgment`
Sends an acknowledgment to another user.

**Parameters**:
- `to` (principal): Recipient's Stacks address
- `category` (string-ascii 50): One of the 8 valid categories
- `message` (string-utf8 500): Acknowledgment message (1-500 characters)

**Returns**: `(response uint uint)` - Acknowledgment ID on success

**Errors**:
- `u100`: Owner-only operation
- `u102`: Acknowledgment already exists
- `u103`: Invalid category
- `u104`: Self-acknowledgment not allowed
- `u105`: Invalid message (empty or too long)
- `u106`: Contract is paused

**Example**:
```clarity
(give-acknowledgment 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM "leadership" u"Great job leading the project!")
```

#### `set-paused`
Pauses or unpauses the contract (owner only).

**Parameters**:
- `paused` (bool): true to pause, false to unpause

**Returns**: `(response bool uint)`

**Errors**:
- `u100`: Not contract owner

### Read-Only Functions

#### `get-acknowledgment`
Retrieves acknowledgment details by ID.

**Parameters**:
- `ack-id` (uint): Acknowledgment identifier

**Returns**: `(response (optional {...}) uint)` - Acknowledgment data or none

#### `get-sent-acknowledgments`
Gets list of acknowledgment IDs sent by a user.

**Parameters**:
- `user` (principal): User's Stacks address

**Returns**: `(response (list 200 uint) uint)` - List of acknowledgment IDs

#### `get-received-acknowledgments`
Gets list of acknowledgment IDs received by a user.

**Parameters**:
- `user` (principal): User's Stacks address

**Returns**: `(response (list 200 uint) uint)` - List of acknowledgment IDs

#### `get-category-count`
Gets count of acknowledgments for a specific category.

**Parameters**:
- `user` (principal): User's Stacks address
- `category` (string-ascii 50): Category name

**Returns**: `(response uint uint)` - Count of acknowledgments

#### `get-total-received`
Gets total number of acknowledgments received by a user.

**Parameters**:
- `user` (principal): User's Stacks address

**Returns**: `(response uint uint)` - Total count

#### `get-total-sent`
Gets total number of acknowledgments sent by a user.

**Parameters**:
- `user` (principal): User's Stacks address

**Returns**: `(response uint uint)` - Total count

#### `acknowledgment-already-exists`
Checks if a specific acknowledgment already exists.

**Parameters**:
- `from` (principal): Sender's address
- `to` (principal): Recipient's address
- `category` (string-ascii 50): Category name

**Returns**: `(response bool uint)` - true if exists, false otherwise

#### `get-acknowledgment-nonce`
Gets the current acknowledgment counter.

**Returns**: `(response uint uint)` - Current nonce value

#### `is-paused`
Checks if the contract is currently paused.

**Returns**: `(response bool uint)` - true if paused, false otherwise

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
::deploy_contract contracts/MeritChain.clar
```

3. Interact with the contract:
```clarity
(contract-call? .MeritChain give-acknowledgment 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM "technical" u"Great work!")
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet first

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=mainnet)

## Data Structure

### Acknowledgment Object
```clarity
{
  from: principal,           ;; Sender's address
  to: principal,             ;; Recipient's address
  category: (string-ascii 50), ;; Acknowledgment category
  message: (string-utf8 500),  ;; Acknowledgment message
  timestamp: uint,           ;; Block height when created
  block-height: uint         ;; Block height when created
}
```

## Security Notes

### Access Control
- Contract owner is set at deployment (tx-sender)
- Only the owner can pause/unpause the contract
- All users can give acknowledgments when contract is not paused

### Validation Rules
- Self-acknowledgments are prevented
- Duplicate acknowledgments (same from/to/category) are blocked
- Empty messages are rejected
- Only predefined categories are accepted
- Maximum message length enforced (500 characters)

### Storage Limits
- Each user can have up to 200 sent acknowledgments tracked
- Each user can have up to 200 received acknowledgments tracked
- These limits prevent unbounded storage growth

### Best Practices

1. **Test Before Mainnet**: Always thoroughly test on devnet and testnet
2. **Verify Recipients**: Double-check recipient addresses before sending
3. **Choose Categories Carefully**: Categories cannot be changed after submission
4. **Meaningful Messages**: Provide specific, constructive acknowledgments
5. **Monitor Gas Costs**: Be aware of transaction costs on mainnet
6. **Emergency Pause**: Contract owner should monitor for issues and pause if needed

### Known Limitations

1. **Fixed Categories**: The 8 categories are hardcoded and cannot be modified without redeployment
2. **No Edit/Delete**: Acknowledgments are immutable once created
3. **Storage Cap**: Maximum 200 acknowledgments per user (sent/received)
4. **No Privacy**: All acknowledgments are public on the blockchain
5. **Single Category Limit**: Each from/to pair can only have one acknowledgment per category

## Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Acknowledgment not found
- `u102`: Acknowledgment already exists for this from/to/category combination
- `u103`: Invalid category provided
- `u104`: Self-acknowledgment attempted
- `u105`: Invalid message (empty or exceeds max length)
- `u106`: Contract is currently paused

## Use Cases

- **Team Recognition**: Acknowledge team members' contributions in projects
- **Open Source**: Recognize contributors in open source projects
- **Community Building**: Build reputation systems in DAOs and communities
- **Performance Reviews**: Create transparent performance records
- **Skill Validation**: Accumulate category-specific acknowledgments as proof of expertise
- **Networking**: Build professional relationships through mutual recognition

## Development

### Project Structure
```
MeritChain/
├── README.md
└── MeritChain_contract/
    ├── Clarinet.toml
    ├── package.json
    ├── contracts/
    │   └── MeritChain.clar
    └── settings/
        ├── Devnet.toml
        ├── Testnet.toml
        └── Mainnet.toml
```

### Testing

Create test files in the `tests/` directory:

```bash
clarinet test
```

### Code Analysis

Run static analysis:

```bash
clarinet check
```

## Contributing

Contributions are welcome! Please ensure all tests pass and follow Clarity best practices.

## License

Please refer to the license file in the repository.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for decentralized peer recognition.
