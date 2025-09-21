# GovernanceParticipant

An advanced address reputation system smart contract for DAO governance participation scoring on the Stacks blockchain. This contract tracks and quantifies governance participation through proposal creation, voting activity, and delegation behaviors to create a comprehensive reputation scoring system.

## Overview

GovernanceParticipant provides a transparent and objective way to measure DAO member engagement and contribution levels. The contract maintains detailed records of governance activities and calculates dynamic reputation scores that reflect both historical participation and recent activity levels.

## Features

### Core Functionality
- **Participant Registration**: Register DAO members for governance tracking
- **Proposal Tracking**: Record and monitor proposal creation activities
- **Vote Recording**: Track voting participation with weighted scoring
- **Delegation Management**: Monitor delegation relationships and their impact
- **Reputation Scoring**: Dynamic reputation calculation based on multiple factors
- **Activity Levels**: Categorize participants by engagement (Beginner, Moderate, Active, Expert)
- **Recency Weighting**: Recent activities receive higher scoring multipliers

### Administrative Controls
- **Contract State Management**: Enable/disable contract functionality
- **Participant Management**: Deactivate participants when necessary
- **Owner-Only Operations**: Secure administrative functions

### Data Transparency
- **Historical Records**: Complete audit trail of all governance activities
- **Public Queries**: Read-only functions for transparency and integration
- **Participation Analytics**: Detailed metrics for individual and aggregate analysis

## Technical Specifications

### Blockchain
- **Network**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Scoring System
- **Maximum Reputation Score**: 10,000 points
- **Maximum Participation Score**: 1,000 points
- **Proposal Creation Weight**: 100 points per proposal
- **Vote Participation Weight**: 10 points per vote
- **Delegation Weight**: 50 points per delegation received

### Activity Multipliers
- **Recent Activity** (≤1,000 blocks): 110% multiplier
- **Moderate Activity** (1,001-10,000 blocks): 100% multiplier
- **Old Activity** (>10,000 blocks): 90% multiplier

## Installation

### Prerequisites
- Node.js (v18 or higher)
- Clarinet CLI
- Git

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd GovernanceParticipant
```

2. Navigate to the contract directory:
```bash
cd GovernanceParticipant_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Registering a Participant
```clarity
(contract-call? .GovernanceParticipant register-participant 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX975CN0QMH)
```

### Recording a Proposal Creation
```clarity
(contract-call? .GovernanceParticipant record-proposal-creation u1 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX975CN0QMH)
```

### Recording a Vote
```clarity
(contract-call? .GovernanceParticipant record-vote 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX975CN0QMH u1 true u100)
```

### Updating Reputation Score
```clarity
(contract-call? .GovernanceParticipant update-reputation-score 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX975CN0QMH)
```

### Querying Participant Information
```clarity
(contract-call? .GovernanceParticipant get-participant 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX975CN0QMH)
```

## Contract Functions

### Public Functions

#### Administrative Functions
- `register-participant(participant: principal)` - Register a new governance participant
- `deactivate-participant(participant: principal)` - Deactivate a participant (owner only)
- `toggle-contract-active()` - Enable/disable contract functionality (owner only)

#### Activity Recording Functions
- `record-proposal-creation(proposal-id: uint, creator: principal)` - Record proposal creation
- `record-vote(voter: principal, proposal-id: uint, vote: bool, weight: uint)` - Record a vote
- `record-delegation(delegator: principal, delegatee: principal)` - Record delegation relationship

#### Scoring Functions
- `update-reputation-score(participant: principal)` - Recalculate reputation score

### Read-Only Functions

#### Participant Queries
- `get-participant(address: principal)` - Get complete participant information
- `get-reputation-score(address: principal)` - Get current reputation score
- `is-participant-active(address: principal)` - Check if participant is active
- `get-participation-level(address: principal)` - Get participation level category

#### Contract State Queries
- `get-total-participants()` - Get total number of registered participants
- `is-contract-active()` - Check if contract is active

#### Historical Data Queries
- `get-proposal-info(proposal-id: uint)` - Get proposal details
- `get-vote-info(voter: principal, proposal-id: uint)` - Get vote details
- `get-delegation-info(delegator: principal, delegatee: principal)` - Get delegation details

### Error Codes
- `u100` - Owner only operation
- `u101` - Participant not found
- `u102` - Invalid score
- `u103` - Participant already exists
- `u104` - Contract not active/unauthorized

## Data Structures

### Participant Record
```clarity
{
  reputation-score: uint,        ; Current reputation score (0-10,000)
  proposals-created: uint,       ; Number of proposals created
  votes-cast: uint,             ; Number of votes cast
  delegations-received: uint,    ; Number of delegations received
  delegations-given: uint,      ; Number of delegations given
  last-activity-block: uint,    ; Block height of last activity
  is-active: bool,              ; Active status
  join-block: uint              ; Block height when joined
}
```

### Proposal History
```clarity
{
  creator: principal,           ; Proposal creator
  created-at-block: uint,       ; Creation block height
  status: string-ascii 20       ; Proposal status
}
```

### Vote History
```clarity
{
  vote: bool,                   ; Vote choice (true/false)
  voted-at-block: uint,         ; Voting block height
  weight: uint                  ; Vote weight
}
```

### Delegation Record
```clarity
{
  delegated-at-block: uint,     ; Delegation block height
  is-active: bool               ; Delegation status
}
```

## Deployment Guide

### Local Development (Devnet)
1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Test contract functions:
```clarity
(contract-call? .GovernanceParticipant get-total-participants)
```

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Thoroughly test on testnet first
3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Testing

### Running Tests
```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Coverage
The test suite covers:
- Participant registration and management
- Activity recording functions
- Reputation score calculations
- Error handling and edge cases
- Access control mechanisms

## Security Considerations

### Access Control
- Only contract owner can register participants and record activities
- Contract state can be toggled by owner for emergency stops
- Participant deactivation is restricted to contract owner

### Data Integrity
- Comprehensive input validation on all public functions
- Prevention of duplicate registrations
- Proper error handling for all operations

### Best Practices
- Use the contract in a read-only manner for reputation queries
- Implement proper access controls in calling contracts
- Regular monitoring of participant activities and scores
- Consider implementing time-locks for critical operations

### Recommendations
- Deploy to testnet first for thorough testing
- Implement gradual rollout for mainnet deployment
- Monitor gas costs and optimize for large-scale usage
- Consider implementing governance mechanisms for contract upgrades

## Integration Examples

### DAO Voting Weight
```clarity
;; Use reputation score to determine voting weight
(define-read-only (get-voting-weight (voter principal))
  (match (contract-call? .GovernanceParticipant get-reputation-score voter)
    score-result (ok (/ score-result u100))
    error-result (ok u1)
  )
)
```

### Participation Requirements
```clarity
;; Require minimum participation level for proposal creation
(define-public (create-proposal (creator principal) (proposal-data {...}))
  (let ((participation-level (contract-call? .GovernanceParticipant get-participation-level creator)))
    (asserts! (or (is-eq participation-level "Active")
                  (is-eq participation-level "Expert"))
              err-insufficient-participation)
    ;; Continue with proposal creation
    (ok true)
  )
)
```

## License

This project is licensed under the ISC License.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add comprehensive tests
5. Submit a pull request

## Support

For questions, issues, or contributions, please open an issue on the project repository.