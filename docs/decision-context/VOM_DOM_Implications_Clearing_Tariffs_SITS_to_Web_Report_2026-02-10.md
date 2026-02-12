---
title: "Implications Report: Clearing Tariffs (SITS -> Web) for DOM/VOM"
date: "2026-02-10"
audience: "DDE/Web, Admissions, SRS Support, Salesforce, Reporting"
scope: "Clearing tariffs display + eligibility usage for Clearing 2026"
source_folder: "Daily tracker/2026-02-10 - Tuesday/Tasks/SITS to Web Change Requests | Clearing Tariffs | Future Fees"
related_objectives: "Daily tracker/2026-02-09 - Monday/Tasks/Clearing_2026_Objectives.md"
email_context: "Thread excerpt provided by user (Lian Eveleigh, Clare Martin, Juliette Sodergren), 2026-02-10"
---

# High-level implications for VOM/DOM work (Clearing tariffs)

## Introduction (for Tom)
This note is a situation-awareness summary of recent conversations between the SRS project team and senior leadership in Marcoms about Clearing Tariffs, SITS -> web dependencies, and related delivery ownership for 2026.

The purpose is to highlight the implications for current DOM/VOM plans rather than restate full project history. The main concern is governance drift: if the work attracts additional senior stakeholders as active decision-makers, we risk slower decisions, reduced delivery autonomy, and increased friction against agreed timelines.

## Executive summary
The documents in `SITS to Web Change Requests | Clearing Tariffs | Future Fees` confirm Clearing Tariff is a first-class requirement for Clearing 2026 (course page display and DOM eligibility), but the preferred technical route (SITS -> Web automation via R2 integration) is unlikely to land by late July 2026.

API endpoint work is progressing, but it does not yet include tariff fields or delivery certainty to de-risk July 2026.

Implications for the DOM/VOM work we have already done:
- Our DOM/VOM approach assumes tariff and availability data may need manual import and governance. That mitigation is "must ship".
- Clearing Tariff is distinct from the UCAS Tariff displayed on course pages (fed from UNIT-e), so it must be applied and displayed in a phase-dependent way.
- The biggest unknown is system-of-record and distribution: where the Clearing Tariff used for DOM eligibility must live (Salesforce, CMS, or SITS).

## Current state and constraints (what the folder adds)
- R1 integration reality: SITS -> Web is currently limited to direct application links (via `POST /admin/api/sits_course_data`). UNIT-e remains the source for most course data and the UCAS Tariff shown on course pages (`courses.new_ucas_tariff`).
- SITS endpoint work is in progress: `POST /admin/api/sits_course_data` ingests course instance data into `sits_course_data`. The remaining gaps are tariff fields and update cadence (batch vs near real-time), which drives when we can reduce reliance on UNIT-e and support a Clearing Tariff distribution path.
- Clearing is effectively CMS-driven today. A UNIT-e clearing feed exists but is not used; the "in clearing" signal is managed manually.
- Clearing Tariff is already modelled in the CMS eligibility tool (`CourseEligibility.clearing_tariff`), which gives an interim operational source.
- Timing risk: SRS Support does not expect automated SITS -> Web Clearing Tariff to be ready by July 2026; Plan B is a file/import process.
- Policy pressure remains: the change request positions SITS as the preferred source of truth and references an "Offer Library" dataset that may need exposing via API/integration.

## Update from email context (Tuesday 10 February 2026)
The email thread adds a key constraint on the SITS -> web path for 2026:
- Scope not yet confirmed; may jeopardise SRS integration go-live ("hold fire").
- Dependency re-stated: Juliette Sodergren reiterates Clearing Tariff (and future fees) requires the R2 SITS -> web integration step first, and recommends confirming the R2 timeline with Rachel Hurley. Change requests: UPNSP-12506 (Clearing Tariff) and UPNSP-12507 (Future fees).

## Implications for DOM (Digital offers made)
- The eligibility engine and tariff calculator work remains structurally valid.
- For 2026, data provenance becomes a top dependency: DOM must accept a governed operational source (file import or CMS-managed), support late-cycle changes, and record the tariff value used at decision time.
- A key decision is still open: whether DOM eligibility is expected to be surfaced/owned in Salesforce, or elsewhere. That choice dictates where tariffs must be stored and what DOM reads at runtime.

## Implications for VOM (Verbal offers made)
- VOM can tolerate manual reference data, but only with a clean workflow.
- If 2026 uses a file-based tariff source, VOM mode should read the same dataset as DOM and the audit trail should record the tariff value presented at decision time.

## Implications for course pages (web)
- The course page currently has a UNIT-e-fed UCAS Tariff; the new requirement adds a distinct Clearing Tariff that must be displayed at the right time.
- Delivering "Clearing tariff visible" on course pages in July/August 2026 may require a manual import workflow.

Operationally, this means:
- The course page work should treat Clearing Tariff as a phase-dependent overlay, not a replacement of UCAS Tariff.
- The system needs a stable identifier to map tariffs to courses (course code / admissions code + sequence / whatever the Offer Library uses). This mapping risk is the real failure mode.

## Implications for Salesforce and reporting
- Salesforce is explicitly called out as a downstream system, and reporting is a key driver (compare standard vs clearing tariffs and measure impact).
- Persist the tariff used per enquiry/offer (and dataset/version) so reporting and audit are defensible.

## What this means for `Clearing_2026_Objectives.md`
The objectives doc is directionally consistent, but Clearing Tariff needs to be treated as a top-tier dependency with an explicit 2026 interim plan:
- Keep SITS as the end-state source of truth.
- For 2026, assume a quality-checked operational dataset (file import or CMS-managed) feeds course pages (phase-dependent), DOM eligibility, VOM mode, and reporting fields.

## Recommended next actions (high leverage)
1. Decide the 2026 operational source for Clearing Tariff (file import vs CMS entry vs Salesforce entry), and assign an owner and QA process.
2. Define the course identifier mapping used by that dataset and confirm it matches what the DOM/VOM app and course pages use.
3. Treat SITS -> web R2 automation and payload changes as "best effort for 2026" unless scope and delivery dates are explicitly confirmed; plan around the Plan B.
4. Ensure DOM/VOM persistence captures the tariff value used at decision time, to support audit and reporting.
5. Align Salesforce reporting requirements early: what fields are needed to analyse standard vs clearing tariff differences and outcomes.
6. Confirm the R2 SITS -> web timeline and scope decision with the integration stakeholders (Rachel Hurley for web/R2 and the SRS go-live owners), referencing UPNSP-12506 and the go-live risk raised in the email thread.
