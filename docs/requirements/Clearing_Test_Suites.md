# Clearing Test Suites (Handover v2)

Version date: 2026-03-25  
Primary legacy source: `docs/reference-imports/Clearing_Script_2025.md`  
Latest implementation baseline: `uop-dom-2026` (mirrored snapshot in `Projects/dom-vom-handover/prototype/ruby/`)  
Third-suite secondary source: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

Priority legend: **Must** = critical requirement, **Should** = important but not blocking, **Could** = optional enhancement.

ID continuity rule:
- Existing IDs are retained wherever possible.
- New coverage continues the same schema families: `CH-UT-*`, `CH-OUT-*`, `CH-REQ-*`, `CH-REV-*`.
- This allows historic mapping files and reports to remain valid while expanding for the latest Rails flow.

Source portability note:
- `docs/reference-imports/*` paths are bundled in this handover package.
- `Daily tracker/*` references are provenance links and may not be present in downstream repos.

---

## Suite 1 — User Types Coverage (Inbound Call Handling)

Purpose: Ensure every caller type described in the 2025 clearing script is accommodated with a defined route, script, or transfer path.

### CH-UT-01 Confirmation callers are routed to confirmation flow and no Salesforce record is created
- **Given** a caller indicates “confirmation”
- **When** the handler starts the core script
- **Then** the flow routes to confirmation (page 2) before further details
- **And** the flow explicitly avoids creating a Salesforce record
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-02 Clearing callers are routed to clearing flow
- **Given** a caller indicates “clearing”
- **When** the handler starts the core script
- **Then** the flow routes to clearing (page 6)
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-03 Withdrawal / deferring / self-release callers are routed to release/withdrawal flow
- **Given** a caller indicates withdrawal/deferring/self-release
- **When** the handler starts the core script
- **Then** the flow routes to release/withdrawal (page 11)
- **And** no Salesforce actions are taken
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-04 Changing courses within UoP are routed to Admissions
- **Given** a caller wants to change courses within UoP
- **Then** the handler checks course open/meets requirements
- **And** transfers straight to Admissions
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-05 Postgraduate callers are routed to Admissions
- **Given** a caller indicates postgraduate (MSc/MA/PGCE)
- **Then** the handler transfers to Admissions
- **And** the flow does not request UCAS Personal ID
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-06 Medicine/Dentistry/Diagnostic Radiography/Clinical Physiology/Dental Therapy and Hygiene callers are not processed
- **Given** a caller indicates one of the excluded subjects
- **Then** the handler transfers as per pack and does not process the call
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-07 Pharmacy clearing callers are routed to University of Bath
- **Given** a caller wants Pharmacy via Clearing
- **Then** the handler transfers as per pack
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-08 International callers are transferred to Admissions
- **Given** a caller is an international student
- **When** a confirmation or clearing flow is reached
- **Then** the call is warm transferred to Admissions
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-09 Applicants without Salesforce record are handled as Clearing interest
- **Given** a confirmation caller with no Salesforce record
- **Then** the handler verifies they intended to call Plymouth
- **And** if interested, treats as Clearing (page 6)
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-10 Applicants with UCAS self-release intent are guided to UCAS Hub
- **Given** a caller wants to self-release into clearing
- **Then** the handler provides UCAS Hub steps and UCAS contact
- **And** ends the call without Salesforce actions
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-11 Applicants with special requirements (DBS/Fit2Teach/Occupational Health/references)
- **Given** a confirmation caller indicates additional conditions
- **Then** the flow provides the mandatory completion message
- **And** transfers to Admissions if documents already sent or not received
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-12 Accommodation requests are captured for call back
- **Given** a clearing caller requests accommodation information
- **Then** the handler selects accommodation callback in Salesforce
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-UT-13 Accommodation callers are routed to an accommodation flow (MVP warm transfer)
- **Given** a caller requests accommodation support
- **When** the handler triages the call
- **Then** the flow routes to an accommodation information/warm-transfer step
- **And** approved accommodation contact details are provided
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-05 - Thursday/Tasks/DOM_VOM_Improvements_Ruth_Bennett.md`

### CH-UT-14 Deferral callers are routed to a deferral flow
- **Given** a caller requests a deferral
- **When** the handler triages the call
- **Then** the flow routes to a deferral information/warm-transfer step
- **And** no tariff calculation is performed in the digital flow
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-05 - Thursday/Meeting Notes/1 1 TF BS/context.md`

---

## Suite 2 — Outcome Coverage (All Potential Script Outcomes)

Purpose: Ensure any invented flow covers every outcome state and action defined in the 2025 script.

