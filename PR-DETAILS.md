## Summary
This PR introduces the `unit-registry` smart contract that tokenizes storage units and manages the complete rental lifecycle on the Stacks blockchain.

## Changes
- Implemented storage facility registration system
- Built comprehensive unit tokenization with detailed specifications
- Created rental management with automated lifecycle tracking
- Added access control framework for units
- Implemented dynamic pricing capabilities
- Built facility partnership management system
- Created read-only query functions for all entities

## Contract Features

### Facility Management
- Register storage facilities with location and capacity information
- Track total and available units per facility
- Manage facility active/inactive status
- Owner-controlled facility operations
- Multi-facility support for operators

### Unit Registration & Tokenization
- Tokenize individual storage units on blockchain
- Store complete unit specifications (size, type, location, features)
- Track climate control and floor level details
- Set and update pricing per unit
- Manage unit availability status
- Link units to parent facilities

### Rental Operations
- Rent units with customizable duration (in months)
- Automatic rental period calculation using block heights
- Track rental start and end blocks
- Create immutable rental records
- Manage active rental status
- Handle rental termination and unit returns
- Prevent double-booking with availability checks

### Access Management
- Set and manage unit access codes
- Authorize facility owners and current renters
- Track access permissions per rental
- Grant and revoke access automatically
- Coordinate with physical access systems

### Pricing & Updates
- Dynamic per-unit pricing
- Owner-controlled price updates
- Preserve pricing history in rental records
- Monthly rate tracking per rental

## Data Structures
- **Storage Units**: Complete unit specifications with tokenization data
- **Facilities**: Facility information with ownership and capacity tracking
- **Rentals**: Rental records with duration, rates, and access status
- **Unit Rentals**: Current rental tracking and rental count per unit
- **Renter History**: Historical rental data per user (structure defined)
- **Access Logs**: Access event tracking (structure defined)
- **Facility Managers**: Manager authorization system (structure defined)

## Error Handling
- Owner and authorization validation
- Facility existence checks
- Unit availability verification
- Double-booking prevention
- Active rental validation
- Unauthorized access prevention
- Proper error codes for all failure cases

## Technical Details
- 363 lines of clean Clarity code
- 7 public functions for state modification
- 8 read-only functions for data queries
- 2 private helper functions for access control
- 7 data maps for comprehensive state management
- 3 nonce counters for ID generation
- 8 error constants for validation

## Key Workflows

### Facility Operator Workflow
1. Register facility with `register-facility`
2. Add units with `register-unit`
3. Update pricing with `update-unit-price`
4. Manage facility status with `update-facility-status`

### Renter Workflow
1. Query available units with `is-unit-available`
2. View unit details with `get-unit-info`
3. Rent unit with `rent-unit`
4. Access unit using assigned code
5. Return unit with `end-rental`

### Access Control
- Facility owners can manage their units
- Current renters can set access codes
- Automatic access grant upon rental
- Automatic access revoke upon rental end

## Security Considerations
- Principal-based authorization throughout
- Facility ownership validation
- Unit availability checks prevent double-booking
- Active rental validation
- Immutable rental history
- Blockchain-verified transactions
- Private helper functions for access control logic

## Testing Recommendations
- Test facility registration by different users
- Verify unit registration with various specifications
- Test rental flow from booking to return
- Validate authorization on all protected operations
- Test edge cases (unavailable units, expired rentals)
- Verify pricing updates and access code management
- Test multi-facility operations
