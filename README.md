
## Overview

The NFT Talent Pass contract allows professionals to:
- Mint their professional credentials as unique NFTs
- Add and manage multiple skill sets with proficiency levels
- Receive and store endorsements from verified sources
- Record work experience and employment history
- Attach educational qualifications and certifications
- Update metadata while maintaining immutable historical records
- Transfer or showcase their talent pass across platforms

## Key Features

### Professional Profile NFTs
Each Talent Pass is a unique NFT containing comprehensive professional information stored on-chain, making credentials portable and verifiable.

### Skill Management
Professionals can list skills with proficiency ratings (1-100), categories (technical, soft, language, domain), and years of experience.

### Endorsement System
Verified endorsers can vouch for specific skills or overall professional competency, creating a trust network for credential validation.

### Work History Tracking
Employment records include company names, positions, duration, and descriptions, all stored immutably on the blockchain.

### Education & Certifications
Academic achievements and professional certifications are recorded with institution details, dates, and credential identifiers.

### Metadata Updates
While core credential data remains immutable, professionals can update their profile URI and active status as their careers evolve.

## Contract Architecture

The smart contract manages:
- NFT minting and ownership
- Skill registry with proficiency metrics
- Endorsement collection from authorized validators
- Work experience chronology
- Educational credential storage
- Profile metadata and status management

## Use Cases

- **Job Seekers**: Create verifiable professional credentials that can't be falsified
- **Employers**: Verify candidate qualifications through blockchain records
- **Recruiters**: Access trustworthy talent data with endorsement history
- **Professional Networks**: Build reputation systems based on on-chain credentials
- **Educational Institutions**: Issue verifiable diplomas and certificates
- **Licensing Bodies**: Provide blockchain-based professional certifications

## Technical Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: NFT with extended metadata
- **Development**: Clarinet

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment

### Installation
```bash
clarinet check
clarinet test
```

### Usage
Mint your first Talent Pass by calling the `mint-talent-pass` function with your professional URI. Then progressively build your profile by adding skills, endorsements, work history, and education records.

## Security

All credential data is stored on-chain with immutable records. Only the NFT owner can update their own profile information, while endorsements require separate authorization to prevent self-endorsement abuse.

## License

MIT