### CH-OUT-01 Conditional Firm (C/F) — applicant met conditions
- **Given** caller confirms conditions met
- **And** no other conditions exist
- **Then** handler interprets status or transfers to Admissions if unclear
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-02 Conditional Firm (C/F) — applicant has outstanding conditions
- **Given** caller has not met conditions or outstanding results
- **Then** handler provides UCAS results guidance and conditional messaging
- **And** transfers to Admissions if documents missing or already sent
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-03 Conditional Insurance (C/I)
- **Given** caller is C/I with another firm as C/F
- **Then** guidance is to contact firm choice institution
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-04 Unconditional Insurance (U/I) with firm elsewhere
- **Given** caller is U/I at Plymouth but firm elsewhere
- **Then** guidance is to contact firm if still conditional
- **And** if they want Plymouth, instruct self-release and create clearing enquiry
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-05 Blank/Firm or Blank/Insurance (_/F or _/I)
- **Given** decision or reply is blank
- **Then** advise check UCAS Hub; decision pending
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-06 Unconditional/Blank (U/_) or Conditional/Blank (C/_)
- **Given** alternative offer made
- **Then** advise 5-day acceptance window via UCAS Hub
- **And** if direct application not confirmed, advise email Admissions
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-07 Blank/Blank (_/_)
- **Given** clearing application received but undecided
- **Then** advise check UCAS Hub for updates
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-08 Rejected with alert (R with alert)
- **Given** Salesforce alert indicates rejection reason
- **Then** explain if comfortable or ask staff for support
- **And** do not transfer to Admissions
- **And** provide admissions email for feedback
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-09 Withdrawn or Declined (W/D)
- **Given** UCAS status indicates withdrawal/decline
- **Then** allow reapply via UCAS and treat as Clearing call
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-10 Successful place confirmation outcomes
- **Given** status is one of: U/F, U/I, C/I, recent R with alert, _/_, C/D, U/D, R (no alert), W
- **Then** provide “Successful Place Confirmation” script
- **And** handle transfer to Admissions if status interpretation is unclear
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-11 Clearing decision — vacancies & meets requirements
- **Given** vacancies exist and requirements are met
- **Then** collect identifiers and proceed to Offer Process
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-12 Clearing decision — near miss, no verbal offer
- **Given** near miss but vacancies exist
- **Then** create record and use non-verbal offer flow
- **And** transfer to Admissions as per tariff guidance
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-13 Clearing decision — does not meet, cross sell
- **Given** requirements not met but alternative available
- **Then** offer alternative course and proceed if interested
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-14 Clearing decision — no courses available or not interested
- **Given** no vacancies on any suitable course
- **Then** advise partner colleges or deferral option
- **And** if deferral, create clearing enquiry without verbal offer
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-15 Non-verbal offer flow
- **Given** non-verbal offer path
- **Then** warm transfer to interviews team
- **And** set Clearing Referral field appropriately
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-16 Verbal offer with conditions
- **Given** verbal offer with conditions path
- **Then** instruct to apply via UCAS Hub and tick VOM in Salesforce
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-17 Verbal offer (no conditions)
- **Given** verbal offer path
- **Then** instruct to apply via UCAS Hub and tick VOM in Salesforce
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-18 Academic referral requirement
- **Given** Lowest Tariff spreadsheet indicates academic call
- **Then** transfer or trigger academic callback per script
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-19 Accommodation call back optionality
- **Given** caller requests accommodation information
- **Then** select accommodation callback
- **Else** do not select
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-20 Salesforce record handling
- **Given** existing clearing enquiry exists
- **Then** update it
- **Else** create new clearing enquiry and save
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-21 Status scripts render alert reasons (R with alert)
- **Given** a confirmation caller has status “R with alert”
- **And** a Salesforce alert reason is present
- **When** the handler views the confirmation script
- **Then** the script includes the alert reason (placeholder is replaced)
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-05 - Thursday/Meeting Notes/1 1 TF BS/context.md`

### CH-OUT-22 Verbal offer scripts include institution and course codes
- **Given** a caller is eligible for a verbal offer
- **When** the verbal offer script is presented
- **Then** the script explicitly includes the Institution Code (P60)
- **And** the script includes the selected course code
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`

### CH-OUT-23 GCSE subject-specific requirements are displayed
- **Given** a course has GCSE requirements (e.g., "Grade C/4 in English and Maths")
- **When** the eligibility check is performed
- **Then** the GCSE requirements are displayed in the result/script
- **And** if requirements are not met, the caller is advised to refer to academic
- **Priority**: Should
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `docs/reference-imports/Lowest_Tariff_Link.json`

### CH-OUT-24 Cross-sell alternatives use lowest tariff data
- **Given** a caller does not meet tariff requirements for selected course
- **When** cross-sell options are presented
- **Then** the system uses "Cross sell option 1/2/3" fields from lowest tariff data
- **And** foundation year courses are prioritised where available
- **Priority**: Must
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `docs/reference-imports/Lowest_Tariff_Link.json`

### CH-OUT-25 Course availability status is visible
- **Given** a caller asks about a specific course
- **When** the eligibility check is performed
- **Then** the "Course open?" status is shown from lowest tariff data
- **And** if course is closed, the caller is routed to cross-sell flow
- **Priority**: Should
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `docs/reference-imports/Lowest_Tariff_Link.json`

