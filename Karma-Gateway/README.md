# Soul Evolution Protocol Contract

A comprehensive blockchain-based smart contract system for managing digital consciousness entities through evolutionary cycles, karma-based progression, dimensional travel, and lifetime tracking.

## Overview

The Soul Evolution Protocol enables the creation and management of "soul" entities on the blockchain. Each soul can evolve through different forms, accumulate karma, travel between dimensional realms, and maintain a complete historical record of all incarnations and transformations.

## Core Features

### Soul Management
- Create unique soul entities with custom descriptions
- Transfer soul ownership between addresses
- Bind souls to external smart contracts
- Track complete lifecycle and historical records

### Evolution System
- Evolve souls into different form types
- Karma-based evolution requirements
- Cooldown period between evolutions
- Automatic power level progression

### Karma System
- Award and track karma points
- Comprehensive transaction ledger
- Karma requirements for evolution
- Administrative karma adjustments

### Relationship Mapping
- Create bonds between souls
- Track relationship types and strength
- Record establishment timestamps

### Dimensional Travel
- Multiple realm support (Physical, Digital, Astral, Void)
- Realm transitions during evolution
- Location tracking per incarnation

## Contract Constants

### Soul States
- **Active** (u1): Normal operational state
- **Dormant** (u2): Inactive state
- **Evolving** (u3): Mid-transformation state
- **Bound** (u4): Bound to external contract

### Form Types
- **Human** (u1): Basic human form
- **Beast** (u2): Animal or creature form
- **Plant** (u3): Botanical form
- **Spirit** (u4): Ethereal form (highest karma cost)
- **Machine** (u5): Mechanical or digital form

### Realms
- **Physical** (u1): Material world
- **Digital** (u2): Virtual realm
- **Astral** (u3): Spiritual plane
- **Void** (u4): Empty dimension

### Configuration
- Base evolution karma cost: 100
- Evolution cooldown: 144 blocks
- Default evolution fee: 1,000,000 micro-units

## Public Functions

### create-soul
Creates a new soul entity.

**Parameters:**
- `soul-description` (string-ascii 256): Custom description for the soul

**Returns:** Soul ID (uint)

**Initial State:**
- Form: Human
- Realm: Physical
- Karma: 0
- Power Level: 100
- Lifetime Count: 1

### evolve-soul
Evolves a soul to a new form and optionally changes its realm.

**Parameters:**
- `soul-id` (uint): ID of the soul to evolve
- `new-form` (uint): Target form type
- `new-realm` (uint): Target dimensional realm

**Requirements:**
- Sufficient karma balance
- Evolution cooldown period elapsed
- Soul not bound to contract
- Valid form and realm types

**Effects:**
- Closes current incarnation record
- Creates new incarnation entry
- Increases lifetime count
- Increases power level by 10
- Deducts karma cost

### award-karma
Awards karma points to a soul.

**Parameters:**
- `soul-id` (uint): Target soul ID
- `karma-amount` (int): Amount of karma to award
- `reason` (string-ascii 128): Reason for karma award

**Creates:**
- Karma ledger transaction record
- Event log entry
- Updates current incarnation karma tracking

### transfer-soul
Transfers soul ownership to a new address.

**Parameters:**
- `soul-id` (uint): Soul to transfer
- `new-owner` (principal): Recipient address

**Requirements:**
- Caller must be current owner
- Soul must not be bound to contract

### bind-soul-to-contract
Binds a soul to an external smart contract.

**Parameters:**
- `soul-id` (uint): Soul to bind
- `contract` (principal): Contract address to bind to

**Effects:**
- Sets soul state to Bound
- Prevents evolution and transfers

### unbind-soul-from-contract
Releases a soul from contract binding.

**Parameters:**
- `soul-id` (uint): Soul to unbind

**Effects:**
- Removes contract binding
- Returns soul state to Active

### create-soul-bond
Establishes a relationship between two souls.

**Parameters:**
- `first-soul` (uint): First soul ID
- `second-soul` (uint): Second soul ID
- `relationship-type` (uint): Type of relationship (1-10)

