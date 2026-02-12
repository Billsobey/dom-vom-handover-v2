---
title: "SRS Support - Analysis - Clearing Tariff on Web and for Digital Offers Made eligibility"
source_file: "SRS Support - Analysis - Clearing Tariff on Web and for Digital Offers Made eligibility.docx"
remastered_date: "2026-02-10"
author: "Juliette Sodergren"
last_editor: "Bill Sobey"
created: "2026-02-10 12:05:00 +0000"
last_modified: "2026-02-10 12:05:00 +0000"
---

# SRS Support - Analysis - Clearing Tariff on Web and for Digital Offers Made eligibility

## Source Metadata
- Path: `Daily tracker/2026-02-10 - Tuesday/Tasks/SITS to Web Change Requests | Clearing Tariffs | Future Fees/SRS Support - Analysis - Clearing Tariff on Web and for Digital Offers Made eligibility.docx`
- Type: Office Open XML format
- Size: 64322 bytes
- Extracted text length: 5454 characters

## Notes
- This markdown was produced from the DOCX text layer via macOS `textutil`.
- Any embedded images, shapes, or complex tables may not fully survive text extraction.

## Content

Change Request Analysis
## SRS Support Team

Publish Clearing Tariff on UoP Website; and inform eligibility criteria for Digital Offers Made (DOMs) for Clearing 2026


Author: Juliette Sodergren
Version: 0.1
Date: 03/02/2026
Status: Draft
## File
SRS Support Team - Analysis - Clearing Tariff on Web and for Digital Offers Made eligibility
## SharePoint Site: BAU1 Teams folder

Contents
### 2    Document Purpose    2
### 3    References    2
### 4    Original Requirement    3
### 5    Snapshot Analysis    3
### 5.1    Clearing Tariffs published on web    3
### 5.2    Eligibility checker for Digital Offers Made (DOMs)    4
### 6    Fulfilling the original requirement    4
### 6.1    Required for both Web and Digital Offers Mades eligibility criteria checking    4
### 6.2    Only required for display of Clearing Tariff on web    5
### 6.3    Only required for eligibility checker for Digital Offers Made    5
### 7    Next steps    5

## THIS DOCUMENT CONTAINS 5 PAGES INCLUDING THE COVER PAGE

## Document Purpose

Initial analysis into fulfilling the Change Request to assess complexity and required stakeholder input. It aims to determine key constraints prior to submitting to the Prioritisation Group.

References
Item
Description
SRS Implementation Support - Interim Change Request - Clearing Tariff on Web and Salesforce.docx
Change Request from Clare Martin
R1 Integration - Website - SITS and UNIT-e mapping - 02022026
AS-IS SITS to Web and UNIT-e to Web integration
UPNSP-4632 INT - Website Integration - Release 1
JIRA Epic for Release 1 integration with web (limited to Direct Application links)
UPNSP-8988 INT - Website - R2
JIRA Epic for all remaining work to transition integration to web from UNIT-e to SITS.
## Original Requirement

Addition of a Clearing Tariff field against each UG course in SITS
to enable feed to website for display on course pages;
and use in eligibility checker for Digital Offers Made (DOM) in Clearing 2026.

Snapshot Analysis
## Clearing Tariffs published on web


## Figure 1 - Steps required to achieve Clearing Tariffs on web 2026

For 2026, it is unlikely that display of the Clearing Tariffs by approx. end July using SITS data automatically populating the web will be delivered in time. Refer the heading, 'Fulfilling the original requirement' to explain the steps and constraints behind this initial analysis.
Most notably, the R2 integration from SITS to Web, requiring the original delivery date being brought forward by at least 1 month, to facilitate the implementation of Clearing Tariffs. This would put additional downward pressure on the project and is unlikely to be achieved.
Plan B - If SITS to Web automation isn't achievable for 2026, we recommend a conversation directly with the Web team to see if a file import would be acceptable.
## Eligibility checker for Digital Offers Made (DOMs)

We require further information for the 'eligibility checker' for Digital Offers Made (DOMs), to understand whether that needs to be available in SSRS or Salesforce.

Plan B - if this can't be automated in time using SITS data, investigate the possibility to use the agreed, quality checked file of Clearing Tariffs as a reference document when making decisions.

## Fulfilling the original requirement

## We have split out the fulfilment of the two parts of this requirement into
- Steps common to both and constraints
- Steps required for publishing Clearing Tariffs on the web from SITS
- Steps required to inform the Digital Offer Made eligibility criteria using the Clearing Tariff

## Required for both Web and Digital Offers Mades eligibility criteria checking


Step
Constraint
1
Clearing Tariffs for all UCAS courses to be agreed and made available in a standard, consistent and quality checked file format.
Timing may vary each year.
Quality checks are vital to ensure we catch errors at source.
2
Clearing Tariffs to be uploaded to SITS for all UCAS courses.
Not clear who will be asked to do this and if they have capacity.
Bear in mind the time of year constraints; and for 2026 staff being drawn into troubleshooting R2 go-live-preparation including mass quality checks.


## Only required for display of Clearing Tariff on web


Step
Constraint
1
## Pre-requisite integration of SITS to Web for Courses in place (instead of UNIT-e to web)

To be delivered by SRS Project Release 2.
It is unlikely that at the time of the Clearing Tariffs being known (end July?) that this will be in place, unless informed otherwise by project.
Project to ensure the payload excludes clearing tariffs, for future proofing.
2
SITS to Web to include Clearing Tariffs (this requirement)
Requires R2 web integration to be in place first.


## Only required for eligibility checker for Digital Offers Made


Step
Constraint
1
SITS Clearing Tariff information made available to ?
Unknown whether this is to be made available to SSRS?
Will DOMs follow the same reporting as Verbal Offer Made (VOM) reports in SSRS? In which case TIS will need to be involved to build them, based on the SITS source date.
2
SITS Clearing Tariff information to be made available to Salesforce?
## Will this information be stored on the

## Next steps

Requestor to work with Web Team to assess possibility of delivering the Clearing Tariff direct to the web team for upload whilst SITS isn't integrated to the web for Clearing 2026.
Requestor to provide input into where the eligibility for Digital Offers Made needs to be surfaced, and if a reference document (the agreed and quality checked Clearance Tariffs) can be used for Clearing 2026.
## End
