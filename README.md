A blockchain-based system for maintaining transparent vehicle histories and dealership service records.

## Overview

This smart contract provides a decentralized registry where used car dealerships can record and verify vehicle authenticity, ownership transfers, service history, and maintenance records. All data is stored immutably on the blockchain, ensuring transparency and preventing fraud in the used car market.

## Core Features

### Vehicle Registration
- Register vehicles with VIN, make, model, year, and mileage
- Track current ownership and dealership associations
- Maintain vehicle status (available, sold, under-service)

### Service Records
- Log all maintenance and repair work performed
- Track service dates, descriptions, and costs
- Associate records with specific vehicles and dealerships

### Dealership Management
- Register and verify dealership credentials
- Track dealership reputation through transaction history
- Maintain dealership contact information and licensing

### Ownership Transfers
- Record vehicle sales between dealerships and customers
- Maintain complete ownership history chain
- Timestamp all transfers for audit purposes

### Verification System
- Authenticate vehicle information against records
- Verify service history completeness
- Validate dealership credentials and licensing

## Data Structures

The contract uses comprehensive maps to store:
- Vehicle details and current status
- Service history entries
- Dealership profiles and verification status
- Ownership transfer logs
- Mileage update records

## Access Control

- Contract owner has administrative privileges
- Only verified dealerships can register vehicles and log services
- Public read access for transparency
- Transfer authorization requires proper ownership validation

## Use Cases

- **Buyers**: Verify complete vehicle history before purchase
- **Dealerships**: Maintain transparent records to build trust
- **Regulators**: Audit vehicle and service records
- **Insurance**: Validate vehicle condition and history

## Security Features

- Immutable record storage prevents tampering
- Principal-based authentication ensures data integrity
- Status checks prevent invalid state transitions
- Ownership validation prevents unauthorized transfers

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
git clone <repository-url>
cd car-dealership-registry
```

### Testing

```bash
clarinet check
clarinet test
```

### Deployment

Follow Stacks blockchain deployment procedures using Clarinet.

## Technical Details

- Written in Clarity
- Designed for Stacks blockchain
- No external dependencies or cross-contract calls
- Gas-optimized data structures

## License

MIT License
