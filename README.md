# Student Mental Health Support Network

A comprehensive blockchain-based system for coordinating student mental health resources, built on the Stacks blockchain using Clarity smart contracts.

## System Overview

This system provides a decentralized platform for managing student mental health support services with privacy protection and efficient resource coordination.

### Core Components

1. **Counselor Management Contract** (`counselor-management.clar`)
    - Counselor registration and profile management
    - Availability scheduling and calendar management
    - Specialization and qualification tracking

2. **Appointment Scheduling Contract** (`appointment-scheduling.clar`)
    - Student appointment booking system
    - Automated scheduling with availability matching
    - Appointment status tracking and notifications

3. **Crisis Response Contract** (`crisis-response.clar`)
    - Emergency intervention protocols
    - Crisis severity assessment and routing
    - Emergency contact and response coordination

4. **Peer Support Contract** (`peer-support.clar`)
    - Support group creation and management
    - Peer matching based on interests and needs
    - Group activity coordination and tracking

5. **Progress Tracking Contract** (`progress-tracking.clar`)
    - Treatment outcome measurement
    - Progress milestone tracking
    - Anonymous analytics and reporting

## Key Features

### Privacy Protection
- All personal data is encrypted and access-controlled
- Students maintain ownership of their mental health records
- Counselors can only access authorized information
- Anonymous reporting for system analytics

### Crisis Intervention
- 24/7 emergency response protocols
- Automated severity assessment
- Direct routing to appropriate crisis resources
- Emergency contact notification system

### Resource Coordination
- Real-time counselor availability tracking
- Intelligent appointment scheduling
- Peer support group matching
- Progress tracking and outcome measurement

### Access Control
- Role-based permissions (students, counselors, administrators)
- Secure authentication and authorization
- Privacy-preserving data sharing
- Audit trail for all system interactions

## Data Types

### Student Profile
- Student ID (principal)
- Emergency contacts
- Privacy preferences
- Support group preferences

### Counselor Profile
- Counselor ID (principal)
- Specializations
- Availability schedule
- Contact information

### Appointment
- Unique appointment ID
- Student and counselor principals
- Scheduled time and duration
- Status (scheduled, completed, cancelled)

### Crisis Event
- Event ID
- Severity level (1-5)
- Response status
- Assigned responders

### Support Group
- Group ID
- Topic/focus area
- Member list
- Meeting schedule

## Security Considerations

- All sensitive data is stored with access controls
- Emergency protocols bypass normal privacy restrictions when necessary
- Audit logs track all system interactions
- Regular security assessments and updates

## Getting Started

1. Deploy contracts to Stacks testnet/mainnet
2. Initialize system with administrator accounts
3. Register counselors and verify credentials
4. Enable student registration and onboarding
5. Configure crisis response protocols

## Testing

Run the test suite with:
\`\`\`bash
npm test
\`\`\`

Tests cover all contract functions, edge cases, and security scenarios.