### CH-OUT-26 Script type (GREEN/BLUE/RED) determines flow
- **Given** a course has a "Which script?" value in lowest tariff data
- **When** the eligibility check is performed
- **Then** GREEN routes to verbal offer, BLUE routes to portfolio/DBS check, RED routes to interview
- **Priority**: Must
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `docs/reference-imports/Lowest_Tariff_Link.json`

### CH-OUT-27 Up-sell from foundation to full course when eligible
- **Given** a caller applies for a foundation year course
- **And** the caller's tariff meets the requirements for the equivalent full course
- **When** the eligibility check is performed
- **Then** the system flags the up-sell opportunity
- **And** the handler is prompted to offer the full course instead
- **Priority**: Should
- **Sources**: Dale suggestion via Ruth Bennett meeting

### CH-OUT-28 Verbal offer messaging retains compliance disclaimers ("legal test")
- **Given** a caller is eligible for a verbal offer
- **When** the verbal offer is presented (DOM result and/or VOM script)
- **Then** the messaging states that courses can become full quickly during Clearing
- **And** the messaging states that no formal decision can be given until a UCAS application is received
- **And** the messaging states that in Clearing the caller can only apply for one course at a time via UCAS
- **And** the messaging states that without the UCAS application, the application will not progress beyond the call
- **Priority**: Must
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-29 Non-standard / no-tariff courses are routed to “Refer to Admissions”
- **Given** a course cannot be decisioned automatically (e.g. missing/unclear tariff requirements, non-standard qualifications, or "refer to admissions" logic)
- **When** the eligibility check is performed
- **Then** the outcome is “Refer to Admissions”
- **And** the result/script provides clear next steps (warm transfer or callback) and avoids issuing a verbal offer
- **Priority**: Should
- **Sources**: `docs/reference-imports/Lowest_Tariff_Link.json`, `docs/reference-imports/Clearing_Script_2025.md`

