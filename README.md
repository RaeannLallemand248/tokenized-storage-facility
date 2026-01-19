# Tokenized Storage Facility

A blockchain-based self-storage marketplace built on the Stacks blockchain. This platform tokenizes storage units, enabling transparent rental management, automated access control, dynamic pricing, and seamless facility partnerships.

## Overview

The Tokenized Storage Facility transforms traditional self-storage operations by bringing them onto the blockchain. Each storage unit becomes a digital asset with tokenized representation, allowing for transparent rental transactions, automated access management, and trustless facility operations. The system bridges physical storage facilities with blockchain technology to create a more efficient and transparent marketplace.

## Features

### Core Functionality
- **Unit Tokenization**: Each storage unit is represented as a unique token on the blockchain
- **Automated Access Control**: Smart contract-managed access to storage units
- **Dynamic Pricing**: Market-driven pricing with automated adjustments
- **Transparent Rentals**: Immutable rental history and payment tracking
- **Facility Partnerships**: Multi-facility support with partnership management
- **Unit Specifications**: Detailed unit metadata including size, type, location, and amenities
- **Availability Tracking**: Real-time unit availability status
- **Rental Management**: Complete lifecycle from booking to check-out

### Technical Features
- Blockchain-verified rental agreements
- Automated payment processing records
- Unit location and access tracking
- Facility-level management controls
- Renter verification and history
- Unit capacity and specification tracking

## Smart Contract: unit-registry

The `unit-registry` contract is the core of the tokenized storage system, managing all aspects of storage unit operations.

### Key Capabilities
1. **Unit Registration**
   - Register storage units with complete specifications
   - Define unit size, type, location, and features
   - Set pricing and availability
   - Link units to facility partnerships

2. **Rental Operations**
   - Process unit rental requests
   - Manage rental periods and extensions
   - Track rental status and history
   - Handle unit returns and check-outs

3. **Access Management**
   - Grant and revoke access to units
   - Track access timestamps
   - Manage facility access permissions
   - Coordinate with physical access systems

4. **Facility Partnerships**
   - Register storage facilities
   - Manage facility-level permissions
   - Track facility units and capacity
   - Handle multi-location operations

## Use Cases

### Individual Storage
Individuals needing temporary storage during moves, renovations, or life transitions can easily find, rent, and access units through the blockchain platform with transparent pricing and automated access.

### Business Storage
Small businesses requiring inventory storage can leverage the platform for flexible, short-term or long-term storage solutions with clear pricing and easy expansion as needs grow.

### Facility Operators
Storage facility operators can tokenize their units, automate rental management, reduce administrative overhead, and tap into a broader customer base through the decentralized marketplace.

### Property Managers
Property management companies can offer storage as an amenity to residents, managing multiple facility partnerships and providing transparent billing integration.

## Benefits

### For Renters
- Transparent pricing with no hidden fees
- Instant unit availability information
- Automated access with blockchain verification
- Immutable rental agreements
- Easy online rental management
- Access history records

### For Facility Owners
- Reduced administrative overhead
- Automated rental processing
- Transparent partnership agreements
- Blockchain-verified transactions
- Improved occupancy tracking
- Dynamic pricing capabilities

### For the Ecosystem
- Decentralized marketplace
- Trustless rental agreements
- Transparent pricing discovery
- Immutable rental records
- Automated access control
- Fraud prevention

## Getting Started

### Prerequisites
- Stacks wallet
- STX tokens for transaction fees
- Clarinet for development and testing

### Installation
```bash
# Clone the repository
git clone https://github.com/RaeannLallemand248/tokenized-storage-facility.git

# Navigate to project directory
cd tokenized-storage-facility

# Install dependencies
npm install

# Run tests
npm test
```

### Usage
```clarity
;; Register a storage unit
(contract-call? .unit-registry register-unit
  u1
  "Climate Controlled 10x10"
  u100
  "Building A - Floor 2"
  u50000
  true)

;; Rent a unit
(contract-call? .unit-registry rent-unit u1 u30)

;; Check unit availability
(contract-call? .unit-registry get-unit-info u1)
```

## Architecture

The system leverages Clarity smart contracts on the Stacks blockchain to provide:
- **Immutability**: Unit specifications and rental history cannot be altered
- **Transparency**: All rentals and access events are publicly verifiable
- **Automation**: Smart contracts handle rental logic and access control
- **Security**: Cryptographic verification of all transactions
- **Decentralization**: No single point of failure or centralized control

## Development

### Contract Testing
```bash
clarinet check
clarinet test
```

### Local Development
```bash
clarinet console
```

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## License

MIT License - see LICENSE file for details

## Support

For questions or support, please open an issue on GitHub.

---

Built with ❤️ on Stacks blockchain
