# Controllers Implementation Summary

## Overview

This document summarizes the complete controller implementation for the UoP DOM 2026 clearing application.

## Controllers Implemented

### 1. ApplicationController

**Purpose:** Base controller providing common functionality

**Features:**
- View mode helpers (DOM/VOM toggle)
- Session management helpers
- Error handling for RecordNotFound and RecordInvalid
- Browser compatibility checks

**Key Methods:**
- `view_mode`, `dom_mode?`, `vom_mode?` - View mode detection
- `reset_clearing_session` - Clear all clearing flow data
- `record_not_found`, `record_invalid` - Error handlers

### 2. ClearingController

**Purpose:** Main state machine for clearing application flow

**State Machine (9 Actions):**

1. **start** - Initialize session, render welcome page
   - Resets all session data
   - Sets clearing_step to 'start'

2. **triage_residency** - Handle UK/INTL selection
   - Stores residency status
   - Redirects INTL students to exit page (CH-NAV-02)
   - Continues UK students to main triage

3. **triage_main** - Handle 6 main menu options
   - apply → level_select
   - status → status_check
   - withdraw → withdrawal_info page
   - change_course → change_course_info page
   - accommodation → accommodation_info page
   - defer → deferral_info page

4. **level_select** - Handle UG/PG selection
   - Stores academic level
   - Redirects PG students to exit page (CH-NAV-03)
   - Continues UG students to course selection

5. **course_select** - Load courses, handle selection
   - Loads all open courses
   - Validates course selection
   - Checks for pharmacy exclusion (CH-NAV-06)
   - Checks for medicine/dental exclusion (CH-NAV-07)
   - Stores course code and name

6. **grade_input** - Handle tariff input
   - Validates tariff (0-168 range)
   - Stores tariff points
   - Redirects to result

7. **result** - Display outcome
   - Calls SalesforceService.make_decision
   - Logs decision to DecisionLog
   - Stores result in session
   - Renders offer card based on outcome

8. **ucas_lookup** - Handle UCAS ID search
   - Validates UCAS ID format (10 digits)
   - Searches for existing applicant
   - Pre-fills form data if found
   - Redirects to offer completion

9. **offer_complete** - Create enquiry
   - Displays pre-filled or blank form
   - Creates or finds applicant
   - Calls SalesforceService.create_clearing_enquiry
   - Shows confirmation with enquiry ID
   - Clears session after success

**Session Data Structure:**
```ruby
session[:clearing_step]     # Current step in flow
session[:form_data]         # User input data
  [:residency]              # UK or INTL
  [:level]                  # UG or PG
  [:course_code]            # UCAS course code
  [:course_name]            # Course name
  [:tariff_points]          # Tariff points
  [:ucas_id]                # UCAS Personal ID
  [:applicant_id]           # Applicant record ID
  [:full_name]              # Applicant name
  [:email]                  # Applicant email
  [:phone]                  # Applicant phone
  [:pre_filled]             # Boolean: data pre-filled?
session[:result]            # Decision outcome
```

### 3. StatusCheckController

**Purpose:** Applicant status lookup

**Actions:**

1. **index** - Display ID lookup form

2. **show** - Display application status
   - Calls SalesforceService.check_applicant
   - Determines appropriate script type (GREEN/RED/BLUE/REFER)
   - Displays status information

### 4. CoursesController

**Purpose:** Course information API

**Actions:**

1. **index** - List all open courses
   - Queries Course.where(open: true)
   - Supports HTML and JSON formats
   - Orders by name

2. **show** - Display single course
   - Finds course by code (case-insensitive)
   - Supports HTML and JSON formats
   - Returns 404 if not found

**JSON Response Format:**
```json
{
  "code": "V100",
  "name": "BA (Hons) History",
  "tariff_points": 104,
  "open": true,
  "is_foundation": false,
  "gcse_requirements": "Grade 4/C in English and Maths",
  "script_type": "GREEN",
  "route_type": "VERBAL_OFFER",
  "academic_call_required": false,
  "cross_sell_options": [],
  "deferrals_accepted": true,
  "verbal_offer_allowed": true
}
```

