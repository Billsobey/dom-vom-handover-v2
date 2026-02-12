# Logic Gap Analysis: v1 vs Deep Context

## 1. Outbound Logic (VOM)
**Current v1:** Focuses entirely on the *Inbound* flow (Enquiry -> Offer).
**New Context (`VOM_Outbound_Guide_2025`):**
- **Trigger:** "VOM Report" (Enquirers with verbal offer but no application).
- **Rule:** Must check Salesforce first.
  - IF Application Status = `_/_` (pending) -> **DO NOT CALL**.
  - IF Application Status = Empty -> **CALL** (Action: Chase application).
- **Timing Rule:** "Ensure at least a 2-hour time gap between initial enquiry... otherwise call could come across desperate."
- **Scenarios:**
  1. No Answer (Log attempt 1/2).
  2. Third Party (Do not share info).
  3. Applicant Answers (Chase application, answer questions, close sale).

**Impact:** We need a dedicated "Outbound / Chaser" module in the Digital Offer system. It shouldn't just be "make offer", it should be "convert offer".

## 2. Interview Flows (Health)
**Current v1:** Generic "Refer to Academic" path.
**New Context (`Nursing_Interview_Process`):**
- **State: `Interview Needed`**: The Digital Offer system cannot just give a generic "referral".
- **Workflow:**
  1. Ambassador screens -> Transfers to Admissions.
  2. Admissions checks GCSEs/Tariff -> Updates Status to "Interview Needed".
  3. **Wait State:** Triggers email to `Interview to Study` team.
  4. **Action:** Academic arranges Zoom interview *while on phone*.
  5. **Post-Interview:** Academic makes Verbal Offer if successful.
  
**Impact:** The Digital Offer Prototype needs a "Hold for Interview" state where the user is told they are eligible *subject to interview*, potentially letting them book a slot or see their status.

## 3. Data Integrity & Validation
**Current v1:** Basic data capture.
**New Context (`Salesforce_Reminders_2025`):**
- **Wildcards:** Search is fuzzy. Digital system needs robust matching (fuzzy logic) to avoid creating duplicate "Enquirers".
- **Address Finder:** Mandatory step.
- **Grades:** Must enter *exact* grades into description field alongside UCAS ID.
- **Transfers:** Must use specific dropdowns ("transfer to academic – course info").

## 4. Operational "Cheats"
**Current v1:** N/A.
**New Context:**
- **Lowest Tariff Refresh:** Handlers manually refresh a spreadsheet. Digital system should fetch this live.
- **Course Status:** "Just because it is on the list does not mean it is open." Digital system MUST sync with the "Lowest Tariff" logic, not just the course list.

## Recommendation for v2
Create `Offer_Logic_v2.md` with:
1.  **Unified State Machine:** Combining Inbound (New Enquiry) and Outbound (VOM Chase).
2.  **Specialized Flows:** "Standard" vs "Interview Required" (Health).
3.  **Data Logic:** Explicit rules for "Match vs Create" person.
4.  **Course Logic:** Integration with "Lowest Tariff" data source for availability.
