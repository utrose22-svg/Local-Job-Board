# Local-Job-Board

Connect local businesses with job seekers in underserved areas.

## Overview

Local-Job-Board is a blockchain-based employment platform designed to bridge the gap between local businesses and job seekers in underserved communities. By leveraging smart contracts on the Stacks blockchain, this system provides a transparent, accessible, and efficient way to match employers with potential employees, with special consideration for low-tech users through SMS notifications.

## Problem Statement

Many underserved areas face significant employment challenges:
- Limited access to traditional job posting platforms
- Lack of internet connectivity or smartphone access
- Disconnect between local businesses and available talent
- Difficulty in skills-based matching for both employers and job seekers

## Solution

Local-Job-Board addresses these challenges through:
- **Blockchain-based transparency**: All job postings and applications are immutably recorded
- **Skills-based matching**: Intelligent algorithms match candidate skills to job requirements
- **Low-tech accessibility**: SMS notifications ensure reach to users without smartphones
- **Local focus**: Designed specifically for community-level employment connections
- **Fair and transparent process**: Smart contracts ensure consistent application of rules

## Features

### Job Posting Management
- Create detailed job postings with requirements, location, and salary information
- Define required and preferred skills for each position
- Set application deadlines and position status
- Update or close job postings as needed
- Track application metrics per posting

### Applicant Matching System
- Register job seeker profiles with skills and experience
- Automated skills-based matching to relevant job postings
- Match score calculation based on requirements alignment
- SMS notification integration for low-tech accessibility
- Application tracking and status management

## Smart Contracts

### job-posting
Manages the creation, updating, and tracking of job postings from local businesses.

**Key Functions:**
- Create new job postings with detailed requirements
- Update job information and status
- Close or reopen positions
- Track applications and views
- Query jobs by location or status

### applicant-matching
Handles job seeker profiles and matches them with suitable positions based on skills and requirements.

**Key Functions:**
- Register job seekers with skill profiles
- Match candidates to appropriate job postings
- Calculate match scores
- Submit and track applications
- Manage SMS notification preferences
- Record application history

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Notification System:** SMS integration (off-chain)

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/utrose22-svg/Local-Job-Board.git

# Navigate to project directory
cd Local-Job-Board

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run tests
npm test
```

## Project Structure

```
Local-Job-Board/
├── contracts/
│   ├── job-posting.clar
│   └── applicant-matching.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Use Cases

### For Employers
1. **Post Job Openings:** Create detailed listings with requirements and salary ranges
2. **Receive Applications:** Get matched with qualified candidates automatically
3. **Track Responses:** Monitor application metrics and candidate engagement
4. **Manage Positions:** Update or close postings as hiring needs change

### For Job Seekers
1. **Create Profile:** Register skills and experience on the blockchain
2. **Get Matched:** Automatically receive notifications for relevant opportunities
3. **Apply for Jobs:** Submit applications with transparent tracking
4. **Low-Tech Access:** Receive SMS notifications even without internet access

### For Communities
1. **Transparent Hiring:** All postings and processes are recorded immutably
2. **Skills Development:** Identify skill gaps in the local job market
3. **Economic Growth:** Connect local talent with local opportunities
4. **Accessibility:** Ensure everyone can participate regardless of tech access

## Workflow Example

1. **Business Posts Job**
   - Restaurant needs a cook with 2 years experience
   - Posts position with $15-$18/hr salary range
   - Specifies required skills: cooking, food safety

2. **Job Seeker Registers**
   - Cook registers profile with relevant skills
   - Enables SMS notifications

3. **Automatic Matching**
   - System calculates match score (e.g., 85%)
   - Sends SMS notification to job seeker
   - Job seeker applies through platform

4. **Transparent Process**
   - Application tracked on blockchain
   - Both parties can verify status
   - Fair consideration guaranteed

## SMS Integration

For low-tech users, the system supports SMS notifications through off-chain integration:
- Job match alerts
- Application status updates
- Interview scheduling
- Simple commands for interaction

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## Future Enhancements

- Integration with local training programs
- Reputation system for employers and job seekers
- Multi-language support
- Geographic radius-based matching
- Payment escrow for gig work
- Reference verification system

## License

This project is open source and available under the MIT License.

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built to serve underserved communities and promote economic opportunity through accessible technology.
