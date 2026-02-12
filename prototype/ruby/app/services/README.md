# UoP DOM 2026 Services

This directory contains the core business logic services for the Digital Offer Making application.

## Services Overview

### SalesforceService
Simulates Salesforce/CRM operations. Ported from `MockSalesforce.js`.

**Methods:**
- `check_applicant(student_id)` - Lookup existing student by ID or email
- `search_by_ucas_id(ucas_id)` - Find applicant by 10-digit UCAS Personal ID
- `create_clearing_enquiry(details)` - Create clearing enquiry record
- `make_decision(course_code, tariff_points)` - Complete decision engine with routing logic

**Example Usage:**
```ruby
# Check if applicant exists
result = SalesforceService.check_applicant('2026001')
# => { status: :found, data: <Applicant>, current_status: 'U/F', ... }

# Search by UCAS ID
result = SalesforceService.search_by_ucas_id('1234567890')
# => { status: :found, data: <Applicant>, source: 'advance_registration' }

# Make admission decision
result = SalesforceService.make_decision('V100', 110)
# => { outcome: 'VERBAL_OFFER_MADE', reason: '...', course_code: 'V100', ... }

# Create enquiry
result = SalesforceService.create_clearing_enquiry(
  applicant_id: 1,
  course_id: 1,
  tariff_input: 110,
  outcome: 'VERBAL_OFFER_MADE'
)
# => { status: :created, enquiry_id: 'CLR-123456', ... }
```

### OfferCalculatorService
Handles tariff comparison and offer calculation logic. Ported from `MockSalesforce.js` decision logic.

**Methods:**
- `calculate_outcome(course, student_tariff)` - Compare tariff and determine outcome
- `check_upsell(course, student_tariff)` - Check if foundation applicant qualifies for full degree

**Example Usage:**
```ruby
course = Course.find_by(code: 'N104')
result = OfferCalculatorService.calculate_outcome(course, 92)
# => { outcome: 'NON_VERBAL_OFFER', reason: 'Near miss...', tariff_gap: 4 }

# Check for upsell opportunity
foundation = Course.find_by(code: 'C801')
upsell = OfferCalculatorService.check_upsell(foundation, 120)
# => <Course: BSc Psychology>
```

## Decision Outcomes

The services implement the following decision logic:

### Verbal Offer Scenarios
- **VERBAL_OFFER_MADE** - Student meets tariff for GREEN script course
- **NON_VERBAL_OFFER** - Near miss (within 8 points), referred to Admissions Tutor
- **REJECT** - Tariff not met with gap > 8 points

### Special Route Scenarios
- **INTERVIEW_NEEDED** - RED script (health courses, e.g., Nursing)
- **PORTFOLIO_NEEDED** - BLUE script (arts courses, e.g., Fine Art)
- **UPSELL_OPPORTUNITY** - Foundation applicant qualifies for full degree
- **COURSE_CLOSED** - Course not currently accepting applications
- **REFER_ADMISSIONS** - No tariff data or special handling required

## Script Types

| Type | Route | Example Courses | Verbal Offer? |
|------|-------|----------------|---------------|
| GREEN | VERBAL_OFFER | History, Psychology, Business | ✅ Yes |
| RED | INTERVIEW | Adult Nursing, Mental Health Nursing | ❌ No |
| BLUE | PORTFOLIO | Fine Art, Illustration | ❌ No |
| REFER | REFER | Medicine, Pharmacy (partner institution) | ❌ No |

## Testing Services

Run the test suite:

```bash
bin/rails runner "$(cat test_services.rb)"
```

Or test individual methods:

```ruby
# In Rails console (bin/rails console)
result = SalesforceService.make_decision('V100', 110)
puts result.inspect
```

## Data Sources

Services use data from:
- `db/seeds.rb` - Course and applicant test data
- React app prototype files (source of truth):
  - `Projects/Digital Offer Making/prototypes/app/src/data/Lowest_Tariff_Link.json`
  - `Projects/Digital Offer Making/prototypes/app/src/data/Scenarios.js`
  - `Projects/Digital Offer Making/prototypes/app/src/services/CourseData.js`
  - `Projects/Digital Offer Making/prototypes/app/src/services/MockSalesforce.js`
