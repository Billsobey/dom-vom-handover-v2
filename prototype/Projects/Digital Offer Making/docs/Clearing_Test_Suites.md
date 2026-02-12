# Clearing Test Suites

Primary source: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`  
Third suite secondary source: `Daily tracker/2026-01-21 - Wednesday/Tasks/Clearing_2026_Big_Three_Guide.md`

Priority legend: **Must** = critical requirement, **Should** = important but not blocking, **Could** = optional enhancement

---

## Suite 1 — User Types Coverage (Inbound Call Handling)

Purpose: Ensure every caller type described in the 2025 clearing script is accommodated with a defined route, script, or transfer path.

### CH-UT-01 Confirmation callers are routed to confirmation flow and no Salesforce record is created
- **Given** a caller indicates “confirmation”
- **When** the handler starts the core script
- **Then** the flow routes to confirmation (page 2) before further details
- **And** the flow explicitly avoids creating a Salesforce record
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-02 Clearing callers are routed to clearing flow
- **Given** a caller indicates “clearing”
- **When** the handler starts the core script
- **Then** the flow routes to clearing (page 6)
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-03 Withdrawal / deferring / self-release callers are routed to release/withdrawal flow
- **Given** a caller indicates withdrawal/deferring/self-release
- **When** the handler starts the core script
- **Then** the flow routes to release/withdrawal (page 11)
- **And** no Salesforce actions are taken
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-04 Changing courses within UoP are routed to Admissions
- **Given** a caller wants to change courses within UoP
- **Then** the handler checks course open/meets requirements
- **And** transfers straight to Admissions
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-05 Postgraduate callers are routed to Admissions
- **Given** a caller indicates postgraduate (MSc/MA/PGCE)
- **Then** the handler transfers to Admissions
- **And** the flow does not request UCAS Personal ID
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-06 Medicine/Dentistry/Diagnostic Radiography/Clinical Physiology/Dental Therapy and Hygiene callers are not processed
- **Given** a caller indicates one of the excluded subjects
- **Then** the handler transfers as per pack and does not process the call
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-07 Pharmacy clearing callers are routed to University of Bath
- **Given** a caller wants Pharmacy via Clearing
- **Then** the handler transfers as per pack
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-08 International callers are transferred to Admissions
- **Given** a caller is an international student
- **When** a confirmation or clearing flow is reached
- **Then** the call is warm transferred to Admissions
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-09 Applicants without Salesforce record are handled as Clearing interest
- **Given** a confirmation caller with no Salesforce record
- **Then** the handler verifies they intended to call Plymouth
- **And** if interested, treats as Clearing (page 6)
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-10 Applicants with UCAS self-release intent are guided to UCAS Hub
- **Given** a caller wants to self-release into clearing
- **Then** the handler provides UCAS Hub steps and UCAS contact
- **And** ends the call without Salesforce actions
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-11 Applicants with special requirements (DBS/Fit2Teach/Occupational Health/references)
- **Given** a confirmation caller indicates additional conditions
- **Then** the flow provides the mandatory completion message
- **And** transfers to Admissions if documents already sent or not received
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-12 Accommodation requests are captured for call back
- **Given** a clearing caller requests accommodation information
- **Then** the handler selects accommodation callback in Salesforce
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-UT-13 Accommodation callers are routed to an accommodation flow (MVP warm transfer)
- **Given** a caller requests accommodation support
- **When** the handler triages the call
- **Then** the flow routes to an accommodation information/warm-transfer step
- **And** approved accommodation contact details are provided
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-05 - Thursday/Tasks/DOM_VOM_Improvements_Ruth_Bennett.md`