### CH-OUT-30 Outcome-specific VOM scripts exist (and inject dynamic fields)
- **Given** the eligibility check returns an outcome that requires handler dialogue (e.g. reject, portfolio, course closed, up-sell, refer)
- **When** the handler is in Agent View (VOM)
- **Then** the correct outcome script is shown
- **And** dynamic fields are injected into the script where applicable (course code, course name, cross-sell options, up-sell course)
- **Priority**: Should
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`, `docs/reference-imports/Lowest_Tariff_Link.json`

---

## Suite 3 — Open Questions, Wants, Needs, Requirements Coverage (Big Three Guide)

Purpose: Ensure flows and requirements capture all open questions, decisions, and needs identified for Clearing 2026.

### CH-REQ-01 Clearing tariff visibility strategy is defined
- **Given** the product scope for Clearing tariff visibility
- **Then** visibility level (high/medium/low) is explicitly decided
- **And** placement locations are specified
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-02 Eligibility messaging pattern is implemented
- **Given** tariff visibility is provided
- **Then** messaging includes tariff positioning, pathway interpretation, and enquiry invitation
- **And** no users are deterred pre-enquiry
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-03 Predicted vs achieved grades distinction is addressed
- **Given** grade entry in the form
- **Then** predicted vs achieved is captured or explicitly out of scope
- **And** downstream CRM behavior is defined
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-04 Year of entry delineation is supported
- **Given** fee/entry display in the CMS
- **Then** 2026/27 and 2027/28 data are supported concurrently
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-05 Eligibility check timing is defined
- **Given** eligibility check capability
- **Then** decision is made between pre-enquiry check vs integrated check
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-06 Enquiry form evolution timeline is defined
- **Given** the overall form evolution plan
- **Then** each phase (Jan–Apr, Apr–Jul, Jul–Results Day, Results Day–Oct) has explicit behavior
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-07 Advanced Registration definition resolved
- **Given** the role of Advanced Registration
- **Then** the decision is made: distinct product, time-based CRM delineation, or absorbed
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-08 Advance Reg incentives decision captured
- **Given** advance registration marketing
- **Then** incentives are defined (or documented as none) with rationale
- **Priority**: Should
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-09 Clearing language timing decision captured
- **Given** external messaging and UX
- **Then** the date/phase for “Clearing” language is defined
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-10 Progressive profiling and returning enquirer handling
- **Given** users who already exist in CRM
- **Then** return handling is defined (lookup or comms path)
- **And** updated-record comms are specified
- **Priority**: Should
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-11 Postgraduate handling is explicit
- **Given** enquiry form scope
- **Then** PG routing is defined (parallel form, triage, or always-open enquiry)
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-12 Triage logic is defined
- **Given** applicants with varying statuses
- **Then** “UCAS number with us?” logic is defined
- **And** complex applicants are routed to Admissions
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-13 Salesforce read requirements are scoped
- **Given** digital offer form requirements
- **Then** whether reading existing records is required is defined
- **And** DOM (Digital Offer Made) field requirement is captured
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-14 Post-submission UX is defined
- **Given** submission completion
- **Then** transactional confirmation email behavior is specified
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-15 Opt-in copy variation defined
- **Given** opt-in consent copy
- **Then** variation between general enquiry and Advanced Reg is defined
- **Priority**: Should
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-16 CRM trigger fields are corrected
- **Given** CRM journey triggers
- **Then** misuse of “How Heard” is addressed
- **And** a dedicated enquiry type field is defined
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-17 Health waitlist handling is defined
- **Given** health course waitlist
- **Then** waitlist storage is defined (enquirer vs enquiry)
- **And** achieved_grades field conflict is resolved
- **Priority**: Must
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-18 Course code and title are captured
- **Given** course selection data
- **Then** both code and title are passed to CRM
- **Priority**: Should
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-19 Field visibility issues are resolved or tracked
- **Given** field visibility gaps in pre-prod
- **Then** visibility resolution plan is documented and tracked
- **Priority**: Should
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-20 Dependencies and risks acknowledged in plan
- **Given** delivery planning
- **Then** dependencies and risks are explicit (SITS timeline, Salesforce Lightning readiness, training timeline, resourcing risks)
- **Priority**: Should
- **Sources**: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

### CH-REQ-21 Agent tariff “cheat sheet” supports in-call calculation
- **Given** a caller does not know their UCAS tariff points
- **When** the handler uses the in-app tariff helper
- **Then** the handler can calculate a total points figure from common qualifications (e.g. A-Levels, BTEC)
- **And** the total can be read back and used to proceed with eligibility checking
- **Priority**: Should
- **Sources**: `docs/reference-imports/Clearing_Script_2025.md`

---

## Suite 4 — Imports Coverage Review (Needs Review)

Purpose: Flag tests that require review or expansion based on other files in `docs/research/imports` (excluding `Advanced Reg 2.0.pdf`).

### CH-REV-01 Outbound/VOM follow-up flows are defined
- **Given** a VOM holder is scheduled for outbound contact
- **Then** outbound call scripts and prompts are available
- **And** SRA Team Actions, Action Outcome, and Action Notes are captured in Salesforce
- **And** shared spreadsheet outcomes are updated
- **Priority**: Must
- **Sources**: `docs/reference-imports/VOM_Outbound_Guide_2025.md`, `docs/reference-imports/VOM_Outbound_Reports_Guide_2025.md`

### CH-REV-02 Enquiry Support Plan action outcomes are captured
- **Given** an enquiry is being actioned
- **Then** Action Outcomes support: Meets All Requirements, Alternative Course, Missing Information Requested, Academically Unsuitable, Interview Needed
- **And** email triggers and merge text behavior are defined where required
- **Priority**: Must
- **Sources**: `docs/reference-imports/Enquiry_Support_Plan_2025.md`

### CH-REV-03 Academic scripts map to explicit outcomes
- **Given** an academic decision is reached
- **Then** the correct Salesforce action is enforced for Offer / Interview / Portfolio / Reject
- **And** associated email templates and referrals are triggered as required
- **Priority**: Must
- **Sources**: `docs/reference-imports/Academic_Scripts_1-4.md`

### CH-REV-04 Nursing/Midwifery interview handling matches specialist process
- **Given** a nursing or midwifery applicant meets criteria
- **Then** call handler sets referral to Interview Needed and does not transfer
- **And** interview team triage and post-interview VOM/Reject steps are represented
- **Priority**: Must
- **Sources**: `docs/reference-imports/Nursing_Interview_Process.md`

### CH-REV-05 Partner college / med / dent / therapy exceptions are enforced
- **Given** the course is partner college or excluded subject
- **Then** no Salesforce record is created
- **And** only approved contact details or cross-sell guidance is given
- **Priority**: Must
- **Sources**: `docs/reference-imports/Process_Clearing_Call.md`

### CH-REV-06 Borderline/near miss notes and referrals are enforced
- **Given** a borderline or unrecognised qualification
- **Then** the description field includes “Further admissions advice needed” plus initials and date/time
- **And** the correct clearing referral option is selected
- **Priority**: Must
- **Sources**: `docs/reference-imports/Process_Clearing_Call.md`, `docs/reference-imports/Salesforce_Reminders_2025.md`

### CH-REV-07 Salesforce operational rules are enforced
- **Given** a confirmation call
- **Then** exam results are not entered into Salesforce
- **Given** a clearing call
- **Then** lowest tariff is refreshed per call and verbal-offer instructions are respected
- **And** record formatting rules are followed (proper case, 4-digit year in DOB)
- **Priority**: Must
- **Sources**: `docs/reference-imports/Salesforce_Reminders_2025.md`

### CH-REV-08 Intermediary consent handling is enforced
- **Given** a caller is an intermediary
- **Then** explicit consent is recorded before sharing
- **And** the intermediary contact is created and linked to the enquiry
- **Priority**: Should
- **Sources**: `docs/reference-imports/CRM_Help_Guide_2024.md`

### CH-REV-09 Accommodation FAQ expectations are covered
- **Given** accommodation guidance is provided
- **Then** booking window, payment expectations, and cancellation route are accurate
- **Priority**: Should
- **Sources**: `docs/reference-imports/Accommodation_FAQs_2025.md`

### CH-REV-10 Course directory “selling points” can be surfaced
- **Given** a caller requests course details
- **Then** the system can surface course selling points from the directory
- **Priority**: Could
- **Sources**: `docs/reference-imports/Course_Directory_2025.md`

### CH-REV-11 Reporting and exports comply with data security rules
- **Given** a user exports report data
- **Then** storage is restricted to secure OneDrive
- **And** local copies are deleted and sharing is controlled
- **Priority**: Should
- **Sources**: `docs/reference-imports/Reporting_Guidance.md`, `docs/reference-imports/Admissions_Context_CRM_Report_Guide.md`, `docs/reference-imports/Reporting_Dashboards_SharePoint.md`

### CH-REV-12 Telephony and operational environment constraints are respected
- **Given** call handling workflows
- **Then** queue opt-in/out behavior is enforced
- **And** safety/continuity controls are documented where required
- **Priority**: Could
- **Sources**: `docs/reference-imports/Telephone_Training_2025.md`, `docs/reference-imports/Risk_Assessment_2025.md`, `docs/reference-imports/Seating_Plan_2025.md`

---

## Suite 5 — User Types Coverage Extension (Latest Rails Flow)

Purpose: Extend user-type coverage to include verification and no-vacancies branches now present in the latest Rails implementation.

### CH-UT-15 No-UCAS callers can continue via verification options
- **Given** a caller does not have a UCAS Personal ID
- **When** they select "No" on status lookup
- **Then** the flow routes to verification mode selection (email, student reference, or no identifier)
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/app/views/status_check/verification.html.erb`, `prototype/ruby/test/integration/status_check_verification_flow_test.rb`

