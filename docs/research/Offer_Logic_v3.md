# Digital Offer Logic (v3)

> **Status:** APPROVED
> **Supersedes:** `Offer_Logic_v2.md`
> **Context:** Comprehensive logic specification integrating `Clearing_Test_Suites`, `Clearing_Script_2025`, and remastered research docs. Aligns with "Big Three" strategic priorities.

## 1. The Core Logic Engine

The system is defined by a primary triage phase followed by distinct flows for different user types.

```mermaid
stateDiagram-v2
    [*] --> Triage: Caller/User Arrives
    
    state "Triage & Routing (Suite 1)" as Triage {
        direction LR
        UserTypeCheck --> Excluded: PG / Med / Dent / Int / Partner
        UserTypeCheck --> Confirmation: "I have a place/offer"
        UserTypeCheck --> Clearing: "I need a place"
        
        Excluded --> Redirect: Show Contact Info / Transfer
        Confirmation --> ConfStatusCheck: Check UCAS Status
        Clearing --> EligibilityEngine: Start Digital Offer
    }

    state "Confirmation Flow (Suite 2)" as ConfFlow {
        ConfStatusCheck --> SuccessScript: Status = U/F, U/I, etc.
        ConfStatusCheck --> ProblemSolver: Status = C/F (Conditions not met), etc.
        ProblemSolver --> AdmissionsTransfer: Complex / Doc Check
    }

    state "Digital Offer Engine (Suite 4)" as ClearingFlow {
        EligibilityEngine --> CourseLookup: Select Course
        
        state "Decision Logic" as Decision {
            CourseLookup --> RequirementsCheck: Check Grades vs Tariff
            RequirementsCheck --> AutoOffer: Tariff Met + Course Open
            RequirementsCheck --> InterviewPath: Tariff Met + Interview Course
            RequirementsCheck --> Borderline: Near Miss / Unknown Quals
            RequirementsCheck --> Reject: Tariff Not Met
        }
        
        AutoOffer --> DigitalVOM: Display Offer (P60 Code)
        DigitalVOM --> UCAS_Instruction: "Apply on Hub"
        
        InterviewPath --> InterviewHold: "Book Interview / Wait"
        Borderline --> NonVerbalOffer: "Referred to Admissions"
        Reject --> CrossSell: "Try Course Y?"
    }

    state "Post-Offer Loop (Suite 3)" as Loop {
        DigitalVOM --> OutboundQueue: > 2 Hrs No App
        OutboundQueue --> AgentCall: VOM Chaser Script
    }
```

---

## 2. Detailed Business Rules

### A. Triage & Exclusions (Source: Suite 1)
**Critical Rule:** Do not create Salesforce records for excluded types unless specifically instructed.

1.  **Postgraduate (PG):**
    *   **Rule:** Immediate redirect to Admissions.
    *   **Logic:** `If Level == PG -> Stop Flow -> Display Admissions Phone`.
2.  **Medical/Dental/Therapy:**
    *   **Rule:** Excluded from digital offer.
    *   **Subjects:** Medicine, Dentistry, Diagnostic Radiography, Clinical Physiology, Dental Therapy/Hygiene.
    *   **Logic:** `If Subject in [Excluded_List] -> Stop Flow -> Display "Call Handling Pack" Number`.
3.  **International:**
    *   **Rule:** Warm transfer to Admissions (cannot process digitally).
    *   **Logic:** `If Residency != UK -> Stop Flow -> Display International Admissions Number`.
4.  **Pharmacy:**
    *   **Rule:** Route to University of Bath.
    *   **Logic:** `If Subject == Pharmacy -> Display "University of Bath Contact Info"`.
5.  **Withdrawal/Self-Release:**
    *   **Rule:** Do not process. Guide to UCAS Hub.
    *   **Logic:** `If Intent == "Self-Release" -> Show UCAS Hub Link`.

### B. Confirmation Logic (Source: Suite 2)
**Context:** User believes they *already* have a place or offer.

1.  **Status Handling:**
    *   **Unconditional Firm (U/F):** Congrats Script.
    *   **Conditional Firm (C/F):**
        *   *Conditions Met:* Congrats Script.
        *   *Conditions NOT Met:* "Please check UCAS Hub." -> Transfer to Admissions if documents missing.
    *   **Conditional Insurance (C/I):** "Contact your Firm choice first."
    *   **Rejected (R) with Alert:** Read Alert -> Do NOT transfer to Admissions.
    *   **Rejected (R) no Alert:** Transfer to Admissions.

### C. The Clearing Eligibility Engine (Source: Suite 4)
**Context:** New or existing user seeking a place via Clearing.

1.  **Input Validation:**
    *   **Grades:** Must distinguish "Predicted" vs "Achieved" (Suite 3, Req-03).
    *   **Course Open:** Must check live vacancy status (Lowest Tariff Link logic).
2.  **Decision Matrix:**
    *   **Category A (Standard):**
        *   *Condition:* Grades >= Tariff AND Course Open.
        *   *Action:* **Verbal Offer Made (VOM)**.
        *   *Salesforce:* Create `Clearing Enquiry`, Set Status `Verbal Offer Made`.
    *   **Category B (Interview - Nursing/Midwifery):**
        *   *Condition:* Grades >= Tariff AND Course = Health.
        *   *Action:* **Interview Needed**.
        *   *Salesforce:* Set Referral `Interview Needed`. NO VOM.
    *   **Category C (Borderline / Unknown Quals):**
        *   *Condition:* Grades < Tariff (Close match) OR Quals not standard.
        *   *Action:* **Non-Verbal Offer**.
        *   *Salesforce:* Set Referral `Admissions Tutor`. Desc: "Further admissions advice needed". NO VOM.
    *   **Category D (Reject):**
        *   *Condition:* Grades << Tariff.
        *   *Action:* **Reject** -> Trigger Cross-Sell.
        *   *Salesforce:* Status `Academically Unsuitable`.

### D. The VOM "Safety Net" (Source: Suite 3 & VOM Guide)
**Logic:** `If "Digital Offer Made" AND "No UCAS App" AFTER 2 Hours -> Trigger Outbound`.

1.  **Agent Action:** Call user.
2.  **Script:** "We noticed you haven't applied..."
3.  **Outcomes:**
    *   *Applied:* Mark complete.
    *   *Declined:* Update Salesforce `Declined UoP`.

---

## 3. Data & Compliance Requirements

1.  **Record Creation Rules (CH-UT-01):**
    *   **Confirmation:** Do NOT create new Salesforce record unless converting to Clearing.
    *   **Clearing:** Create/Update `Clearing Enquiry` record.
2.  **GDPR & Intermediaries (CH-REV-08):**
    *   **Rule:** If user != applicant, check `Enquirer Consent` checkbox.
    *   **Action:** If false, STOP. Request consent or speak to student.
3.  **Accuracy (CH-REV-07):**
    *   **DOB:** Format `YYYY-MM-DD`.
    *   **Names:** Proper Case (e.g., "Smith", not "SMITH").

---

## 4. UI/UX Implications

1.  **Triage Screen:** "Do you have a UCAS Personal ID?" + "What is your residency?"
2.  **Course Selector:** Must filter out Closed/Excluded courses.
3.  **Grades Input:** Structured input (Subject - Grade) to support "Points Calculation".
4.  **Offer Screen:**
    *   Clear "Digital Offer" badge.
    *   **P60** Institution Code.
    *   **Course Code**.
    *   CTA: "Go to UCAS Hub".
5.  **Cross-Sell:** "Unfortunately [Course A] isn't available. Based on your grades, we recommend [Course B]."