### CH-UT-14 Deferral callers are routed to a deferral flow
- **Given** a caller requests a deferral
- **When** the handler triages the call
- **Then** the flow routes to a deferral information/warm-transfer step
- **And** no tariff calculation is performed in the digital flow
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-05 - Thursday/Meeting Notes/1 1 TF BS/context.md`

---

## Suite 2 — Outcome Coverage (All Potential Script Outcomes)

Purpose: Ensure any invented flow covers every outcome state and action defined in the 2025 script.

### CH-OUT-01 Conditional Firm (C/F) — applicant met conditions
- **Given** caller confirms conditions met
- **And** no other conditions exist
- **Then** handler interprets status or transfers to Admissions if unclear
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-02 Conditional Firm (C/F) — applicant has outstanding conditions
- **Given** caller has not met conditions or outstanding results
- **Then** handler provides UCAS results guidance and conditional messaging
- **And** transfers to Admissions if documents missing or already sent
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-03 Conditional Insurance (C/I)
- **Given** caller is C/I with another firm as C/F
- **Then** guidance is to contact firm choice institution
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-04 Unconditional Insurance (U/I) with firm elsewhere
- **Given** caller is U/I at Plymouth but firm elsewhere
- **Then** guidance is to contact firm if still conditional
- **And** if they want Plymouth, instruct self-release and create clearing enquiry
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-05 Blank/Firm or Blank/Insurance (_/F or _/I)
- **Given** decision or reply is blank
- **Then** advise check UCAS Hub; decision pending
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-06 Unconditional/Blank (U/_) or Conditional/Blank (C/_)
- **Given** alternative offer made
- **Then** advise 5-day acceptance window via UCAS Hub
- **And** if direct application not confirmed, advise email Admissions
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-07 Blank/Blank (_/_)
- **Given** clearing application received but undecided
- **Then** advise check UCAS Hub for updates
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-08 Rejected with alert (R with alert)
- **Given** Salesforce alert indicates rejection reason
- **Then** explain if comfortable or ask staff for support
- **And** do not transfer to Admissions
- **And** provide admissions email for feedback
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-09 Withdrawn or Declined (W/D)
- **Given** UCAS status indicates withdrawal/decline
- **Then** allow reapply via UCAS and treat as Clearing call
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-10 Successful place confirmation outcomes
- **Given** status is one of: U/F, U/I, C/I, recent R with alert, _/_, C/D, U/D, R (no alert), W
- **Then** provide “Successful Place Confirmation” script
- **And** handle transfer to Admissions if status interpretation is unclear
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-11 Clearing decision — vacancies & meets requirements
- **Given** vacancies exist and requirements are met
- **Then** collect identifiers and proceed to Offer Process
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-12 Clearing decision — near miss, no verbal offer
- **Given** near miss but vacancies exist
- **Then** create record and use non-verbal offer flow
- **And** transfer to Admissions as per tariff guidance
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-13 Clearing decision — does not meet, cross sell
- **Given** requirements not met but alternative available
- **Then** offer alternative course and proceed if interested
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-14 Clearing decision — no courses available or not interested
- **Given** no vacancies on any suitable course
- **Then** advise partner colleges or deferral option
- **And** if deferral, create clearing enquiry without verbal offer
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-15 Non-verbal offer flow
- **Given** non-verbal offer path
- **Then** warm transfer to interviews team
- **And** set Clearing Referral field appropriately
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-16 Verbal offer with conditions
- **Given** verbal offer with conditions path
- **Then** instruct to apply via UCAS Hub and tick VOM in Salesforce
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-17 Verbal offer (no conditions)
- **Given** verbal offer path
- **Then** instruct to apply via UCAS Hub and tick VOM in Salesforce
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-18 Academic referral requirement
- **Given** Lowest Tariff spreadsheet indicates academic call
- **Then** transfer or trigger academic callback per script
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-19 Accommodation call back optionality
- **Given** caller requests accommodation information
- **Then** select accommodation callback
- **Else** do not select
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-20 Salesforce record handling
- **Given** existing clearing enquiry exists
- **Then** update it
- **Else** create new clearing enquiry and save
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-21 Status scripts render alert reasons (R with alert)
- **Given** a confirmation caller has status “R with alert”
- **And** a Salesforce alert reason is present
- **When** the handler views the confirmation script
- **Then** the script includes the alert reason (placeholder is replaced)
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-05 - Thursday/Meeting Notes/1 1 TF BS/context.md`