### CH-UT-16 Email verification callers can progress after code validation
- **Given** a caller verifies by email
- **When** a valid verification code is entered
- **Then** they are routed to status result (if current-intake record exists) or back into clearing journey
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/app/views/status_check/email_verification.html.erb`, `prototype/ruby/test/integration/status_check_verification_flow_test.rb`

### CH-UT-17 Student Reference + DOB verification callers are supported
- **Given** a caller verifies with student reference number and date of birth
- **When** details are valid
- **Then** they are routed to status result or clearing flow depending on current-intake data
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/test/integration/status_check_verification_flow_test.rb`

### CH-UT-18 No-identifier callers can explicitly continue as new enquiry
- **Given** a caller cannot provide UCAS, email, or student reference
- **When** they select "continue without identifier"
- **Then** the flow enters level select without record prefill
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/test/integration/status_check_verification_flow_test.rb`

### CH-UT-19 Top-up guidance is available during course selection
- **Given** a caller asks about top-up courses
- **When** they are at course selection
- **Then** top-up guidance is accessible from the flow
- **Priority**: Should
- **Sources**: `prototype/ruby/app/views/clearing/course_select.html.erb`, `prototype/ruby/app/views/clearing/top_up_info.html.erb`, `prototype/ruby/test/integration/clearing_course_exclusions_test.rb`

### CH-UT-20 Closed-course callers with alternatives are routed to a no-vacancies decision step
- **Given** a selected course is closed
- **And** cross-sell alternatives exist
- **When** course selection is submitted
- **Then** the flow routes to no-vacancies and requires alternative selection
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/views/clearing/no_vacancies.html.erb`, `prototype/ruby/test/integration/clearing_course_exclusions_test.rb`

### CH-UT-21 Closed-course callers with no viable alternatives are routed to admissions support
- **Given** a selected closed course has no valid open alternatives
- **When** no-vacancies alternatives resolve to empty
- **Then** the flow routes to admissions support with reason context
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/views/status_check/admissions_support.html.erb`, `prototype/ruby/test/integration/clearing_course_exclusions_test.rb`

### CH-UT-22 Rejected-course callers are prevented from starting a new enquiry on that same course
- **Given** a status-check result contains rejected course codes
- **When** clearing course selection is shown or manually submitted
- **Then** rejected courses are hidden and direct selection is blocked with validation feedback
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/test/integration/clearing_course_exclusions_test.rb`

---

## Suite 6 — Outcome Coverage Extension (Latest Rails States)

Purpose: Extend outcome coverage to include state branches and fallback logic implemented after the original suite.

