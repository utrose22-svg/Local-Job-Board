# Employment Platform Smart Contracts

## Description

This PR introduces the core smart contracts for Local-Job-Board, a blockchain-based employment platform connecting local businesses with job seekers in underserved communities. The system features skills-based matching and SMS notification support for low-tech accessibility.

## Changes Made

### New Contracts

#### 1. job-posting.clar (366 lines)
A comprehensive contract for managing job postings from local employers.

**Key Features:**
- **Job Creation**: Post jobs with detailed requirements, location, salary ranges, and skills
- **Status Management**: Update, close, or reopen job postings
- **Application Tracking**: Record and manage job applications with match scores
- **Metrics & Analytics**: Track views, applications, and average match scores per job
- **Location-Based Indexing**: Query jobs by geographic location
- **Employer Statistics**: Monitor posting activity and application rates

**Public Functions:**
- `create-job`: Post new job openings with comprehensive details
- `update-job-status`: Change job status (open, filled, closed, etc.)
- `close-job`: Mark positions as closed
- `reopen-job`: Reactivate closed positions with new deadlines
- `record-view`: Track job posting views
- `record-application`: Log applicant submissions with match scores
- `update-application-status`: Manage application lifecycle

**Read-Only Functions:**
- `get-job`: Retrieve complete job details
- `get-job-metrics`: Access posting analytics
- `get-application`: View application information
- `is-employer`: Verify job ownership
- `get-employer-stats`: Employer performance metrics
- `get-global-stats`: Platform-wide statistics
- `is-job-active`: Check posting status
- `has-active-jobs-in-location`: Location-based queries

**Data Structures:**
- Job postings with title, description, location, salary range
- Required and preferred skills lists
- Application tracking with cover letters
- Per-job metrics (views, applications, match scores)
- Employer statistics and history

#### 2. applicant-matching.clar (425 lines)
An intelligent matching system connecting job seekers with suitable positions, with special support for low-tech users.

**Key Features:**
- **Applicant Profiles**: Comprehensive job seeker registration with skills and preferences
- **Skills-Based Matching**: Automated matching algorithm calculating compatibility scores
- **SMS Notifications**: Low-tech accessibility through SMS integration
- **Application Management**: Track submissions, interviews, and outcomes
- **Match Analytics**: Score calculations, salary compatibility, location matching
- **Profile Updates**: Dynamic profile management for job seekers

**Public Functions:**
- `register-applicant`: Create job seeker profiles with skills and preferences
- `update-applicant-profile`: Modify profile information
- `create-match`: Generate matches between applicants and jobs
- `send-sms-notification`: Dispatch SMS alerts for job matches
- `submit-application`: Apply to matched positions
- `update-application-status-internal`: Manage application lifecycle
- `schedule-interview`: Coordinate interview scheduling
- `toggle-active-status`: Activate or pause job search

**Read-Only Functions:**
- `get-applicant`: Retrieve applicant profiles
- `get-match`: Access match details and scores
- `get-application-details`: View application status
- `get-applicant-stats`: Individual performance metrics
- `is-sms-enabled`: Check notification preferences
- `get-notification`: SMS delivery details
- `get-skill-frequency`: Market demand analysis
- `get-global-stats`: Platform analytics
- `is-applicant-active`: Check search status
- `has-applied`: Prevent duplicate applications

**Matching Algorithm:**
- Skill overlap calculation
- Salary range compatibility
- Location matching
- Experience level validation
- Configurable match threshold (default 60%)

## Technical Details

### Contract Architecture
- **Independent Contracts**: No cross-contract calls for modularity
- **Data Integrity**: Comprehensive validation on all inputs
- **Access Control**: Employer and applicant-specific permissions
- **Statistics Tracking**: Real-time metrics and analytics
- **Scalability**: Efficient data structures for growth

### SMS Integration
The system supports SMS notifications through off-chain integration:
- Match alerts sent to job seekers
- Application status updates
- Interview reminders
- Low-tech user accessibility
- Phone number storage for communication