### CH-OUT-22 Verbal offer scripts include institution and course codes
- **Given** a caller is eligible for a verbal offer
- **When** the verbal offer script is presented
- **Then** the script explicitly includes the Institution Code (P60)
- **And** the script includes the selected course code
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`, `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`

### CH-OUT-23 GCSE subject-specific requirements are displayed
- **Given** a course has GCSE requirements (e.g., "Grade C/4 in English and Maths")
- **When** the eligibility check is performed
- **Then** the GCSE requirements are displayed in the result/script
- **And** if requirements are not met, the caller is advised to refer to academic
- **Priority**: Should
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `Projects/Digital Offer Making/docs/research/imports/Lowest_Tariff_Link.json`

### CH-OUT-24 Cross-sell alternatives use lowest tariff data
- **Given** a caller does not meet tariff requirements for selected course
- **When** cross-sell options are presented
- **Then** the system uses "Cross sell option 1/2/3" fields from lowest tariff data
- **And** foundation year courses are prioritised where available
- **Priority**: Must
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `Projects/Digital Offer Making/docs/research/imports/Lowest_Tariff_Link.json`

### CH-OUT-25 Course availability status is visible
- **Given** a caller asks about a specific course
- **When** the eligibility check is performed
- **Then** the "Course open?" status is shown from lowest tariff data
- **And** if course is closed, the caller is routed to cross-sell flow
- **Priority**: Should
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `Projects/Digital Offer Making/docs/research/imports/Lowest_Tariff_Link.json`

### CH-OUT-26 Script type (GREEN/BLUE/RED) determines flow
- **Given** a course has a "Which script?" value in lowest tariff data
- **When** the eligibility check is performed
- **Then** GREEN routes to verbal offer, BLUE routes to portfolio/DBS check, RED routes to interview
- **Priority**: Must
- **Sources**: `Daily tracker/2026-02-04 - Wednesday/Meeting Notes/Impromptu chat with Ruth Bennett/transcript.md`, `Projects/Digital Offer Making/docs/research/imports/Lowest_Tariff_Link.json`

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
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-29 Non-standard / no-tariff courses are routed to “Refer to Admissions”
- **Given** a course cannot be decisioned automatically (e.g. missing/unclear tariff requirements, non-standard qualifications, or "refer to admissions" logic)
- **When** the eligibility check is performed
- **Then** the outcome is “Refer to Admissions”
- **And** the result/script provides clear next steps (warm transfer or callback) and avoids issuing a verbal offer
- **Priority**: Should
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Lowest_Tariff_Link.json`, `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

### CH-OUT-30 Outcome-specific VOM scripts exist (and inject dynamic fields)
- **Given** the eligibility check returns an outcome that requires handler dialogue (e.g. reject, portfolio, course closed, up-sell, refer)
- **When** the handler is in Agent View (VOM)
- **Then** the correct outcome script is shown
- **And** dynamic fields are injected into the script where applicable (course code, course name, cross-sell options, up-sell course)
- **Priority**: Should
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`, `Projects/Digital Offer Making/docs/research/imports/Lowest_Tariff_Link.json`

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
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Clearing_Script_2025.md`

---

## Suite 4 — Imports Coverage Review (Needs Review)

Purpose: Flag tests that require review or expansion based on other files in `docs/research/imports` (excluding `Advanced Reg 2.0.pdf`).

### CH-REV-01 Outbound/VOM follow-up flows are defined
- **Given** a VOM holder is scheduled for outbound contact
- **Then** outbound call scripts and prompts are available
- **And** SRA Team Actions, Action Outcome, and Action Notes are captured in Salesforce
- **And** shared spreadsheet outcomes are updated
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/VOM_Outbound_Guide_2025.md`, `Projects/Digital Offer Making/docs/research/imports/VOM_Outbound_Reports_Guide_2025.md`

