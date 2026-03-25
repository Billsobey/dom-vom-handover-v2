# Course Requirements Data Standard (DOM/VOM)

Last updated: 2026-03-17

## Purpose
Define a concise, app-safe standard for course requirement data so the UI and call-handler script can present clear, consistent content without redesign.

## Fields

### `gcse_requirements`
- Keep to one concise sentence where possible.
- Use consistent format: `GCSE grade X/Y in ...`.
- Remove internal operator instructions (for example: "refer to Academic", "update clearing enquiry").
- Prefer plain subject naming (for example: `English Language`, `Mathematics`).

### `entry_requirements`
- Store only applicant-facing additional requirements needed for confirmation checks.
- Do not store tariff summary lines as the core content for this field.
- Keep concise: up to 4 requirement statements, each capped to short sentence length.
- Use normalized phrases where possible:
  - `Interview required.`
  - `Portfolio required.`
  - `Audition required.`
  - `DBS check required.`
  - `Occupational Health clearance required.`
  - `Professional suitability declarations required.`
  - `Evidence of GCSE qualifications required.`
  - `Subject-specific requirement: ...`

## Content rules
- Remove internal process instructions and referral notes from applicant-facing copy.
- Keep the text suitable for both:
  - DOM users reading the screen.
  - VOM call handlers reading scripts to no-screen callers.
- Favor short, direct statements over long qualification lists.
- For very long subject lists, compress to concise wording such as `relevant subject(s)`.

## Why these standards
This standard reflects recurring patterns in University of Plymouth course pages and entry processes:
- Portfolio-led routes (Architecture/Fine Art).
- Audition/interview routes (Acting/health admissions processes).
- Health course screening checks (DBS + Occupational Health).
- Common GCSE baseline wording (English/Mathematics grade C/4).

## Reference sources (web)
- University of Plymouth: BA (Hons) Architecture (portfolio and digital portfolio requirement)
  - https://www.plymouth.ac.uk/courses/undergraduate/ba-architecture
- University of Plymouth: BA (Hons) Fine Art (portfolio requirement + GCSE wording)
  - https://www.plymouth.ac.uk/courses/undergraduate/ba-fine-art
- University of Plymouth: BA (Hons) Acting (course listing and entry context)
  - https://www.plymouth.ac.uk/courses/undergraduate/ba-acting
- University of Plymouth: BSc (Hons) Nursing (Adult Health) (interview, DBS, Occupational Health)
  - https://www.plymouth.ac.uk/courses/undergraduate/bsc-nursing-adult-health
- University of Plymouth: BSc (Hons) Nursing (Mental Health) (interview + screening requirements)
  - https://www.plymouth.ac.uk/courses/undergraduate/bsc-nursing-mental-health
- University of Plymouth: BSc (Hons) Paramedic Science (interview + screening requirements)
  - https://www.plymouth.ac.uk/courses/undergraduate/bsc-paramedic-science

## Implementation note
Normalization for this standard is implemented in:
- `app/services/lowest_tariff_reference.rb`

This means all rows imported from `Lowest_Tariff_Link.json` are processed consistently at import/seed time.
