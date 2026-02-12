# Meeting Context: DOM and VOM discussion

## Metadata
- Date: 2026-02-10
- Time: 14:30 - 15:30
- Organiser: Bill Sobey
- Attendees: Bill Sobey, Rebecca Lee, Kasia Misztowt, Jayson Style

## Context
Catch up / discussion on DOM and VOM. Preference is to meet in person if possible; otherwise use Teams.

## Links
- Teams meeting link (from calendar invite): https://teams.microsoft.com/meet/32299506017200?p=xq69jPv1Cf7eXfoWqW

## Summary
Discussion covered the current DOM/VOM state (highly manual call-centre scripts + tariff spreadsheets), the work done to remaster source material and define test suites, and a working Ruby prototype demonstrating both DOM (digital) and VOM (agent) flows backed by the same decision engine.

Key themes:
- Simplified service design: triage -> confirmation engine / clearing engine, with warm-transfer outliers (accommodation, withdraw/deferral, international, postgraduate).
- Tariff-driven decisioning (near-miss thresholds, cross-sell/upsell, course-specific conditions) and the need to agree the operational source-of-truth for tariffs for 2026.
- Stakeholder roadshow now underway (Jane Chaffer next; Ellie/Ruth early next week) and the dependency on finishing enquiry form work before focusing on the Salesforce object + integration.

## Key Discussion Points
- Definitions: DOM/VOM = Digital Offer Making / Verbal Offer Making indicators and workflows for Clearing/Confirmation.
- Current pain (ground zero): Call-centre operations rely on a dense Word call script plus a messy "lowest tariff" Excel workbook with inconsistent schemas, plus manual note-taking and repeated data entry into Salesforce.
- Work completed so far:
  - Remastered a set of key Clearing/Confirmation reference artefacts from SharePoint into Markdown to make them searchable and usable for implementation/testing.
  - Built test suites/acceptance criteria covering 14 caller types, ~30 outcomes, and additional open requirements (predicted vs achieved grades, year-of-entry/deferral routing, cross-sell/upsell).
  - Rationalised the flow down to a clearer service design: triage -> confirmation engine / clearing engine, with warm-transfer outliers (accommodation, withdraw/deferral, international, postgraduate).
- Prototype state (Ruby): Demonstrated a working app with:
  - DOM user journey (self-serve offer decisioning using clearing tariff + course rules).
  - VOM "agent view" that dynamically updates the call script as the handler progresses through the same underlying flow.
  - Support tooling such as a tariff "cheat sheet" for converting grades into points.
  - A path to near-real-time analytics based on step-by-step form traversal.
- Dependencies + data provenance: Tariff/availability data remains a key dependency. The working assumption is a 2026 "must ship" mitigation (e.g., governed file import) in case SITS automation is not ready.

## Decisions / Agreements
- DOM and VOM will run in parallel for 2026 (no "full digital replacement").
- Stakeholder roadshow is the next phase (move from discovery to buy-in and delivery).

## Next Steps (Headline)
- Move from mock data to Salesforce sandbox-backed data and progress the Salesforce course object work once the enquiry form work is out of the way.
- Continue stakeholder demos (Jane Chaffer next; Ellie/Ruth to follow) and schedule a Rupert demo after half-term once the integration is credible.