**Requirements:**
- Caller must own at least one of the souls
- Souls must be different

## Read-Only Functions

### get-soul
Retrieves complete soul data.

**Parameters:**
- `soul-id` (uint): Soul ID to query

**Returns:** Soul record or none

### get-incarnation
Retrieves specific incarnation record.

**Parameters:**
- `soul-id` (uint): Soul ID
- `incarnation-number` (uint): Incarnation number

**Returns:** Incarnation record or none

### get-karma-transaction
Retrieves karma transaction record.

**Parameters:**
- `soul-id` (uint): Soul ID
- `transaction-id` (uint): Transaction ID

**Returns:** Karma ledger entry or none

### get-soul-bond
Retrieves relationship data between two souls.

**Parameters:**
- `first-soul` (uint): First soul ID
- `second-soul` (uint): Second soul ID

**Returns:** Relationship record or none

### get-owner-souls
Retrieves all souls owned by an address.

**Parameters:**
- `owner` (principal): Owner address

**Returns:** List of soul IDs (max 100)

### get-event
Retrieves event log entry.

**Parameters:**
- `event-id` (uint): Event ID

**Returns:** Event record or none

### get-system-stats
Retrieves system-wide statistics.

**Returns:**
- Total souls created
- Current evolution fee
- Maintenance mode status
- Total events logged

### check-evolution-eligibility
Checks if a soul can evolve to a target form.

**Parameters:**
- `soul-id` (uint): Soul ID
- `target-form` (uint): Desired form type

**Returns:**
- Eligibility status
- Required karma
- Available karma
- Remaining cooldown blocks

## Administrative Functions

### set-maintenance-mode
Enables or disables maintenance mode.

**Parameters:**
- `enabled` (bool): Maintenance mode state

**Access:** Contract owner only

### set-evolution-fee
Updates the evolution fee amount.

**Parameters:**
- `new-fee` (uint): New fee amount

**Access:** Contract owner only

### admin-adjust-karma
Administratively adjusts soul karma balance.

**Parameters:**
- `soul-id` (uint): Target soul
- `karma-adjustment` (int): Karma change amount
- `reason` (string-ascii 128): Adjustment reason

**Access:** Contract owner only

## Error Codes

- `ERR-UNAUTHORIZED-ACCESS` (u100): Caller lacks required permissions
- `ERR-SOUL-NOT-FOUND` (u101): Soul ID does not exist
- `ERR-ENTITY-ALREADY-EXISTS` (u102): Entity already exists
- `ERR-INSUFFICIENT-KARMA` (u103): Not enough karma for operation
- `ERR-INVALID-FORM-TYPE` (u104): Invalid form type specified
- `ERR-EVOLUTION-ON-COOLDOWN` (u105): Evolution cooldown active
- `ERR-INVALID-AMOUNT` (u106): Invalid amount specified
- `ERR-SOUL-IS-BOUND` (u107): Soul is bound to contract
- `ERR-INVALID-REALM` (u108): Invalid realm specified
- `ERR-INVALID-PARAMETERS` (u109): Invalid parameters provided

## Data Structures

### Soul Record
- Owner address
- Birth block
- Current form type
- Lifetime count
- Karma balance
- Current state
- Last evolution block
- Current realm
- Power level
- Bound contract (optional)
- Description

### Incarnation Record
- Form type
- Birth block
- Death block (optional)
- Karma earned
- Realm location
- Achievements list
- Life story

### Karma Ledger Entry
- Amount
- Reason
- Block height
- Initiator

### Soul Relationship
- Relationship type
- Bond strength
- Established timestamp

## Usage Examples

### Creating a Soul
```clarity
(contract-call? .soul-evolution create-soul "A brave warrior's soul")
```

### Evolving a Soul
```clarity
(contract-call? .soul-evolution evolve-soul u1 u4 u3)
```

### Awarding Karma
```clarity
(contract-call? .soul-evolution award-karma u1 250 "Completed heroic quest")
```

### Creating a Soul Bond
```clarity
(contract-call? .soul-evolution create-soul-bond u1 u2 u1)
```