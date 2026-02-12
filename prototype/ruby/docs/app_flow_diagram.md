# App Flow Diagram (Rails Digital Offer Making)

This diagram represents the user flow and logic gates for the Rails Digital Offer Making app (`uop-dom-2026`).

```mermaid
flowchart TD
    Start([User Arrives]) --> Triage{Triage Check}
    
    %% Triage Branch
    Triage -- "Check Status" --> Confirmation[Confirmation Flow]
    Triage -- "Apply (Clearing)" --> Clearing[Clearing Flow]
    Triage -- "Accommodation" --> AccomInfo[Accommodation Info]
    Triage -- "Change Course" --> ChangeInfo[Change Course Info]
    Triage -- "Defer" --> DeferInfo[Deferral Info]
    Triage -- "Withdraw" --> WithdrawInfo[Withdrawal Info]
    
    %% Exclusions
    Triage -- "International" --> IntExit[International Exit]
    
    %% Confirmation Logic
    subgraph ConfLogic [Confirmation Engine]
        Confirmation --> IDCheck[Enter Student or UCAS Number]
        IDCheck --> Found{Found?}
        Found -- "No" --> NewEnquiry[Proceed as new enquiry]
        Found -- "Yes" --> StatusResult[Status Result Screen]
    end
    
    %% Clearing Logic
    subgraph ClearLogic [Clearing Engine]
        Clearing --> LvlSel[Select Level]
        LvlSel -- "PG" --> PGExit[PG Exit]
        LvlSel -- "UG" --> CourseSel[Select Course]
        
        CourseSel --> ExclCheck{Excluded?}
        ExclCheck -- "Pharmacy" --> PharmExit[Pharmacy Exit]
        ExclCheck -- "Medicine/Dental" --> MedExit[Medicine/Dental Exit]
        ExclCheck -- "Standard" --> TariffInput[Enter Tariff Points]
        
        TariffInput --> DecEngine{Decision Engine}
        
        %% Decisions
        DecEngine -- "Course Closed" --> ClosedCard[Course Closed Card]
        DecEngine -- "Offer Made" --> OfferCard[Digital Offer Card]
        DecEngine -- "Interview Needed" --> InterviewCard[Interview Card]
        DecEngine -- "Portfolio Needed" --> PortfolioCard[Portfolio Card]
        DecEngine -- "Near Miss" --> Borderline[Non-Verbal Offer Card]
        DecEngine -- "Reject" --> RejectCard[Rejection Card]
        DecEngine -- "Refer" --> ReferCard[Refer Admissions Card]
        DecEngine -- "Upsell" --> UpsellCard[Upsell Opportunity Card]
    end
    
    %% Outcome Actions
    OfferCard --> Capture[Capture Details]
    InterviewCard --> Capture
    PortfolioCard --> Capture
    
    Capture --> UCASLookup[UCAS ID Lookup]
    UCASLookup --> Details[Enter or Confirm Details]
    Details --> Enquiry[Create Clearing Enquiry]
    Enquiry --> Done[Confirmation Sent]
    
    ClosedCard --> Alternatives[Explore Alternatives]
    RejectCard --> Alternatives
```