### CH-REV-02 Enquiry Support Plan action outcomes are captured
- **Given** an enquiry is being actioned
- **Then** Action Outcomes support: Meets All Requirements, Alternative Course, Missing Information Requested, Academically Unsuitable, Interview Needed
- **And** email triggers and merge text behavior are defined where required
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Enquiry_Support_Plan_2025.md`

### CH-REV-03 Academic scripts map to explicit outcomes
- **Given** an academic decision is reached
- **Then** the correct Salesforce action is enforced for Offer / Interview / Portfolio / Reject
- **And** associated email templates and referrals are triggered as required
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Academic_Scripts_1-4.md`

### CH-REV-04 Nursing/Midwifery interview handling matches specialist process
- **Given** a nursing or midwifery applicant meets criteria
- **Then** call handler sets referral to Interview Needed and does not transfer
- **And** interview team triage and post-interview VOM/Reject steps are represented
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Nursing_Interview_Process.md`

### CH-REV-05 Partner college / med / dent / therapy exceptions are enforced
- **Given** the course is partner college or excluded subject
- **Then** no Salesforce record is created
- **And** only approved contact details or cross-sell guidance is given
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Process_Clearing_Call.md`

### CH-REV-06 Borderline/near miss notes and referrals are enforced
- **Given** a borderline or unrecognised qualification
- **Then** the description field includes “Further admissions advice needed” plus initials and date/time
- **And** the correct clearing referral option is selected
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Process_Clearing_Call.md`, `Projects/Digital Offer Making/docs/research/imports/Salesforce_Reminders_2025.md`

### CH-REV-07 Salesforce operational rules are enforced
- **Given** a confirmation call
- **Then** exam results are not entered into Salesforce
- **Given** a clearing call
- **Then** lowest tariff is refreshed per call and verbal-offer instructions are respected
- **And** record formatting rules are followed (proper case, 4-digit year in DOB)
- **Priority**: Must
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Salesforce_Reminders_2025.md`

### CH-REV-08 Intermediary consent handling is enforced
- **Given** a caller is an intermediary
- **Then** explicit consent is recorded before sharing
- **And** the intermediary contact is created and linked to the enquiry
- **Priority**: Should
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/CRM_Help_Guide_2024.md`

### CH-REV-09 Accommodation FAQ expectations are covered
- **Given** accommodation guidance is provided
- **Then** booking window, payment expectations, and cancellation route are accurate
- **Priority**: Should
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Accommodation_FAQs_2025.md`

### CH-REV-10 Course directory “selling points” can be surfaced
- **Given** a caller requests course details
- **Then** the system can surface course selling points from the directory
- **Priority**: Could
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Course_Directory_2025.md`

### CH-REV-11 Reporting and exports comply with data security rules
- **Given** a user exports report data
- **Then** storage is restricted to secure OneDrive
- **And** local copies are deleted and sharing is controlled
- **Priority**: Should
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Reporting_Guidance.md`, `Projects/Digital Offer Making/docs/research/imports/Admissions_Context_CRM_Report_Guide.md`, `Projects/Digital Offer Making/docs/research/imports/Reporting_Dashboards_SharePoint.md`

### CH-REV-12 Telephony and operational environment constraints are respected
- **Given** call handling workflows
- **Then** queue opt-in/out behavior is enforced
- **And** safety/continuity controls are documented where required
- **Priority**: Could
- **Sources**: `Projects/Digital Offer Making/docs/research/imports/Telephone_Training_2025.md`, `Projects/Digital Offer Making/docs/research/imports/Risk_Assessment_2025.md`, `Projects/Digital Offer Making/docs/research/imports/Seating_Plan_2025.md`
