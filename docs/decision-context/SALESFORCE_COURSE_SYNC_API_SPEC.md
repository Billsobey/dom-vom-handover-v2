# Salesforce Course Sync - API Specification

## Overview

This document specifies the Salesforce configuration required to receive course data from the Plymouth University CMS. The CMS will sync published courses to Salesforce via the REST API, creating or updating course records using the upsert operation.

## Salesforce Object Setup

### Custom Object: Course__c

Create a new custom object named `Course__c` with the following configuration:

**Object Settings:**
- **Object Label:** Course
- **Plural Label:** Courses
- **Record Name:** Course Name
- **Data Type:** Text
- **Allow Reports:** Yes
- **Allow Activities:** Yes
- **Track Field History:** Optional (recommended for audit trail)

## Field Specifications

### Required Fields

| Field Label | API Name | Type | Length | Required | External ID | Unique | Description |
|------------|----------|------|--------|----------|-------------|--------|-------------|
| External ID | `External_ID__c` | Text | 255 | Yes ✓ | Yes ✓ | Yes ✓ | **Primary identifier for upserts** - 4-digit course code used across all university systems |
| CMS ID | `CMS_ID__c` | Number | 18,0 | No | No | No | Internal CMS database ID for debugging and support |
| Course Name | `Name` | Text | 255 | Yes ✓ | No | No | Standard Salesforce Name field - course title |

### Course Details Fields

| Field Label | API Name | Type | Length | Required | Description |
|------------|----------|------|--------|----------|-------------|
| Award | `Award__c` | Text | 255 | No | e.g., "Bachelor of Science - BSc (Hons)", "Master of Arts - MA" |
| Course Type | `Course_Type__c` | Text | 255 | No | Undergraduate, Postgraduate Taught, Postgraduate Research, Foundation |
| Study Mode | `Study_Mode__c` | Text | 255 | No | Full-time, Part-time, Online, Distance Learning |
| Location | `Location__c` | Text | 255 | No | Campus location (Plymouth, Partner College, etc.) |
| Duration | `Duration__c` | Text | 255 | No | e.g., "3 years", "12-24 months", "1-3 years" |
| UCAS Code | `UCAS_Code__c` | Text | 255 | No | UCAS course code for undergraduate courses |
| School Name | `School_Name__c` | Text | 255 | No | Academic school or faculty name |
| Overview | `Overview__c` | Long Text Area | 32000 | No | Course description and summary |
| Start Date | `Start_Date__c` | Text | 255 | No | When the course starts (e.g., "September 2026") |
| Permalink | `Permalink__c` | Text | 255 | No | URL path component (slug) |

### URL and Status Fields

| Field Label | API Name | Type | Length | Required | Description |
|------------|----------|------|--------|----------|-------------|
| Course URL | `Course_URL__c` | URL | 255 | No | Full public URL to the course page |
| Published At | `Published_At__c` | DateTime | - | No | When the course was published in the CMS |
| Status | `Status__c` | Text | 255 | No | Always "Active" (only published courses are synced) |
| Last Synced | `Last_Synced__c` | DateTime | - | No | Timestamp of last sync from CMS |

## Field Configuration Notes

### External_ID__c - Critical Configuration

**This field MUST be configured as follows:**

1. Mark as **External ID**: ✓ (enables upsert operations)
2. Mark as **Unique**: ✓ (prevents duplicate courses)
3. Mark as **Case Sensitive**: Recommended
4. **Field-Level Security:** Read/Write for API user

**Why this matters:**
- The CMS uses this field to determine if a course exists (update) or needs to be created (insert)
- This is the same 4-digit code used by Student Records, Finance, and other university systems
- Example values: "0123", "4567", "G400"

### Text Fields vs Picklists

**All fields use Text type, NOT Picklists.**

**Rationale:**
- The CMS is the **source of truth** for course data
- Using Text fields prevents sync failures when new values are added to the CMS
- Salesforce admins don't need to maintain picklist values
- No dependency on CMS changes

