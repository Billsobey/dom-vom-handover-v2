# Salesforce Course Sync - Amendments for DOM/VOM (Option-aware)

> Alignment note (updated 2026-02-12):
> This document is now aligned to:
> `Daily tracker/2026-02-12 - Thursday/Tasks/DOM_VOM_Data_Model_Options_for_TIS_2026-02-12.md`
>
> It treats **Option 2 (Hybrid controlled rollout)** as the default target,
> with **Option 1 (Salesforce-heavy runtime)** documented as an explicit variant.

---

## Purpose

Define what must exist beyond the base `SALESFORCE_COURSE_SYNC_API_SPEC.md` so DOM/VOM can integrate safely with Salesforce for Clearing 2026.

This document answers:
1. What is always required (regardless of option)?
2. What is only required if Salesforce is used as the runtime decision source?

---

## What changed from the previous version

Previously, this file implied Salesforce should provide almost everything needed at runtime.

Now:
- Default assumption is **CMS-led decisioning/runtime** (Option 2).
- Salesforce remains **CRM/audit/reporting system of record**.
- Salesforce-heavy runtime fields remain valid, but are optional unless Option 1 is chosen.

---

## Delivery modes

| Mode | Description | Recommendation |
| --- | --- | --- |
| Option 2 (default) | CMS is primary runtime source for eligibility/routing; app writes outcomes to Salesforce | Use for 2026 delivery |
| Option 1 (variant) | Salesforce provides full runtime decision fields and acts as primary runtime source | Use only if capacity/timeline allow |

---

## P0 contract required in all options

These are the minimum non-negotiables.

## 1) Course identity contract

Salesforce must hold course records that can be matched by stable key.

Required fields:
- `External_ID__c` (unique external id; maps to course code used by app)
- `Name`

Recommended:
- `Clearing_Status__c` (`Open`, `Closed`, `Waitlist`) or `Open__c` (boolean)

## 2) Applicant lookup contract

Salesforce lookup must support:
- student number (or equivalent institutional ID)
- UCAS personal ID
- email fallback

Minimum returned fields for DOM/VOM handoff:
- `student_id`
- `ucas_id`
- `full_name`
- `email`
- `phone`
- `date_of_birth`
- `residency`
- `current_status`
- `prior_interest` (course code)
- `alert_reason`
- `source`

## 3) Enquiry and decision write contract

DOM/VOM app must be able to write:
- clearing enquiry record (unique enquiry id, applicant, course, tariff input, outcome, email sent flag)
- decision log record (course, tariff input, outcome, reason, optional applicant)

Recommended custom objects:
- `Clearing_Enquiry__c` with unique `Enquiry_ID__c`
- `Decision_Log__c`

---

## Fields required only for Option 1 (Salesforce-heavy runtime)

If Salesforce is expected to directly power runtime decisioning (instead of CMS):

## Course decision fields
- `Tariff_Points__c`
- `GCSE_Requirements__c`
- `Entry_Requirements__c`
- `Script_Type__c` (`GREEN`, `BLUE`, `RED`, `REFER`)
- `Route_Type__c` (`VERBAL_OFFER`, `INTERVIEW`, `PORTFOLIO`, `REFER`)
- `Verbal_Offer_Allowed__c`
- `Academic_Call_Required__c`
- `Deferrals_Accepted__c`
- `Is_Foundation__c`

## Cross-sell model

Preferred: lookup relationships on `Course__c`:
- `Cross_Sell_1__c`
- `Cross_Sell_2__c`
- `Cross_Sell_3__c`

If consumed by app API, return a normalized array:
```json
[
  { "code": "C801", "name": "BSc ... Foundation", "tariff_points": 64 }
]
```

---

## Data ownership model (Option 2 default)

| Capability | Primary owner | Notes |
| --- | --- | --- |
| Course structure and eligibility logic inputs (tariff/routing/cross-sell policy inputs) | CMS (+ business owners) | Runtime decisioning remains CMS-led |
| CRM identity/state for applicants and existing lifecycle status | Salesforce | Authoritative for call-handler and reporting context |
| DOM/VOM operational outcomes and audit trail | DOM/VOM app writing into Salesforce | Ensures reporting and traceability in CRM |
| SITS/UNIT-e upstream canonical course facts | SITS/UNIT-e | Fed into CMS and then mirrored where needed |

---

## API shape guidance

To avoid hard-coding Salesforce internals across the web app, expose an app-friendly contract (via middleware or integration layer), for example:

```json
{
  "code": "V100",
  "name": "BA (Hons) History",
  "open": true
}
```

Then add runtime decision fields only if Option 1 is selected.

---

## Priority plan

| Priority | Scope |
| --- | --- |
| P0 | Identity matching, applicant lookup, enquiry/decision write API, stable course key |
| P1 | Operational convenience fields for scripts/reporting (`GCSE`, `entry text`, deferral flags, etc.) |
| P2 | Full Salesforce runtime decision field model (only if moving to Option 1) |

---

## Open decisions to lock

1. Confirm Option 2 as baseline for 2026 delivery.
2. Decide whether `Waitlist` must be distinct from `Closed` in web flow.
3. Confirm canonical applicant object and key fields in Salesforce.
4. Confirm whether cross-sell is maintained in CMS, Salesforce, or synchronized both ways.
5. Confirm promotion/sign-off path from sandbox to production for DOM/VOM-related objects.

---

## Reference paths

- Decision framing:
  - `Daily tracker/2026-02-12 - Thursday/Tasks/DOM_VOM_Data_Model_Options_for_TIS_2026-02-12.md`
- Rails implementation references:
  - `uop-dom-2026/db/schema.rb`
  - `uop-dom-2026/app/services/salesforce_service.rb`
  - `uop-dom-2026/app/services/offer_calculator_service.rb`
  - `uop-dom-2026/app/controllers/api/decisions_controller.rb`
  - `uop-dom-2026/app/controllers/api/enquiries_controller.rb`
- React prototype references:
  - `Projects/Digital Offer Making/prototypes/app/src/services/CourseData.js`
  - `Projects/Digital Offer Making/prototypes/app/src/services/MockSalesforce.js`