### CH-OUT-31 Entry requirements gate applies only to tariff-met pathways with confirmable requirements
- **Given** a course has confirmable GCSE/additional requirements
- **And** the decision path is tariff-met
- **When** grade input is submitted
- **Then** entry requirements step is shown before outcome
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/test/integration/clearing_entry_requirements_flow_test.rb`

### CH-OUT-32 Entry requirements are split into GCSE and additional panels with required yes/no responses
- **Given** a course has both GCSE and additional requirement content
- **When** entry requirements screen is displayed
- **Then** both sections are independently shown and both require explicit answers
- **Priority**: Must
- **Sources**: `prototype/ruby/app/views/clearing/entry_requirements.html.erb`, `prototype/ruby/test/integration/clearing_entry_requirements_flow_test.rb`

### CH-OUT-33 Tariff-met outcomes with failed requirement confirmation convert to requirement barrier path
- **Given** tariff is met
- **And** additional requirements are not confirmed
- **When** outcome is calculated
- **Then** outcome is non-verbal/requirement barrier and CTA is Admissions contact
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/salesforce_service.rb`, `prototype/ruby/app/services/clearing_outcome_mapper.rb`, `prototype/ruby/test/integration/clearing_entry_requirements_flow_test.rb`

### CH-OUT-34 Course-closed outcomes support alternative-route continuation
- **Given** a course is closed
- **When** decisioning runs
- **Then** course-closed or no-vacancies pathways expose alternative options where available
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/services/salesforce_service.rb`, `prototype/ruby/test/integration/clearing_course_exclusions_test.rb`

### CH-OUT-35 Reject outcomes with eligible associated foundation route to downsell continuation
- **Given** reject outcome includes associated eligible foundation option
- **When** outcome state is mapped
- **Then** state is not-eligible-downsell and allows progression to details capture
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/salesforce_service.rb`, `prototype/ruby/app/services/clearing_outcome_mapper.rb`, `prototype/ruby/test/integration/clearing_outcome_flow_test.rb`

### CH-OUT-36 Reject outcomes with ineligible associated foundation but eligible alternatives route to related-foundation path
- **Given** associated foundation exists but is not eligible
- **And** other eligible foundation alternatives exist
- **When** outcome is mapped
- **Then** related-foundation state is shown with recommended alternative and dropdown override
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/services/clearing_outcome_mapper.rb`, `prototype/ruby/test/integration/clearing_outcome_flow_test.rb`

### CH-OUT-37 Reject outcomes with no associated foundation but eligible alternatives route to alternative-foundation path
- **Given** no associated foundation exists
- **And** at least one eligible alternative foundation exists
- **When** outcome is mapped
- **Then** alternative-foundation state is shown and continuation supports selected course
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/services/clearing_outcome_mapper.rb`, `prototype/ruby/test/integration/clearing_outcome_flow_test.rb`

### CH-OUT-38 Reject outcomes with no viable foundation route to not-eligible terminal state
- **Given** no eligible foundation continuation exists
- **When** outcome is mapped
- **Then** not-eligible-foundation state is shown with start-over path and Admissions contact
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/clearing_outcome_mapper.rb`, `prototype/ruby/test/integration/clearing_outcome_flow_test.rb`

### CH-OUT-39 Upsell opportunity is only shown for eligible foundation-to-full-course transitions
- **Given** selected course is a foundation route
- **And** a matching open full course exists and tariff is sufficient
- **When** decisioning runs
- **Then** upsell state is shown with explicit route choice (full or foundation)
- **Priority**: Should
- **Sources**: `prototype/ruby/app/services/salesforce_service.rb`, `prototype/ruby/app/services/offer_calculator_service.rb`, `prototype/ruby/test/integration/clearing_outcome_flow_test.rb`

### CH-OUT-40 Upsell is suppressed when full-course target is closed or tariff is insufficient
- **Given** a foundation route is selected
- **When** full-course route is not viable
- **Then** outcome returns to standard eligible-can-proceed flow without upsell state
- **Priority**: Should
- **Sources**: `prototype/ruby/app/services/salesforce_service.rb`, `prototype/ruby/test/integration/clearing_outcome_flow_test.rb`

### CH-OUT-41 Outcome CTAs align to mapped outcome states
- **Given** an outcome state
- **When** the outcome screen renders
- **Then** CTA routes are consistent (details capture, course review, or Admissions contact) per mapper rules
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/clearing_outcome_mapper.rb`, `prototype/ruby/app/controllers/clearing_controller.rb`

### CH-OUT-42 Offer-capture new mode enforces privacy acknowledgement before submission
- **Given** user is in new capture mode
- **When** details are submitted without privacy acknowledgement
- **Then** submission is rejected and user receives validation feedback
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/views/clearing/offer_complete.html.erb`

### CH-OUT-43 Prefill-driven upsell completion can create enquiry without re-entering details
- **Given** prefilled applicant data from status-check verification
- **And** user chooses upsell path
- **When** enquiry creation succeeds
- **Then** flow can complete directly to result with digital offer confirmation
- **Priority**: Should
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`

### CH-OUT-44 Result screen is protected against incomplete session state
- **Given** result is requested without completed enquiry
- **When** no final state is available
- **Then** user is redirected to outcome or start as appropriate
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/test/integration/clearing_outcome_flow_test.rb`

### CH-OUT-45 Admissions-support outcome includes reason and optional course context
- **Given** user is routed to admissions support
- **When** reason and course code are present
- **Then** support screen reflects context for escalation handling
- **Priority**: Should
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/app/views/status_check/admissions_support.html.erb`, `prototype/ruby/test/integration/clearing_course_exclusions_test.rb`