### 5. Api::DecisionsController

**Purpose:** Decision calculation API endpoint

**Actions:**

1. **create** - Calculate eligibility
   - Validates course_code and tariff_points
   - Calls SalesforceService.make_decision
   - Logs decision to DecisionLog
   - Returns formatted JSON response
   - Handles errors gracefully

**Request Format:**
```json
{
  "course_code": "V100",
  "tariff_points": 120
}
```

**Response Format:**
```json
{
  "outcome": "VERBAL_OFFER_MADE",
  "reason": "Tariff met. Eligible for verbal offer.",
  "course_code": "V100",
  "course_name": "BA (Hons) History",
  "is_open": true,
  "gcse_requirements": "Grade 4/C in English and Maths",
  "script_type": "GREEN",
  "route_type": "VERBAL_OFFER",
  "academic_call_required": false,
  "cross_sell_options": [],
  "tariff_gap": null,
  "next_step": "ucas_lookup"
}
```

**Validations:**
- course_code: required
- tariff_points: required, 0-168 range

### 6. Api::EnquiriesController

**Purpose:** Enquiry creation API endpoint

**Actions:**

1. **create** - Create clearing enquiry
   - Validates required parameters
   - Finds or creates applicant
   - Validates course exists
   - Calls SalesforceService.create_clearing_enquiry
   - Returns confirmation with enquiry ID
   - Handles errors gracefully

**Request Format:**
```json
{
  "full_name": "John Smith",
  "email": "john.smith@example.com",
  "phone": "07700900000",
  "ucas_id": "1234567890",
  "course_code": "V100",
  "tariff_points": 120,
  "residency": "UK",
  "outcome": "VERBAL_OFFER_MADE"
}
```

**Response Format:**
```json
{
  "success": true,
  "enquiry_id": "CLR-123456",
  "message": "Your application has been submitted successfully",
  "email_sent": true,
  "applicant": {
    "id": 1,
    "full_name": "John Smith",
    "email": "john.smith@example.com"
  },
  "course": {
    "code": "V100",
    "name": "BA (Hons) History"
  }
}
```

**Validations:**
- full_name: required
- email: required, valid format
- course_code: required, must exist

## Error Handling

All controllers implement comprehensive error handling:

1. **Validation Errors**
   - Invalid inputs return appropriate error messages
   - HTTP 422 (Unprocessable Entity) for validation failures

2. **Not Found Errors**
   - Missing records return 404 with user-friendly messages
   - Redirects to appropriate fallback pages

3. **Server Errors**
   - Unexpected errors logged with full details
   - HTTP 500 with generic error message
   - No sensitive information exposed

4. **Session Expiry**
   - Missing session data redirects to start
   - User-friendly "session expired" message

## Security Considerations

1. **CSRF Protection**
   - Enabled for all HTML controllers
   - Disabled for API endpoints (standard practice)
   - See SECURITY_NOTES.md for details

2. **Strong Parameters**
   - All user input filtered through permit
   - Prevents mass assignment vulnerabilities

3. **Input Validation**
   - Tariff points: 0-168 range
   - UCAS ID: 10 digits format
   - Email: valid format via model validation

4. **SQL Injection Protection**
   - ActiveRecord parameterized queries
   - No raw SQL in controllers

## Testing Notes

All controllers have been verified to:
- Load without syntax errors
- Integrate with models and services
- Handle valid inputs correctly
- Handle invalid inputs gracefully
- Maintain proper session state

## Future Enhancements

Consider adding:
1. Rate limiting for API endpoints
2. API key authentication
3. Comprehensive controller tests
4. Request logging and analytics
5. Internationalization (i18n)
6. Caching for course listings

## Related Files

- Models: `app/models/`
- Services: `app/services/`
- Views: `app/views/clearing/`, `app/views/status_check/`, `app/views/courses/`
- Routes: `config/routes.rb`
- Database: `db/schema.rb`
