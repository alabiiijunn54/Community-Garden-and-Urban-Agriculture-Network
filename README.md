# Community Garden and Urban Agriculture Network

A blockchain-based system for managing community gardens and urban agriculture initiatives using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a decentralized platform for managing community gardens through five interconnected smart contracts that handle plot allocation, resource sharing, harvest distribution, soil monitoring, and educational programs.

## Smart Contracts

### 1. Plot Allocation Management (`plot-allocation.clar`)
- Assigns garden plots to community members
- Tracks plot usage and availability
- Manages plot reservations and transfers
- Handles plot fees and deposits

### 2. Seed and Tool Sharing (`seed-tool-sharing.clar`)
- Coordinates sharing of gardening supplies
- Tracks inventory of seeds, tools, and equipment
- Manages lending and borrowing between members
- Handles resource requests and availability

### 3. Harvest Distribution (`harvest-distribution.clar`)
- Manages distribution of produce to food banks and community kitchens
- Tracks harvest quantities and recipients
- Coordinates pickup and delivery schedules
- Records community impact metrics

### 4. Soil Quality Monitoring (`soil-monitoring.clar`)
- Tracks soil health metrics across different plots
- Records pH levels, nutrient content, and contamination data
- Provides recommendations for soil improvements
- Maintains historical soil quality data

### 5. Educational Program Coordination (`education-programs.clar`)
- Schedules gardening classes and workshops
- Manages instructor assignments and participant registration
- Tracks educational program attendance and completion
- Coordinates skill-sharing sessions between members

## Features

- **Decentralized Governance**: Community-driven decision making
- **Transparent Resource Management**: All transactions recorded on blockchain
- **Automated Plot Assignment**: Fair allocation system based on community needs
- **Resource Sharing Economy**: Efficient sharing of tools and supplies
- **Impact Tracking**: Measurable community benefits and food security improvements
- **Educational Integration**: Built-in learning and skill development programs

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for contract deployment

### Installation

1. Clone the repository
2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

## Contract Architecture

### Data Structures

Each contract maintains its own data maps and variables:

- **Plot Allocation**: Plot assignments, member registrations, plot status
- **Seed/Tool Sharing**: Inventory tracking, lending records, member contributions
- **Harvest Distribution**: Harvest records, distribution schedules, recipient data
- **Soil Monitoring**: Soil test results, plot health scores, improvement recommendations
- **Education Programs**: Class schedules, instructor profiles, participant records

### Access Control

- **Admin Functions**: Contract deployment and system configuration
- **Member Functions**: Plot management, resource sharing, program participation
- **Public Functions**: Information queries and community metrics

## Usage Examples

### Registering as a Community Member
\`\`\`clarity
(contract-call? .plot-allocation register-member "John Doe" "john@email.com")
\`\`\`

### Requesting a Garden Plot
\`\`\`clarity
(contract-call? .plot-allocation request-plot u1 u12) ;; Plot 1 for 12 months
\`\`\`

### Sharing Seeds with Community
\`\`\`clarity
(contract-call? .seed-tool-sharing add-seeds "tomato" u50 u30) ;; 50 seeds, 30 days availability
\`\`\`

### Recording Harvest
\`\`\`clarity
(contract-call? .harvest-distribution record-harvest u1 "tomatoes" u25) ;; Plot 1, 25 lbs tomatoes
\`\`\`

### Submitting Soil Test Results
\`\`\`clarity
(contract-call? .soil-monitoring submit-soil-test u1 u65 u75 u85) ;; Plot 1, pH 6.5, nutrients 75%, organic 85%
\`\`\`

### Scheduling Educational Workshop
\`\`\`clarity
(contract-call? .education-programs schedule-workshop "Composting Basics" u1640995200 u20) ;; Workshop on Jan 1, 2022, max 20 participants
\`\`\`

## Testing

The project includes comprehensive tests for all contracts using Vitest:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Contract deployment and initialization
- Member registration and authentication
- Plot allocation and management
- Resource sharing workflows
- Harvest recording and distribution
- Soil monitoring and recommendations
- Educational program coordination

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Community Impact

This system aims to:
- Increase urban food security
- Build stronger community connections
- Promote sustainable agriculture practices
- Provide educational opportunities
- Create transparent resource sharing
- Support local food banks and kitchens

## Support

For questions or support, please open an issue in the repository or contact the community garden network administrators.
