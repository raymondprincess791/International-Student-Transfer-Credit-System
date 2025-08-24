# International Student Transfer Credit System

A comprehensive blockchain-based system for managing international student credit transfers, course equivalencies, and academic mobility tracking using Clarity smart contracts.

## System Overview

This system provides a decentralized solution for:

- **Student Registry**: Core student profile management and institutional affiliations
- **Course Equivalency Mapping**: Cross-institutional course mapping and equivalency standards
- **Credit Transfer Approval**: Automated approval workflows for credit transfers
- **Transcript Verification**: Secure academic transcript verification and translation
- **Student Mobility Tracking**: Visa and immigration compliance tracking for student mobility

## Architecture

The system consists of five interconnected smart contracts:

1. **student-registry.clar** - Core student profile and institutional data management
2. **course-equivalency.clar** - Course mapping and equivalency standards across institutions
3. **credit-transfer.clar** - Credit transfer approval and processing workflows
4. **transcript-verification.clar** - Academic transcript verification and translation services
5. **mobility-tracking.clar** - Student mobility and visa compliance tracking

## Key Features

- Decentralized student identity management
- Cross-institutional course equivalency mapping
- Automated credit transfer approvals
- Secure transcript verification with translation support
- Immigration and visa compliance tracking
- Quality assurance for international education standards

## Smart Contract Functions

### Student Registry
- Register new students with institutional affiliations
- Update student profiles and academic status
- Manage institutional partnerships and accreditations

### Course Equivalency
- Map courses between institutions
- Define equivalency standards and credit values
- Support for different grading systems and academic calendars

### Credit Transfer
- Submit transfer requests with supporting documentation
- Automated approval based on predefined criteria
- Manual review workflow for complex cases

### Transcript Verification
- Upload and verify academic transcripts
- Translation services for international documents
- Cryptographic proof of academic achievements

### Mobility Tracking
- Track student movements between institutions
- Visa and immigration status monitoring
- Compliance reporting for regulatory authorities

## Getting Started

1. Deploy the contracts in the following order:
    - student-registry.clar
    - course-equivalency.clar
    - credit-transfer.clar
    - transcript-verification.clar
    - mobility-tracking.clar

2. Initialize institutional partnerships and accreditations
3. Set up course equivalency mappings
4. Configure approval workflows and criteria

## Testing

Run the test suite using Vitest:

\`\`\`bash
npm test
\`\`\`

## Configuration

See `Clarinet.toml` for contract deployment configuration and `package.json` for dependencies.