**If you need picklist-like functionality in Salesforce:**
- Use formula fields to categorize values
- Create custom list views with filters
- Use Salesforce reports with grouping

### Overview__c - Long Text Area

**Configuration:**
- Type: Long Text Area
- Length: 32,000 characters
- Visible Lines: 3-5 (optional)

**Purpose:** Course descriptions can be lengthy and include formatted text.

### Course_URL__c - URL Type

**Configuration:**
- Type: URL
- Length: 255 characters

**Format:** `https://www.plymouth.ac.uk/courses/{undergraduate|postgraduate}/{permalink}`

**Purpose:** Provides direct link to the course page on the public website.

## API Operations

### Upsert Operation

The CMS uses the Salesforce REST API `upsert` operation to create or update course records.

**Operation Details:**
- **Method:** `PATCH`
- **Endpoint:** `/services/data/vXX.X/sobjects/Course__c/External_ID__c/{external_id}`
- **External ID Field:** `External_ID__c`
- **Matching Logic:** If a record with the given `External_ID__c` exists, it's updated; otherwise, a new record is created

### Expected Volume

- **Initial Sync:** ~800 courses (one-time)
- **Daily Updates:** ~10-50 courses (estimated)
- **Processing Time:** ~7 minutes for initial sync (0.5 second delay between each course)
- **API Calls:** 1 call per course (upsert operation)

### Rate Limiting

The CMS implements rate limiting to prevent overwhelming the Salesforce API:

- **Sequential Processing:** Courses are synced one at a time, not in parallel
- **Delay Between Syncs:** 0.5 seconds (configurable via `SALESFORCE_SYNC_DELAY`)
- **Scheduled Sync:** Runs during off-peak hours (typically overnight)

### Error Handling

**CMS Behavior:**
- Failed syncs are tracked in the CMS database
- Admin interface shows failures for manual retry
- No automatic retries - requires manual intervention
- All errors are logged with course identifiers

**Common Error Scenarios:**
- Invalid field values (exceeds max length)
- Missing required fields
- API authentication failures
- Network timeouts
- Salesforce API limits exceeded

## Authentication

The CMS authenticates using OAuth 2.0 Username-Password flow.

**Required Credentials:**
- Username
- Password
- Security Token
- Client ID (Connected App)
- Client Secret (Connected App)
- Host (e.g., `login.salesforce.com` or custom domain)
- API Version (e.g., `v60.0`)

**Connected App Requirements:**
- OAuth Scopes: `api`, `refresh_token`
- IP Relaxation: Relax IP restrictions (or whitelist CMS server IPs)
- Permitted Users: All users may self-authorize (or specific API user)

## Field-Level Security

The API user must have **Read/Write** access to all fields on the `Course__c` object.

**Recommended Setup:**
1. Create a dedicated API integration user
2. Create a permission set with Read/Write access to `Course__c` and all fields
3. Assign the permission set to the API user
4. Use this user's credentials for CMS integration

## Sample Payload

### Example Course Record

```json
{
  "External_ID__c": "0123",
  "CMS_ID__c": 42,
  "Name": "Computer Science",
  "Award__c": "Bachelor of Science - BSc (Hons)",
  "Course_Type__c": "Undergraduate",
  "Study_Mode__c": "Full-time",
  "Location__c": "Plymouth",
  "Duration__c": "3 years",
  "UCAS_Code__c": "G400",
  "School_Name__c": "School of Engineering, Computing and Mathematics",
  "Overview__c": "Develop skills in software engineering, algorithms, artificial intelligence, and more. This course provides a solid foundation in computer science theory and practical programming.",
  "Start_Date__c": "September 2026",
  "Permalink__c": "computer-science-bsc-hons",
  "Course_URL__c": "https://www.plymouth.ac.uk/courses/undergraduate/computer-science-bsc-hons",
  "Published_At__c": "2026-01-15T10:30:00Z",
  "Status__c": "Active",
  "Last_Synced__c": "2026-02-05T14:25:00Z"
}
```

### Field Value Formats

