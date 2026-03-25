# User Journey Screens (Rails)

This diagram reflects the sequence of screens and questions the user sees in the Rails app (`uop-dom-2026`).

```mermaid
flowchart TD
    %% Styling
    classDef screen fill:#f9f9f9,stroke:#333,stroke-width:2px;
    classDef exit fill:#ffebee,stroke:#c62828,stroke-width:2px;
    classDef result fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px;
    
    Start([User Arrives]) --> Residency
    
    %% RESIDENCY
    subgraph S1 [Screen: Residency]
        Residency[("Where do you normally live?")]:::screen
        Residency -- "International" --> IntExit[International Exit]:::exit
        Residency -- "United Kingdom" --> Triage
    end
    
    %% TRIAGE
    subgraph S2 [Screen: Triage]
        Triage[("How can we help?")]:::screen
        Triage -- "Apply for a course (Clearing)" --> LevelSel
        Triage -- "Check my Application" --> StatusCheck
        Triage -- "Accommodation" --> AccomExit[Accommodation Info]:::exit
        Triage -- "Change my Course" --> ChangeExit[Change Course Info]:::exit
        Triage -- "Defer my place" --> DeferExit[Deferral Info]:::exit
        Triage -- "Withdraw my Application" --> WithdrawExit[Withdrawal Info]:::exit
    end
    
    %% STATUS CHECK
    subgraph S3 [Screen: Status Check]
        StatusCheck[("Enter your Student or\nUCAS Number")]:::screen
        StatusCheck -- "Found" --> StatusResult
        StatusCheck -- "Not found" --> LevelSel
    end
    
    subgraph S4 [Screen: Status Result]
        StatusResult[("Welcome back / Status\nGo to UCAS Hub")]:::result
    end
    
    %% CLEARING FLOW
    subgraph S5 [Screen: Level Select]
        LevelSel[("Which level of study\nare you interested in?")]:::screen
        LevelSel -- "Postgraduate" --> PGExit[PG Exit]:::exit
        LevelSel -- "Undergraduate" --> CourseSel
    end
    
    subgraph S6 [Screen: Course Select]
        CourseSel[("Choose your course\nof interest")]:::screen
        CourseSel -- "Pharmacy" --> PharmExit[Pharmacy Exit]:::exit
        CourseSel -- "Medicine/Dental" --> MedExit[Medicine/Dental Exit]:::exit
        CourseSel -- "Other" --> GradeInput
    end
    
    subgraph S7 [Screen: Tariff Input]
        GradeInput[("Enter your tariff points")]:::screen
        GradeInput -- "Tariff met + requirements present" --> EntryReq
        GradeInput -- "Tariff met + no requirements" --> Outcome
        GradeInput -- "Tariff not met / closed / refer" --> Outcome
    end
    
    subgraph S8 [Screen: Entry Requirements]
        EntryReq[("Confirm GCSE and\nother entry requirements")]:::screen
        EntryReq -- "Yes" --> Outcome
        EntryReq -- "No" --> Outcome
    end

    %% OUTCOMES
    subgraph S9 [Screen: Result]
        Outcome{Result Card}:::result
        Outcome -- "Offer / Interview / Portfolio" --> UCASLookup
        Outcome -- "Reject / Course Closed" --> CourseSel
        Outcome -- "Refer Admissions" --> ReferExit[Contact Admissions]:::exit
        Outcome -- "Near miss / review" --> BorderlineExit[Contact Admissions]:::exit
        Outcome -- "Upsell" --> UpsellExit[Upsell Opportunity]:::exit
    end
    
    %% DETAILS CAPTURE
    subgraph S10 [Screen: UCAS Lookup]
        UCASLookup[("Do you have your\n10-digit UCAS Personal ID?")]:::screen
        UCASLookup -- "Search (found)" --> DetailsConfirm
        UCASLookup -- "Search (not found)" --> DetailsEnter
        UCASLookup -- "Skip lookup" --> DetailsEnter
    end
    
    subgraph S11 [Screen: Capture Details]
        DetailsConfirm[("Confirm your details")]:::screen
        DetailsEnter[("Enter your details")]:::screen
        DetailsConfirm --> Complete
        DetailsEnter --> Complete
    end
    
    subgraph S12 [Screen: Confirmation]
        Complete[("Confirmation sent\nEnquiry reference shown")]:::result
    end
```