---

## Suite 7 — Requirements Extension (Latest Rails Delivery Baseline)

Purpose: Define explicit acceptance requirements for navigation, data integrity, and interface contracts now required for production handover.

### CH-REQ-22 Screen identifiers are emitted for every user-facing step in DOM and VOM
- **Given** a rendered screen in clearing or status-check journeys
- **When** the page is delivered
- **Then** deterministic `SCR.*` identifiers are available and VOM variants are generated from DOM IDs
- **Priority**: Must
- **Sources**: `prototype/ruby/app/helpers/application_helper.rb`, `prototype/ruby/app/views/layouts/application.html.erb`

### CH-REQ-23 Journey progress reflects actionable vs non-actionable outcomes
- **Given** a user is at outcome/result screens
- **When** outcome is actionable or terminal
- **Then** progress steps and totals adjust appropriately
- **Priority**: Should
- **Sources**: `prototype/ruby/app/helpers/application_helper.rb`

### CH-REQ-24 Status lookup supports UCAS + DOB validation with explicit error states
- **Given** status lookup input
- **When** UCAS/DOB is blank, invalid, mismatched, or not found
- **Then** specific validation state is shown and mapped to dedicated screen IDs
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/test/integration/status_check_verification_flow_test.rb`

### CH-REQ-25 Email verification supports resend, retry, and skip
- **Given** email verification mode
- **When** user verifies, resends, retries invalid code, or skips
- **Then** each action has deterministic routing and error handling
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/test/integration/status_check_verification_flow_test.rb`

### CH-REQ-26 Multi-application status permutations are supported and contextualized
- **Given** a person has two current-intake applications
- **When** status result is rendered
- **Then** supported permutations are summarized with tailored explanatory text and CTA
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/status_check_controller.rb`, `prototype/ruby/test/integration/status_check_result_cta_test.rb`

### CH-REQ-27 Applicant model enforces one-firm, one-insurance, and one DOM/VOM-offered per intake
- **Given** applicant records are created or updated
- **When** constraints are violated
- **Then** validations and DB constraints prevent invalid state
- **Priority**: Must
- **Sources**: `prototype/ruby/app/models/applicant.rb`, `prototype/ruby/db/schema.rb`, `prototype/ruby/test/models/applicant_constraints_test.rb`

### CH-REQ-28 Applicant identifiers remain consistent across intake records for the same person
- **Given** multi-application records for same person/intake
- **When** identifiers diverge
- **Then** validation rejects inconsistent UCAS or student-reference combinations
- **Priority**: Must
- **Sources**: `prototype/ruby/app/models/applicant.rb`, `prototype/ruby/test/models/applicant_constraints_test.rb`

### CH-REQ-29 Course requirement text normalization removes internal-only operational instructions
- **Given** requirement text imported from reference data
- **When** normalization runs
- **Then** applicant-facing requirement text excludes internal referral/process instructions
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/lowest_tariff_reference.rb`, `prototype/ruby/test/services/lowest_tariff_reference_test.rb`, `prototype/ruby/test/models/course_normalization_test.rb`

### CH-REQ-30 Course requirement text retains actionable subject-specific entry conditions
- **Given** subject-grade clauses in source requirement text
- **When** normalization runs
- **Then** actionable subject-specific requirements are preserved in concise form
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/lowest_tariff_reference.rb`, `prototype/ruby/test/services/lowest_tariff_reference_test.rb`, `prototype/ruby/test/models/course_normalization_test.rb`

### CH-REQ-31 Tariff parsing supports standard A-level phrasing variants from source files
- **Given** source entries contain tariff wording variants
- **When** parsing runs
- **Then** tariff points are extracted consistently for decisioning
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/lowest_tariff_reference.rb`, `prototype/ruby/test/services/lowest_tariff_reference_test.rb`

### CH-REQ-32 Source data import supports full refresh from Lowest_Tariff_Link JSON without file duplication
- **Given** import task is run
- **When** source data exists
- **Then** courses are created/updated in place and unchanged records are skipped
- **Priority**: Must
- **Sources**: `prototype/ruby/lib/tasks/lowest_tariff_import.rake`, `prototype/ruby/app/services/lowest_tariff_reference.rb`

### CH-REQ-33 Test-suite coverage reporting task can compare requirement IDs against mapping evidence
- **Given** requirements and mapping files exist
- **When** coverage task is run
- **Then** covered/partial/missing counts and unmapped IDs are produced
- **Priority**: Should
- **Sources**: `prototype/ruby/lib/tasks/clearing_test_suites.rake`