- **Dates:** ISO 8601 format: `YYYY-MM-DDTHH:MM:SSZ`
- **Numbers:** Integer format (no decimals for `CMS_ID__c`)
- **Text:** Plain text (no HTML or markdown)
- **URLs:** Full URL including protocol: `https://...`

## Implementation Checklist

### Phase 1: Object Creation

- [ ] Create custom object `Course__c`
- [ ] Create all required fields with correct types and lengths
- [ ] Mark `External_ID__c` as **External ID** and **Unique**
- [ ] Set field-level security for API user

### Phase 2: Access Configuration

- [ ] Create Connected App for API integration
- [ ] Create dedicated API integration user
- [ ] Create permission set with `Course__c` access
- [ ] Assign permission set to API user
- [ ] Provide CMS team with API credentials

### Phase 3: Testing

- [ ] Test upsert with sample data in sandbox
- [ ] Verify External ID matching works correctly
- [ ] Test update scenario (upsert existing record)
- [ ] Test create scenario (upsert new record)
- [ ] Verify field truncation doesn't cause issues
- [ ] Check field-level security works as expected

### Phase 4: Page Layouts

- [ ] Create page layout for `Course__c` object
- [ ] Add all fields to layout in logical sections
- [ ] Make `External_ID__c` and `CMS_ID__c` read-only on layout
- [ ] Configure related lists as needed
- [ ] Assign page layout to appropriate profiles

### Phase 5: Reports and Dashboards

- [ ] Create folder for course reports
- [ ] Create list view: All Active Courses
- [ ] Create list view: Recently Synced Courses
- [ ] Create report: Courses by School
- [ ] Create report: Courses by Type

## Troubleshooting

### Upsert Creates Duplicate Records

**Cause:** `External_ID__c` not properly configured as External ID or not Unique

**Solution:**
1. Navigate to Setup → Object Manager → Course__c → Fields & Relationships
2. Click on `External_ID__c`
3. Click "Edit"
4. Check "External ID" checkbox
5. Check "Unique" checkbox
6. Save

### CMS Sync Fails with "Invalid Field" Error

**Cause:** Field length exceeded or field doesn't exist

**Solution:**
1. Check field exists in Salesforce with correct API name
2. Verify field length matches specification (255 for most, 32000 for Overview)
3. Check CMS logs for actual field name causing error

### CMS Can't Authenticate

**Cause:** Invalid credentials or Connected App configuration

**Solution:**
1. Verify Username, Password, and Security Token are correct
2. Check Connected App is deployed and enabled
3. Verify IP restrictions aren't blocking CMS server
4. Ensure API user has proper permissions

## Support Contact

**For Salesforce Configuration Questions:**
- Contact: Salesforce Admin Team
- Email: [salesforce-admins@plymouth.ac.uk]

**For CMS Integration Questions:**
- Contact: Web Development Team
- Email: [web-dev@plymouth.ac.uk]

## Appendix: Field Mapping Reference

| CMS Field | Salesforce Field | Notes |
|-----------|-----------------|-------|
| `course.external_id` | `External_ID__c` | **Primary identifier** |
| `course.id` | `CMS_ID__c` | Database primary key |
| `course.name` | `Name` | Course title |
| `course.award` | `Award__c` | Degree award type |
| `course.course_type` | `Course_Type__c` | UG/PGT/PGR/Foundation |
| `course.study_mode` | `Study_Mode__c` | Full-time/Part-time |
| `course.location` | `Location__c` | Campus location |
| `course.duration` | `Duration__c` | Course length |
| `course.ucas_course_code` | `UCAS_Code__c` | UCAS identifier |
| `course.school.name` | `School_Name__c` | Academic school |
| `course.published_version.overview` | `Overview__c` | Description |
| `course.start_date_text` | `Start_Date__c` | Start date text |
| `course.permalink` | `Permalink__c` | URL slug |
| `course.course_public_url` | `Course_URL__c` | Full URL |
| `course.published_version.published_at` | `Published_At__c` | Publish timestamp |
| "Active" (constant) | `Status__c` | Only published synced |
| `Time.current` | `Last_Synced__c` | Sync timestamp |