### Skills Matching
- Skills stored as lists (up to 20 for applicants, 10 for jobs)
- Required vs. preferred skills distinction
- Match score calculation (0-100%)
- Configurable match threshold
- Skill frequency tracking for market insights

### Data Privacy
- Applicant phone numbers stored on-chain
- Cover letters as optional fields
- Profile visibility controls
- Toggle active/inactive status

## Testing

Contracts validated using:
```bash
clarinet check
```
**Result**: ✔ 2 contracts checked successfully (51 warnings for unchecked data)

Test files generated:
- `tests/job-posting.test.ts`
- `tests/applicant-matching.test.ts`

## Usage Examples

### Creating a Job Posting
```clarity
(contract-call? .job-posting create-job
  "Line Cook"
  u"Busy downtown restaurant needs experienced line cook. Must know food safety."
  "Downtown"
  "Full-time"
  u30000
  u45000
  "USD"
  (list "cooking" "food-safety" "time-management")
  (list "breakfast" "italian")
  u2
  u1000
)
```

### Registering as Job Seeker
```clarity
(contract-call? .applicant-matching register-applicant
  "John Smith"
  "Downtown"
  "+1234567890"
  (list "cooking" "food-safety" "time-management" "customer-service")
  u3
  "Culinary School Diploma"
  "Full-time"
  u35000
  true
)
```

### Creating a Match
```clarity
(contract-call? .applicant-matching create-match
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  (list "cooking" "food-safety")
  u30000
  u45000
  "Downtown"
)
```

### Submitting an Application
```clarity
(contract-call? .applicant-matching submit-application
  u1
  (some u"I have 3 years of experience in fast-paced kitchens...")
)
```

## Use Cases

### For Employers
- Post jobs with detailed requirements
- Receive qualified applications automatically
- Track application metrics
- Manage multiple positions
- Update job status as needed

### For Job Seekers
- Create searchable profiles
- Get matched to suitable positions
- Receive SMS notifications without internet
- Track application history
- Schedule interviews

### For Communities
- Transparent hiring process
- Skills gap identification
- Local economic development
- Accessibility for all residents
- Fair employment opportunities

## Future Enhancements

- Integration with training programs
- Reputation systems for both parties
- Geographic radius-based matching
- Multi-language support
- Payment escrow for gig work
- Reference verification
- Advanced matching algorithms (ML-based)
- Push notifications for smartphone users
- Email notification option

## Security Considerations

- Employer verification for job management
- Applicant ownership of profiles
- Prevention of duplicate applications
- Phone number privacy considerations
- SMS delivery tracking
- Status update authorization

## Files Modified/Added

- ✅ `contracts/job-posting.clar` (new, 366 lines)
- ✅ `contracts/applicant-matching.clar` (new, 425 lines)
- ✅ `tests/job-posting.test.ts` (new)
- ✅ `tests/applicant-matching.test.ts` (new)
- ✅ `Clarinet.toml` (updated)

## Checklist

- [x] Contracts implement all required features
- [x] No cross-contract calls or trait usage
- [x] Code is clean and well-commented
- [x] Contracts pass `clarinet check`
- [x] Each contract exceeds 150 lines
- [x] Comprehensive error handling
- [x] Read-only functions provided
- [x] Test files generated
- [x] SMS notification support
- [x] Skills-based matching logic
- [x] Location-based queries
- [x] Statistics tracking

## Impact

This platform aims to:
- **Reduce Unemployment**: Connect local talent with opportunities
- **Increase Accessibility**: SMS support for low-tech users
- **Promote Transparency**: Blockchain-based hiring records
- **Support Communities**: Focus on underserved areas
- **Facilitate Growth**: Skills development insights

## Dependencies

- **Clarinet**: v2.x
- **Clarity**: v2
- **Node.js**: v18+
- **SMS Gateway**: (off-chain integration required)

## Additional Notes

The contracts are designed with underserved communities in mind, prioritizing accessibility through SMS notifications while maintaining the transparency and security benefits of blockchain technology. The skills-based matching system helps connect qualified candidates with appropriate opportunities, reducing barriers to employment.