### CH-REQ-34 Decision API validates tariff bounds and required payload fields
- **Given** API client posts decision payload
- **When** course code or tariff is invalid/missing
- **Then** API returns explicit validation errors and avoids creating invalid logs
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/api/decisions_controller.rb`

### CH-REQ-35 Enquiries API validates minimum applicant data and creates or reuses applicant records
- **Given** API client submits enquiry payload
- **When** required fields are present
- **Then** applicant resolution and enquiry creation complete with confirmation payload
- **Priority**: Must
- **Sources**: `prototype/ruby/app/controllers/api/enquiries_controller.rb`, `prototype/ruby/app/services/salesforce_service.rb`

### CH-REQ-36 Clearing enquiry creation guarantees unique enquiry identifiers
- **Given** enquiry creation succeeds
- **When** new enquiry is persisted
- **Then** unique `enquiry_id` is generated and stored with auditable outcome/tariff
- **Priority**: Must
- **Sources**: `prototype/ruby/app/services/salesforce_service.rb`, `prototype/ruby/db/schema.rb`

### CH-REQ-37 Decision log capture is performed for decision evaluations
- **Given** decisioning is executed in web flow or API
- **When** a decision result is returned
- **Then** decision log rows capture course, tariff input, outcome, and reason
- **Priority**: Should
- **Sources**: `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/controllers/api/decisions_controller.rb`, `prototype/ruby/app/models/decision_log.rb`

### CH-REQ-38 VOM mode preserves dedicated call-script context on each relevant screen
- **Given** `view=vom` is active
- **When** screens render across status and clearing flows
- **Then** VOM script panel and VOM-specific screen IDs are available with DOM parity
- **Priority**: Must
- **Sources**: `prototype/ruby/app/helpers/application_helper.rb`, `prototype/ruby/app/views/shared/_call_script_panel.html.erb`, `prototype/ruby/test/integration/vom_script_alignment_test.rb`

### CH-REQ-39 Grade input in VOM mode exposes tariff helper mini-app
- **Given** an agent is on VOM grade input
- **When** tariff details are needed in-call
- **Then** tariff helper controls are available on-screen
- **Priority**: Should
- **Sources**: `prototype/ruby/app/views/clearing/grade_input.html.erb`, `prototype/ruby/test/integration/vom_script_alignment_test.rb`

### CH-REQ-40 A handover-ready requirements baseline includes traceable links to routes, services, tests, and release scripts
- **Given** this handover pack is delivered
- **When** engineers consume it in a different repository
- **Then** requirements are traceable to concrete implementation assets and pack assembly instructions are present
- **Priority**: Must
- **Sources**: `Projects/dom-vom-handover/README.md`, `Projects/dom-vom-handover/docs/requirements/*`, `Projects/dom-vom-handover/scripts/build_handover_zip.sh`

---

## Suite 8 — Imports/Operations Review Extension

Purpose: Capture additional operational review controls needed for code handover, packaging, and acceptance execution.

### CH-REV-13 Legacy import assumptions are reviewed against latest Rails branches
- **Given** legacy import artefacts from 2025
- **When** latest Rails journey states are assessed
- **Then** each legacy assumption is either mapped, superseded, or marked for deprecation
- **Priority**: Must
- **Sources**: `docs/reference-imports/*`, `prototype/ruby/app/controllers/clearing_controller.rb`, `prototype/ruby/app/services/clearing_outcome_mapper.rb`

### CH-REV-14 Coverage mapping explicitly marks covered/partial/missing status with file evidence
- **Given** the requirements ID catalog
- **When** mapping is maintained
- **Then** each mapped ID includes status and implementation evidence and clearly flagged gaps
- **Priority**: Must
- **Sources**: `docs/requirements/clearing_test_suites_mapping.yml`

### CH-REV-15 Release artefact generation is repeatable and excludes transient runtime artefacts
- **Given** a zip release is generated
- **When** packaging script executes
- **Then** repository artefact excludes ephemeral paths (`tmp`, `log`, `storage`, bundle cache) and produces deterministic output location
- **Priority**: Must
- **Sources**: `Projects/dom-vom-handover/scripts/build_handover_zip.sh`

### CH-REV-16 Prototype snapshot provenance is documented with source app and sync date
- **Given** the handover includes `prototype/ruby`
- **When** teams inspect snapshot metadata
- **Then** source app path, sync exclusions, and intended usage are explicit
- **Priority**: Must
- **Sources**: `Projects/dom-vom-handover/prototype/ruby/README.md`

### CH-REV-17 Requirements changes preserve existing ID continuity unless formal deprecation is approved
- **Given** new requirement additions
- **When** IDs are assigned
- **Then** existing IDs are retained and additions extend numbering in the same family
- **Priority**: Must
- **Sources**: `docs/requirements/Clearing_Test_Suites.md`

### CH-REV-18 Acceptance execution includes both DOM and VOM modes for critical paths
- **Given** acceptance testing is run for release
- **When** critical flows are executed
- **Then** each critical flow is validated in both DOM and VOM modes or explicitly waived
- **Priority**: Should
- **Sources**: `prototype/ruby/test/integration/*`, `docs/requirements/Clearing_Test_Suites.md`
