module VomScriptHelper
  VOM_SCRIPTS = {
    # --- Triage Phase ---
    'clearing/start' => "
### **INTRODUCTION**

> Good morning/afternoon, thank you for calling the University of Plymouth Clearing Hotline.
> My name is **[Your Name]**.
>
> **Can I start by taking your full name, please?**
\n> Thank you, **[Name]**. And just to ensure we route you correctly, are you calling from the UK today, or are you an international student?
",

    'clearing/triage_residency' => "
### **RESIDENCY CHECK**

> Before we continue, please confirm where you normally live.
\n> If you're in the UK, we'll continue straight away.
\n> If you're outside the UK, I'll transfer you to our International Admissions team who can support you.
",

    'clearing/triage_main' => "
### **TRIAGE**

> Thanks, **[Name]**. How can I help you today?
\n> [INSTRUCTION] Use the response that matches their enquiry:
\n> Checking status: \"No problem, I'll check your application status for you now.\"
\n> Applying: \"That's great, I can help you start a Clearing application now.\"
\n> Changing course: \"I can transfer you to Admissions for course-change support.\"
\n> Deferring: \"I can transfer you to Admissions for deferral guidance.\"
\n> Withdrawing: \"I can explain the quickest UCAS route to withdraw.\"
\n> Accommodation: \"I can transfer you to our Accommodation team.\"
",

    'clearing/international_exit' => "
### **INTERNATIONAL APPLICANT**

> As you are an international applicant, your application will need to be handled by our specialist International team.
\n> They are the experts on visa and entry requirements and will be able to support you best.
\n> I can connect you to them directly now if you wish?
\n> Alternatively, you can call them on **+44 (0)1752 585858** at a time that suits you.
",

    'clearing/withdrawal_info' => "
### **WITHDRAWAL ADVICE**

> You actually don't need to wait on the phone to process your withdrawal.
\n> The quickest way to do this is via your **UCAS Hub**.
\n> You just need to log in and select either **'Decline my place'** or **'I no longer wish to go to university'**. 
\n> Is there anything else I can assist you with today?
",

    'clearing/change_course_info' => "
### **CHANGE OF COURSE**

> I can certainly help with that. I'm going to transfer you to our Admissions team, as they need to discuss the specific course capabilities with you.
\n> Please hold for just a moment while I connect you.
\n> [INSTRUCTION] Warm transfer to Admissions.
",

    'clearing/accommodation_info' => "
### **ACCOMMODATION**

> No problem. I'm going to connect you to our Accommodation team who can advise on rooms, booking windows, and next steps.
\n> Please hold for just a moment while I transfer you.
\n> [INSTRUCTION] Warm transfer to Accommodation.
",

    'clearing/deferral_info' => "
### **DEFERRALS**

> I can help with that. Deferral requests need to be reviewed by our Admissions team.
\n> Please hold for just a moment while I transfer you.
\n> [INSTRUCTION] Warm transfer to Admissions.
",

    # --- ID Check Phase ---

    'status_check/index' => "
### **IDENTITY CHECK**

> To check your application status, do you have your **10-digit UCAS Personal ID number**?
\n> If yes, please read it out and confirm your **date of birth** so I can verify your record.
\n> If not, we can continue with a new enquiry instead.
",

    'status_check/index_error' => "
### **IDENTITY CHECK — CHECK DETAILS**

> Thanks for bearing with me - we can sort this together.
\n> The on-screen message says: **{{LOOKUP_ERROR_MESSAGE}}**
\n> {{LOOKUP_ERROR_DIALOGUE}}
\n> [INSTRUCTION] {{LOOKUP_ERROR_INSTRUCTION}}
",

    'status_check/index_no_ucas' => "
### **NO UCAS ID AVAILABLE**

> Thank you for confirming that you don't have a UCAS Personal ID available.
\n> Before starting a new enquiry, I'll quickly check if we can find your existing record another way.
",

    'status_check/verification' => "
### **ALTERNATIVE VERIFICATION**

\n> Before we start a new enquiry, I can quickly check whether we already hold a matching record for you.
\n> Please choose one route:
\n> - **Email route:** the email address you've used with us before.
\n> - **SRN route:** your Student Reference Number (SRN), plus your date of birth.
\n> You only need one route.
\n> If you don't have either an email address or SRN with us, select that option and we'll continue straight to a new Clearing enquiry.
",

    'status_check/verification_error' => "
### **ALTERNATIVE VERIFICATION — CHECK DETAILS**

> Thanks for your patience - we'll go step by step.
\n> The on-screen message says: **{{LOOKUP_ERROR_MESSAGE}}**
\n> {{LOOKUP_ERROR_DIALOGUE}}
\n> [INSTRUCTION] {{LOOKUP_ERROR_INSTRUCTION}}
",

    'status_check/email_verification' => "
### **EMAIL CODE VERIFICATION**

> Thanks. We've sent a 4-digit verification code to the email address provided.
\n> Please ask the caller to read the code back to you.
\n> For this prototype, the successful verification code is **1111**.
\n> If the caller has not received the code, select **Resend code**.
\n> If needed, you can choose another verification method or skip to a new Clearing enquiry.
",

    'status_check/email_verification_invalid' => "
### **EMAIL CODE VERIFICATION — INVALID CODE**

> That code didn't match.
\n> Please ask the caller to check their email and read the 4-digit code again.
\n> For this prototype, the successful verification code is **1111**.
\n> If needed, select **Resend code**, choose another method, or skip to a new Clearing enquiry.
",

    'status_check/email_verification_resent' => "
### **EMAIL CODE VERIFICATION — CODE RESENT**

> I've resent the verification code now.
\n> Please ask the caller to check their inbox and read the 4-digit code back to you.
\n> For this prototype, the successful verification code is **1111**.
",

    'status_check/index_invalid' => "
### **IDENTITY CHECK — INVALID FORMAT**

> That reference number doesn't look complete yet.
\n> A **UCAS Personal ID** should be a **10-digit number** with no spaces or hyphens.
\n> Could you please read that number out again from your **UCAS Hub** or UCAS email?
\n> If you don't have a UCAS number after all, let me know and we can decide the next best route together.
",

    'status_check/index_not_found' => "
### **IDENTITY CHECK — NO MATCH FOUND**

> I can't find a record matching that UCAS Personal ID just yet.
\n> Let's double-check the number together first in case a digit has been entered incorrectly.
\n> If you can, please re-enter the UCAS number and try again.
\n> If you don't actually have a UCAS number, select that option and we'll continue with a new enquiry instead.
",

    'status_check/admissions_support' => "
### **ADMISSIONS TRANSFER**

> Thanks for confirming that you do have a UCAS number, even though it isn't matching here.
\n> The next best step is for me to warm transfer you to our Admissions team so they can review the record manually.
\n> They can check UCAS matching issues, identity mismatches, and any application exceptions with you directly.
\n> Please hold for a moment while I connect you.
\n> [INSTRUCTION] Warm transfer to Admissions.
",

    'status_check/admissions_support_no_vacancies' => "
### **ADMISSIONS TRANSFER — NO ALTERNATIVE VACANCIES**

> Thanks for waiting. This course currently has no viable alternative vacancies in the digital cross-sell route.
\n> The best next step is for me to warm transfer you to Admissions so they can review wider options with you directly.
\n> They can discuss course-family alternatives and advise on immediate next steps.
\n> Please hold for a moment while I connect you.
\n> [INSTRUCTION] Warm transfer to Admissions.
",

    'status_check/show' => "
### **APPLICATION STATUS**

> Thank you for those details. I've successfully found your record on our system.
\n> Let me just bring up your application status...
\n> [INSTRUCTION] Read the status shown on screen and use the matching status script.
",

    # --- Application Phase ---

    'clearing/level_select' => "
### **LEVEL OF STUDY**

> Okay, let's get a new application started for you.
\n> If we already have this right from your previous details, it will be shown as: **{{LEVEL_LABEL}}**.
\n> Are you looking to study an **Undergraduate** degree (like a BSc or BA) or are you interested in a **Postgraduate** course?
",

    'clearing/pg_exit' => "
### **POSTGRADUATE**

> Thank you for your interest. Our digital clearing service is currently designed for Undergraduate courses only.
\n> However, our Admissions team would be delighted to help you with a Postgraduate enquiry.
\n> I can connect you to them directly now if you wish?
\n> Alternatively, you can give them a call on **+44 (0)1752 585858** at a time that suits you.
",

    'clearing/course_select' => "
### **COURSE SELECTION**

> You're currently on the **{{LEVEL_LABEL}}** route.
\n> Which course are you interested in studying with us at Plymouth?
\n> Take your time, and tell me the exact course title so I can select the right option.
",

    'clearing/no_vacancies' => "
### **COURSE FULL - ALTERNATIVE OPTIONS**

> I'm sorry, **{{UNAVAILABLE_COURSE_NAME}}** currently has no vacancies in Clearing.
\n> I can still help you today by checking a closely related course that does have places available.
\n> The options I can offer are:
\n{{CROSS_SELL_OPTIONS_DIALOGUE}}
\n> Which of these would you like me to continue with?
\n> If you'd prefer, we can go back and do a full course search instead.
",

    'clearing/top_up_info' => "
### **TOP-UP COURSE GUIDANCE**

> A top-up route is usually for applicants who already hold a relevant **Level 5 qualification** such as an HND or foundation degree.
\n> At Plymouth, top-up entry is course-specific and reviewed by Admissions against previous study and subject match.
\n> If the caller wants to explore this option now, direct them to the top-up courses page and offer Admissions contact support on **+44 (0)1752 585858**.
",

    'clearing/pharmacy_exit' => "
### **PHARMACY EXCEPTION**

> For Pharmacy applications, we partner with the **University of Bath** for the MPharm route.
\n> The official contact route is:
\n> - Course enquiries: **+44 (0)1225 386106**
\n> - Undergraduate Selection: **+44 (0)1225 383019**
\n> - Email: **admissions@bath.ac.uk**
\n> Would you like me to repeat those details for you before we continue?
",

    'clearing/medicine_exit' => "
### **COURSE UNAVAILABLE**

> I'm afraid we cannot process applications for Medicine or Dentistry over this general Clearing hotline.
\n> You will need to speak to our specialist Admissions team for advice on these programmes.
\n> I can connect you to them directly now if you wish?
\n> Alternatively, you can call them on **+44 (0)1752 585858**.
",

    'clearing/grade_input' => "
### **QUALIFICATIONS**

> Thanks. I can see we're checking **{{COURSE_CONTEXT}}** on the **{{LEVEL_LABEL}}** route.
\n> To check your eligibility for this course, I just need to capture your current tariff points.
\n> **Could you confirm your total UCAS Tariff points?**
\n> If you don't know the total, that's not a problem. If you tell me your grades, we can work it out together.
\n> [INSTRUCTION] Enter the tariff points once confirmed.
",

    'clearing/entry_requirements' => "
### **ADDITIONAL ENTRY REQUIREMENTS**

> Thank you. We're checking **{{COURSE_CONTEXT}}** on the **{{LEVEL_LABEL}}** route, with tariff points entered as **{{TARIFF_POINTS}}**.
\n> I now need to confirm whether you meet the additional entry requirements shown on screen.
\n> Please confirm whether these requirements have been achieved.
\n> The additional qualifications currently shown are:
\n{{ADDITIONAL_QUALIFICATIONS_DIALOGUE}}
\n> I'll go through each requirement with you, and you can answer yes or no.
",

    'clearing/ucas_lookup' => "
### **OFFER MADE — CAPTURING DETAILS**

> I'm delighted to let you know that you have been made a **Digital Offer** for **{{COURSE_NAME}}**.
\n> To complete this and send you a confirmation email, do you have your **10-digit UCAS Personal ID** to hand?
\n> This is the reference number on your UCAS correspondence.
\n> If you have it, I'll search for your record now.
\n> If you don't have it with you, that's fine — I can continue by taking your details manually.
",

    'clearing/ucas_lookup_no_ucas' => "
### **UCAS CHECK SKIPPED**

> Thanks for confirming earlier that you don't have a UCAS Personal ID.
\n> I'll continue by taking your details manually so we can complete the offer capture.
",

    'clearing/ucas_lookup_invalid' => "
### **UCAS ID CHECK — INVALID FORMAT**

> It looks like that UCAS Personal ID isn't in the right format yet.
\n> It should be a **10-digit number** with no spaces or hyphens.
\n> Could you please read that number out again from your **UCAS Hub** or UCAS email?
\n> If you don't have a UCAS number available, let me know and I can continue by taking your details manually.
",

    'clearing/ucas_lookup_not_found' => "
### **UCAS ID CHECK — NO MATCH FOUND**

> I can't find a record matching that UCAS Personal ID just yet.
\n> Let's first double-check the number together to make sure it has been entered correctly.
\n> If you definitely have a UCAS number and it still doesn't match, we can try again once more.
\n> If you don't have a UCAS number available after all, that's fine — I can continue by taking your details manually instead.
",

    'clearing/offer_complete_confirm' => "
### **RECORD FOUND — CONFIRMING DETAILS**

> Great news — I've found your record on our system.
\n> Can I just confirm a few details with you?
\n> - **Name:** {{FULL_NAME}}
\n> - **Email:** {{EMAIL}}
\n> - **Mobile:** {{MOBILE}}
\n> Is all of that correct, or would you like me to update anything now?
\n> Perfect. I'll send your confirmation email to **{{EMAIL}}** now.
",

    'clearing/offer_complete_new' => "
### **NEW RECORD — COLLECTING DETAILS**

> No problem — I'll just take a few details to set you up on our system.
\n> Firstly, can I take your **full name** exactly as it appears on your UCAS application?
\n> And your **date of birth**?
\n> What is the best **email address** to send your confirmation to?
\n> And a **mobile number** we can reach you on if needed?
\n> Thank you. I'm just creating your record now...
",

    'clearing/offer_complete' => "
### **OFFER COMPLETE — CONFIRMATION SENT**

> That's all done. Your enquiry reference is **{{ENQUIRY_ID}}**.
\n> I've sent a confirmation email to **{{EMAIL}}** — please read this carefully.
\n> **Important:** To secure your place, you must now apply through your **UCAS Hub** as soon as possible.
\n> Our institution code is **P60** and the course code is **{{COURSE_CODE}}**.
\n> Courses can fill up quickly during Clearing, so please don't delay.
\n> Is there anything else I can help you with today?
",

    'clearing/result_offer' => "
### **DIGITAL OFFER CONFIRMED**

> Great news — your digital offer for **{{COURSE_NAME}}** is now confirmed.
\n> Your enquiry reference is **{{ENQUIRY_ID}}**, and confirmation has been sent to **{{EMAIL}}**.
\n> The next important step is to submit this choice in your **UCAS Hub** as soon as possible.
\n> Before we finish, please make sure you note these details:
\n> Our institution code is **P60**.
\n> Your course code is **{{COURSE_CODE}}**.
\n> In Clearing, only one UCAS choice can be active at a time.
\n> Until UCAS sends us the submitted application, we cannot progress this offer further.
\n> Do you have any questions about these next steps?
"
  }

  VOM_OUTCOME_SCRIPTS = {
    'VERBAL_OFFER_MADE' => "
### **VERBAL OFFER - PLACE CONFIRMATION**

> **Great news.** 
> As there are currently vacancies on this course and the information you have provided meets our requirements, **I am very happy to be able to make you a verbal offer for a place on this course.**
\n> The next important step is for you to make an application through your **UCAS Hub** as soon as possible.
\n> Please remember that courses become full very quickly in Clearing and, in fairness to others, we cannot give you a formal decision until we have received your application from UCAS.
\n> Please be aware that in Clearing you can only apply for one course at a time via UCAS, and you will not be able to make another application until a decision has been made on your current application.
\n> Until you submit the application through UCAS, your application to the University of Plymouth will not progress any further than this call.
\n> **Our Institution Code is P60.**
\n> **The Course Code is {{COURSE_CODE}}.**
\n> **Do you have any questions about the next steps?**
",
    'DIGITAL_OFFER' => "
### **VERBAL OFFER - PLACE CONFIRMATION**

> **Great news.** 
> As there are currently vacancies on this course and the information you have provided meets our requirements, **I am very happy to be able to make you a verbal offer for a place on this course.**
\n> The next important step is for you to make an application through your **UCAS Hub** as soon as possible.
\n> Please remember that courses become full very quickly in Clearing and, in fairness to others, we cannot give you a formal decision until we have received your application from UCAS.
\n> Please be aware that in Clearing you can only apply for one course at a time via UCAS, and you will not be able to make another application until a decision has been made on your current application.
\n> Until you submit the application through UCAS, your application to the University of Plymouth will not progress any further than this call.
\n> **Our Institution Code is P60.**
\n> **The Course Code is {{COURSE_CODE}}.**
\n> **Do you have any questions about the next steps?**
",
    'INTERVIEW_NEEDED' => "
### **INTERVIEW REQUIRED**

> Thank you for expressing your interest in this course.
> You do meet our academic requirements, but this specific course requires a short **interview** (or professional values check) before we can release an offer.
\n> I'm going to transfer you to our Admissions Tutor who will check your details and talk you through the interview process.
\n> Please hold the line for me.
",
    'INTERVIEW_REQUIRED' => "
### **INTERVIEW REQUIRED**

> Thank you for expressing your interest in this course.
> You do meet our academic requirements, but this specific course requires a short **interview** (or professional values check) before we can release an offer.
\n> I'm going to transfer you to our Admissions Tutor who will check your details and talk you through the interview process.
\n> Please hold the line for me.
",
    'PORTFOLIO_NEEDED' => "
### **PORTFOLIO / AUDITION REQUIRED**

> Thank you for your interest in **{{COURSE_NAME}}**.

> I'm pleased to say that based on your qualifications, you meet our academic entry requirements. That's a really positive start.

> However, this particular course requires us to see a **portfolio of your work** (or in some cases an audition) before we can make a final offer.

> This is standard for all applicants to creative courses — it helps our academics understand your creative potential and make sure the course is the right fit for you.

> **What happens next:**
> 1. Our admissions team will be in touch within the next few days with details on how to submit your portfolio
> 2. You'll have clear guidance on what to include and the format we accept
> 3. Once submitted, an academic will review your work and we'll let you know the outcome as quickly as possible

> In the meantime, I'd encourage you to start gathering examples of your best work.

> **Do you have any questions about the portfolio process I can answer for you today?**
",
    'NON_VERBAL_OFFER' => "
### **NON-VERBAL OFFER**

> Thank you for expressing your interest.
> You meet the tariff requirement, but additional entry requirements still need to be reviewed before we can make a final decision.
\n> I'm going to refer your details to our Admissions team now.
\n> They will review your broader application and let you know if they wish to proceed.
\n> Please hold while I consult with them.
",
    'REFERENCE_HOLD' => "
### **NON-VERBAL OFFER**

> Thank you for expressing your interest.
> You meet the tariff requirement, but additional entry requirements still need to be reviewed before we can make a final decision.
\n> I'm going to refer your details to our Admissions team now.
\n> They will review your broader application and let you know if they wish to proceed.
\n> Please hold while I consult with them.
",
    'COURSE_CLOSED' => "
### **COURSE NOW FULL**

> Thank you for your interest in **{{COURSE_NAME}}**.

> Unfortunately, I have to let you know that this course is now **full** for September entry. I'm really sorry — I know that's disappointing news.

> Courses do fill very quickly during Clearing, and this is one of our most popular programmes.

> **However**, I don't want you to give up on Plymouth just yet. We have some excellent alternative courses in the same subject area that still have places available.

> Let me tell you about your options:

> **{{CROSS_SELL_OPTION_1}}** — This is a closely related course that shares many of the same modules in the first year.

> **{{CROSS_SELL_OPTION_2}}** — Another strong option with similar career prospects.

> Would you like me to check whether you meet the entry requirements for any of these courses?

> **Alternatively**, if your heart is set on the original course, I can check whether deferrals to September 2027 are being accepted. Would that be of interest?
",
    'UPSELL_OPPORTUNITY' => "
### **EVEN BETTER NEWS — DIRECT ENTRY OPPORTUNITY**

> I've got some **really positive news** for you!

> You originally enquired about our **Foundation Year** programme, which is designed for students who may need some additional preparation before starting their degree.

> However, looking at your qualifications, I can see that you actually **exceed** the requirements for the Foundation Year.

> This means you may be eligible for **direct entry** to the full three-year degree programme: **{{UPSELL_COURSE_NAME}}**.

> Going directly into the degree course means:
> * You could **graduate a year earlier**
> * You would **save a year's tuition fees and living costs**
> * You'd be joining the main cohort of degree students from day one

> Of course, some students do prefer to take the Foundation Year even when they don't strictly need it — perhaps to build confidence or to make sure they're fully prepared. That's absolutely fine too.

> **What would you like to do?**
> * Would you like me to proceed with an offer for the **full degree** (**{{UPSELL_COURSE_CODE}}**)?
> * Or would you prefer to keep the **Foundation Year** option?

> There's no wrong answer here — it's entirely about what feels right for you.
",
    'REFER_ADMISSIONS' => "
### **SPECIALIST REVIEW REQUIRED**

> Thank you for providing all that information.

> Your application is a little bit outside of our standard Clearing criteria, which means I'm not able to make an immediate decision on the call today.

> **Please don't worry** — this doesn't mean anything negative about your application. It simply means we need to involve our specialist Admissions team to review your details properly.

> This might be because:
> * You have qualifications we don't see every day
> * There's something unique about your circumstances that needs careful consideration
> * The course requires additional checks before we can proceed

> **What happens next:**
> I'm going to refer your details to our Admissions team right now. One of the following will happen:
> 1. They may call you back directly to discuss your application
> 2. Or they may email you with a decision and next steps

> We aim to get back to you within **24 hours** during Clearing, often much sooner.

> Can I just confirm you are happy to be contacted on **{{CONTACT_PHONE}}** or **{{CONTACT_EMAIL}}**?

> **Is there anything else I can help you with while we're on the call?**
",
    'REJECT' => "
### **UNABLE TO OFFER**

> I've reviewed your qualifications against the entry requirements for **{{COURSE_NAME}}**, and I'm sorry to say that you don't quite meet our minimum requirements for this particular course at this time.

> I know this isn't the news you were hoping for, and I'm genuinely sorry.

> **However**, I don't want this to be the end of your journey with Plymouth...

> [INSTRUCTION] If cross-sell options are available, use this wording:
\n> I can see that we have some related courses that might be a great fit for you. Let me tell you about an option now.

> **{{CROSS_SELL_OPTION_1}}** — This course has similar subject matter and a slightly lower entry requirement.

> Would you like me to check your eligibility for one of these alternatives?

> [INSTRUCTION] If no alternatives are listed, use this wording instead:
\n> You could also consider our **Foundation Year programmes**, which are designed to prepare you for degree-level study.

> Would you like me to tell you more about the Foundation Year options we have available?
"
  }

  VOM_OUTCOME_STATE_SCRIPTS = {
    'eligible_can_proceed' => "
### **ELIGIBLE — CAN PROCEED**

> Great news — based on your tariff points, you're eligible to apply for **{{COURSE_NAME}}**.
\n> I can now capture contact details so we can prepare your digital offer.
\n> [INSTRUCTION] Select **Complete your details**.
",
    'eligible_upsell' => "
### **ELIGIBLE — DIRECT ENTRY OPPORTUNITY**

> Based on your tariff points, you may be eligible for direct entry rather than the foundation route.
\n> I can explain both options, and then we'll continue with your preferred route.
\n> [INSTRUCTION] Confirm the selected route and continue.
",
    'eligible_evidence_required' => "
### **ELIGIBLE — EVIDENCE REQUIRED**

> You meet the tariff requirement, but we still need Admissions to review additional evidence before we can complete an offer.
\n> This could include interview, portfolio, or related requirements.
\n> [INSTRUCTION] Direct to Admissions on **+44 1752 585858**.
",
    'requirement_barrier' => "
### **REQUIREMENT BARRIER**

> You've met the tariff requirement, but additional entry requirements are not yet confirmed.
\n> Admissions need to review this before any offer can proceed.
\n> [INSTRUCTION] Direct to Admissions on **+44 1752 585858**.
",
    'refer_admissions' => "
### **REFER TO ADMISSIONS**

> This course requires an Admissions team review and cannot be progressed as a direct digital offer from this screen.
\n> Please transfer the caller to Admissions to continue the enquiry.
\n> [INSTRUCTION] Direct to Admissions on **+44 1752 585858**.
",
    'not_eligible_downsell' => "
### **FOUNDATION ROUTE — CAN PROCEED**

> You're not eligible for the standard degree route today, but you can proceed on a foundation pathway.
\n> You're eligible to apply for **{{FOUNDATION_ROUTE_NAME}}**.
\n> The foundation route includes an extra preparatory year before progression to the full degree.
\n> [INSTRUCTION] Select **Choose foundation route**.
",
    'not_eligible_related_foundation' => "
### **ALTERNATIVE FOUNDATION ROUTES AVAILABLE**

> The selected course is currently closed for this intake.
\n> I can offer alternative related courses that still have places available.
\n> Let's go through those options now and continue with your preferred course.
",
    'not_eligible_alternative_foundation' => "
### **ALTERNATIVE FOUNDATION ROUTES AVAILABLE**

> You're not eligible for the selected course route right now.
\n> I can offer alternative courses and check those with you now.
\n> We'll continue with the option you prefer.
",
    'not_eligible_foundation' => "
### **NOT ELIGIBLE — NO VIABLE ROUTE**

> We can't progress this enquiry on the selected course, and there are no suitable alternatives available in this flow.
\n> You can review other course options and start a new search if you'd like to continue.
\n> [INSTRUCTION] Select **Start over**.
"
  }.freeze

  STATUS_SCRIPTS = {
    'DOM_VOM_OFFERED' => "
### **DOM/VOM INVITATION IN PLACE**

> I can see that you have a University of Plymouth DOM/VOM invitation in this intake cycle.
\n> This is an invitation to apply to a course, rather than an existing application decision.
\n> Before starting a new enquiry, please review the latest details in your **UCAS Hub**.
\n> If anything looks wrong, I can transfer you to Admissions for manual review.
",

    'U/F' => "
### **UNCONDITIONAL FIRM (U/F)**

> **Congratulations!**
> I have checked your application status and I am delighted to confirm that **you have a place on this course.**
\n> We look forward to always welcoming new students in September.
\n> You will receive an official letter confirming your place in the post shortly.
\n> In the meantime, you can visit our induction webpages at **plymouth.ac.uk/induction** for some really useful information to get you started.
\n> **Is there anything else I can help you with today?**
",

    'U/I' => "
### **UNCONDITIONAL INSURANCE (U/I)**

> **Place Confirmation**
> Good news. You have met all the conditions of your offer with us (your Insurance choice).
\n> This means that if you are rejected from your Firm choice, you will automatically switch to **Unconditional Firm** with us.
\n> **Important:** If you have decided you want to come to Plymouth now, please check there are vacancies on the course first. If so, you will need to **self-release** from your Firm choice in your UCAS Hub.
",

    'C/F' => "
### **CONDITIONAL FIRM (C/F)**

> I can see your record is currently **Conditional Firm**.
\n> Can I just check whether you have looked on the **Applicant portal** for the list of outstanding conditions?
\n> **Have you met all of these conditions including any outstanding exam results?**
\n> If YES, say: \"Okay, that's great. I'll pass you to Admissions to finalise that now.\"
\n> If NO (waiting for results), say: \"Okay, no problem. As we are still waiting for your results, we'll update our decision once we receive them. Your offer remains secure until then.\"
\n> [INSTRUCTION] If YES, warm transfer to Admissions.
",

    'C/I' => "
### **CONDITIONAL INSURANCE (C/I)**

> You are currently holding a **Conditional Insurance** offer with us.
\n> As you are currently Conditional Firm with another institution, you generally need to contact your Firm choice first to see why you are still conditional with them.
\n> If that doesn't work out and you are rejected from your Firm choice, you will change to Conditional Firm with us.
",

    'C/F+C/I' => "
### **DUAL STATUS: CONDITIONAL FIRM + CONDITIONAL INSURANCE**

> I can see you currently hold two active choices with us: **Conditional Firm** on **{{MULTI_CF_COURSE}}** and **Conditional Insurance** on **{{MULTI_CI_COURSE}}**.
\n> Both choices have conditions, so please check each set of conditions in your **UCAS Hub** and keep your evidence ready.
\n> If you meet your Firm conditions, your Firm place is the one that is confirmed.
\n> If your Firm conditions are not met, your Insurance choice can be considered if its conditions are met.
\n> UCAS does not let applicants swap Firm and Insurance choices later, so if they want a route change, discuss Clearing options.
",

    'C/F+U/I' => "
### **DUAL STATUS: CONDITIONAL FIRM + UNCONDITIONAL INSURANCE**

> I can see you currently hold **Conditional Firm** on **{{MULTI_CF_COURSE}}** and **Unconditional Insurance** on **{{MULTI_UI_COURSE}}**.
\n> Your Firm choice remains your first priority and will be confirmed if its conditions are met.
\n> If your Firm conditions are not met, your Unconditional Insurance choice remains available as your backup.
\n> Please review both choices in your **UCAS Hub** before deciding your next step.
\n> UCAS does not let applicants swap Firm and Insurance choices later, so if they want a route change, discuss Clearing options.
",

    'U/F+C/I' => "
### **DUAL STATUS: UNCONDITIONAL FIRM + CONDITIONAL INSURANCE**

> I can see you currently hold **Unconditional Firm** on **{{MULTI_UF_COURSE}}** and **Conditional Insurance** on **{{MULTI_CI_COURSE}}**.
\n> Your Firm place is already confirmed.
\n> If you are reviewing alternatives, please check the conditions attached to your Insurance choice in your **UCAS Hub**.
\n> If you want to discuss changing route, we can speak with Admissions about the available options.
",

    'U/F+U/I' => "
### **DUAL STATUS: UNCONDITIONAL FIRM + UNCONDITIONAL INSURANCE**

> I can see you currently hold **Unconditional Firm** on **{{MULTI_UF_COURSE}}** and **Unconditional Insurance** on **{{MULTI_UI_COURSE}}**.
\n> Your Firm place is already confirmed.
\n> Please review both records in your **UCAS Hub** and decide which route you want to progress.
\n> If you need help comparing options, we can discuss this with Admissions.
",

    'R' => "
### **REJECTED (R)**

> **Application Status**
\n> I'm afraid that the update on your application is that it was **not successful** in this cycle.
\n> I know this is disappointing news. If you still want to study with us this year, the next step is to start a **new Clearing enquiry**.
",

    'R_ALERT' => "
### **REJECTED (With Alert)**

> **Application Status**
\n> I'm afraid that update on your application is that we cannot confirm your place at this time.
\n> [INSTRUCTION] Check the Salesforce alert reason.
\n> The note on your file says this is due to: **{{REASON}}**.
\n> If the caller still wants to study with us this year, proceed by starting a **new Clearing enquiry**.
",

    'W' => "
### **WITHDRAWN (W)**

> Our records show your application status is **Withdrawn**.
\n> This typically means you have previously withdrawn your application from the University of Plymouth yourself.
\n> If you've changed your mind and wish to re-apply, we can treat this as a new Clearing call. Would you like me to check for vacancies for you?
",

    'D' => "
### **DECLINED (D)**
> Our records show your application status is **Declined**.
\n> This means you previously declined an offer from us.
\n> If you have changed your mind and now wish to re-apply, we can treat this as a new Clearing call. Would you like to proceed with that?
",

    'C/D' => "
### **DECLINED (D)**
> Our records show your application status is **Declined**.
\n> This means you previously declined an offer from us.
\n> If you have changed your mind and now wish to re-apply, we can treat this as a new Clearing call. Would you like to proceed with that?
",

    'U/D' => "
### **DECLINED (D)**
> Our records show your application status is **Declined**.
\n> This means you previously declined an offer from us.
\n> If you have changed your mind and now wish to re-apply, we can treat this as a new Clearing call. Would you like to proceed with that?
",

    '_/_' => "
### **APPLICATION RECEIVED (_/_)**

> We have received your application safely, but a final decision has not been made just yet.
\n> The best thing to do is to keep checking your **UCAS Hub** regularly, as the decision will be communicated there as soon as it is made.
",

    'U/_' => "
### **ACTION REQUIRED (U/_ or C/_)**

> **Update on your application**
> It looks like there is an update on your application that requires your attention.
\n> It is likely you have been offered an **Alternative Course**, or need to confirm a direct application.
\n> Could you please check your **UCAS Hub** immediately? You will be able to view the details and respond there.
",

    'C/_' => "
### **ACTION REQUIRED (U/_ or C/_)**

> **Update on your application**
> It looks like there is an update on your application that requires your attention.
\n> It is likely you have been offered an **Alternative Course**, or need to confirm a direct application.
\n> Could you please check your **UCAS Hub** immediately? You will be able to view the details and respond there.
",

    '_/F' => "
### **DECISION PENDING (_/F or _/I)**

> We have received your application and a decision has actually already been made by the University.
\n> It is just in the process of being transmitted to UCAS.
\n> Please keep checking your **UCAS Hub** - it should update within the hour.
",

    '_/I' => "
### **DECISION PENDING (_/F or _/I)**

> We have received your application and a decision has actually already been made by the University.
\n> It is just in the process of being transmitted to UCAS.
\n> Please keep checking your **UCAS Hub** - it should update within the hour.
"
  }.freeze

  def current_vom_script(include_heading: true)
    key = "#{controller_name}/#{action_name}"
    
    if key == "clearing/outcome" && @result.present?
      outcome_state = ClearingOutcomeMapper.state_for(@result).to_s
      script = VOM_OUTCOME_STATE_SCRIPTS[outcome_state] || VOM_OUTCOME_SCRIPTS[@result[:outcome]] || VOM_OUTCOME_SCRIPTS['REJECT']
      return format_script(script, include_heading: include_heading)
    end

    if key == "clearing/result"
      return format_script(VOM_SCRIPTS["clearing/result_offer"], include_heading: include_heading)
    end

    # Status scripts are driven by the applicant status code (mirrors the React prototype).
    if %w[status_check/show status_check/result].include?(key) && @current_status.present?
      script_key = confirmation_status_script_key
      return format_script(STATUS_SCRIPTS[script_key] || STATUS_SCRIPTS[@current_status] || VOM_SCRIPTS["status_check/show"], include_heading: include_heading)
    end

    # Post-offer scripts are driven by the details-capture mode.
    if key == 'clearing/offer_complete'
      script_key =
        case @capture_mode
        when 'confirm' then 'clearing/offer_complete_confirm'
        when 'new' then 'clearing/offer_complete_new'
        else 'clearing/offer_complete'
        end

      template = VOM_SCRIPTS[script_key]
      return format_script(template, include_heading: include_heading) if template
    end

    if key == 'clearing/ucas_lookup'
      script_key =
        if @no_ucas_confirmed
          'clearing/ucas_lookup_no_ucas'
        else
          case @lookup_state
          when :invalid then 'clearing/ucas_lookup_invalid'
          when :not_found then 'clearing/ucas_lookup_not_found'
          else 'clearing/ucas_lookup'
          end
        end

      template = VOM_SCRIPTS[script_key]
      return format_script(template, include_heading: include_heading) if template
    end

    if %w[status_check/index status_check/lookup].include?(key)
      script_key =
        if @has_ucas_number == 'no'
          'status_check/index_no_ucas'
        elsif @lookup_state.present? || @verification_error.present?
          'status_check/index_error'
        else
          'status_check/index'
        end

      template = VOM_SCRIPTS[script_key]
      return format_script(template, include_heading: include_heading) if template
    end

    if key == "status_check/verification"
      script_key = (@lookup_state.present? || @verification_error.present?) ? "status_check/verification_error" : "status_check/verification"

      template = VOM_SCRIPTS[script_key]
      return format_script(template, include_heading: include_heading) if template
    end

    if key == "status_check/email_verification"
      script_key =
        case @verification_code_state
        when :invalid then "status_check/email_verification_invalid"
        when :resent then "status_check/email_verification_resent"
        else "status_check/email_verification"
        end

      template = VOM_SCRIPTS[script_key]
      return format_script(template, include_heading: include_heading) if template
    end

    if key == "status_check/admissions_support"
      script_key =
        if @admissions_support_reason == "no_vacancies"
          "status_check/admissions_support_no_vacancies"
        else
          "status_check/admissions_support"
        end

      template = VOM_SCRIPTS[script_key]
      return format_script(template, include_heading: include_heading) if template
    end

    return format_script(VOM_SCRIPTS[key], include_heading: include_heading) if VOM_SCRIPTS[key]

    nil
  end

  def format_script(template, include_heading: true)
    return nil if template.nil?
    
    # Values from session or instance variables
    course_name = @result&.dig(:course_name) || @course_name || session[:form_data]&.[](:course_name) || 'this course'
    course_code = @result&.dig(:course_code) || @course_code || session[:form_data]&.[](:course_code) || ''
    level_code = @selected_level || session[:form_data]&.[](:level)
    level_label = level_label_for(level_code)
    tariff_points = @tariff_points || session[:form_data]&.[](:tariff_points) || "not yet provided"
    course_context = course_code.present? ? "#{course_name} (#{course_code})" : course_name
    unavailable_course_name = @unavailable_course&.name || session[:form_data]&.[](:unavailable_course_name) || course_name
    additional_qualifications_dialogue = additional_qualifications_dialogue_for(course_code)
    lookup_feedback = lookup_feedback_content
    
    # Format cross-sells
    cross_options = @result&.dig(:cross_sell_options) || session[:result]&.[](:cross_sell_options) || []
    if cross_options.blank? && defined?(@cross_sell_courses) && @cross_sell_courses.present?
      cross_options = @cross_sell_courses.map do |course|
        { name: course.name, code: course.code, tariff_points: course.tariff_points }
      end
    end

    format_option = lambda do |option|
      next "" unless option
      name = option[:name].to_s
      code = option[:code].presence
      code.present? ? "#{name} (#{code})" : name
    end
    cross_sell_1 = format_option.call(cross_options[0])
    cross_sell_2 = format_option.call(cross_options[1])
    cross_sell_options_list = if cross_options.present?
      cross_options.each_with_index.map { |option, index| "#{index + 1}. **#{format_option.call(option)}**" }.join("\n")
    else
      "1. **No alternatives currently listed**"
    end
    cross_sell_options_dialogue = if cross_options.present?
      cross_options.each_with_index.map { |option, index| "> Option #{index + 1}: **#{format_option.call(option)}**." }.join("\n")
    else
      "> I do not currently have alternative courses listed for this route."
    end
    foundation_route_name = cross_options.find { |option| option[:name].to_s.match?(/foundation/i) }&.dig(:name).presence || "#{course_name} with Foundation"
    recommended_foundation_name =
      @result&.dig(:recommended_foundation_course, :name) ||
      session[:result]&.dig(:recommended_foundation_course, :name) ||
      foundation_route_name
    
    upsell_course = @result&.dig(:upsell_course) || session[:result]&.[](:upsell_course)

    full_name = @full_name || session[:form_data]&.[](:full_name) || ''
    email = @email || session[:form_data]&.[](:email) || ''
    mobile = @phone || session[:form_data]&.[](:phone) || ''
    reason = @alert_reason || @applicant&.alert_reason || ''
    
    multi_course_context_by_status = {}
    [@primary_status_entry, *@additional_status_entries].compact.each do |entry|
      status = entry[:status_code].to_s
      next if status.blank? || multi_course_context_by_status.key?(status)

      name = entry[:course_name].presence || "course not listed"
      code = entry[:course_code].presence
      multi_course_context_by_status[status] = code.present? ? "#{name} (#{code})" : name
    end

    replacements = {
      '{{COURSE_NAME}}' => course_name,
      '{{COURSE_CODE}}' => course_code,
      '{{COURSE_CONTEXT}}' => course_context,
      '{{LEVEL_LABEL}}' => level_label,
      '{{TARIFF_POINTS}}' => tariff_points,
      '{{UNAVAILABLE_COURSE_NAME}}' => unavailable_course_name,
      '{{CROSS_SELL_OPTION_1}}' => cross_sell_1,
      '{{CROSS_SELL_OPTION_2}}' => cross_sell_2,
      '{{CROSS_SELL_OPTIONS_LIST}}' => cross_sell_options_list,
      '{{CROSS_SELL_OPTIONS_DIALOGUE}}' => cross_sell_options_dialogue,
      '{{UPSELL_COURSE_NAME}}' => upsell_course ? upsell_course[:name] : '',
      '{{UPSELL_COURSE_CODE}}' => upsell_course ? upsell_course[:code] : '',
      '{{FOUNDATION_ROUTE_NAME}}' => foundation_route_name,
      '{{RECOMMENDED_FOUNDATION_NAME}}' => recommended_foundation_name,
      '{{CONTACT_PHONE}}' => session[:form_data]&.[](:phone) || 'the number you provided',
      '{{CONTACT_EMAIL}}' => session[:form_data]&.[](:email) || 'the email you provided',
      '{{FULL_NAME}}' => full_name,
      '{{EMAIL}}' => email,
      '{{MOBILE}}' => mobile,
      '{{REASON}}' => reason,
      '{{ENQUIRY_ID}}' => @enquiry_id || 'PENDING',
      '{{ADDITIONAL_QUALIFICATIONS_DIALOGUE}}' => additional_qualifications_dialogue,
      '{{LOOKUP_ERROR_MESSAGE}}' => lookup_feedback[:message],
      '{{LOOKUP_ERROR_DIALOGUE}}' => lookup_feedback[:dialogue],
      '{{LOOKUP_ERROR_INSTRUCTION}}' => lookup_feedback[:instruction],
      '{{MULTI_CF_COURSE}}' => multi_course_context_by_status['C/F'] || "course not listed",
      '{{MULTI_CI_COURSE}}' => multi_course_context_by_status['C/I'] || "course not listed",
      '{{MULTI_UF_COURSE}}' => multi_course_context_by_status['U/F'] || "course not listed",
      '{{MULTI_UI_COURSE}}' => multi_course_context_by_status['U/I'] || "course not listed"
    }
    
    script = template
    replacements.each do |key, value|
      script = script.gsub(key, value.to_s)
    end

    script = script.sub(/\A\s*###\s+.*?(?:\r?\n)+/, '') unless include_heading
    
    simple_markdown(script).html_safe
  end

  def simple_markdown(text)
    return "" if text.blank?

    lines = text.to_s.split(/\r?\n/)
    out = +""

    in_blockquote = false
    current_blockquote_class = nil
    in_ul = false
    in_ol = false

    flush_lists = lambda do
      if in_ul
        out << "</ul>"
        in_ul = false
      end
      if in_ol
        out << "</ol>"
        in_ol = false
      end
    end

    close_blockquote = lambda do
      if in_blockquote
        out << "</blockquote>"
        in_blockquote = false
        current_blockquote_class = nil
      end
    end

    lines.each do |line|
      stripped = line.rstrip

      if stripped.strip.empty?
        flush_lists.call
        close_blockquote.call
        next
      end

      # Headings: ### Title
      if stripped =~ /^\s*###\s+(.*)$/
        flush_lists.call
        close_blockquote.call
        out << "<h3>#{inline_markdown(Regexp.last_match(1).strip)}</h3>"
        next
      end

      # Blockquotes: > text
      if stripped =~ /^\s*>\s?(.*)$/
        flush_lists.call
        quote_text = Regexp.last_match(1).strip
        instruction = quote_text.match?(/\A\[INSTRUCTION\]\s*/i)
        quote_text = quote_text.sub(/\A\[INSTRUCTION\]\s*/i, "").strip if instruction
        blockquote_class = instruction ? "call-script-panel__instruction" : nil

        if !in_blockquote || current_blockquote_class != blockquote_class
          close_blockquote.call
          class_attr = blockquote_class.present? ? " class=\"#{blockquote_class}\"" : ""
          out << "<blockquote#{class_attr}>"
          in_blockquote = true
          current_blockquote_class = blockquote_class
        end

        if instruction
          out << "<p><strong class=\"call-script-panel__instruction-label\">Instruction:</strong> #{inline_markdown(quote_text)}</p>"
        else
          out << "<p>#{inline_markdown(quote_text)}</p>"
        end
        next
      end

      close_blockquote.call

      # Lists: * item / 1. item
      if stripped =~ /^\s*[\*\-]\s+(.*)$/
        out << "</ol>" if in_ol
        in_ol = false
        out << "<ul>" unless in_ul
        in_ul = true
        out << "<li>#{inline_markdown(Regexp.last_match(1).strip)}</li>"
        next
      end

      if stripped =~ /^\s*\d+\.\s+(.*)$/
        out << "</ul>" if in_ul
        in_ul = false
        out << "<ol>" unless in_ol
        in_ol = true
        out << "<li>#{inline_markdown(Regexp.last_match(1).strip)}</li>"
        next
      end

      flush_lists.call
      out << "<p>#{inline_markdown(stripped.strip)}</p>"
    end

    flush_lists.call
    close_blockquote.call
    out
  end

  def inline_markdown(text)
    escaped = ERB::Util.html_escape(text.to_s)

    # Bold: **text**
    escaped = escaped.gsub(/\*\*(.*?)\*\*/, '<strong>\1</strong>')

    # Italic: *text*
    escaped.gsub(/\*(?!\s)([^*]+?)\*/, '<em>\1</em>')
  end

  def level_label_for(level_code)
    case level_code.to_s.upcase
    when "UG"
      "Undergraduate"
    when "PG"
      "Postgraduate"
    else
      "Not yet confirmed"
    end
  end

  def additional_qualifications_dialogue_for(course_code)
    resolved_course =
      @course ||
      begin
        normalized_code = course_code.to_s.upcase
        normalized_code.present? ? Course.find_by(code: normalized_code) : nil
      end

    requirements = []
    if resolved_course&.gcse_requirements.present?
      requirements << "GCSE requirements: #{resolved_course.gcse_requirements}"
    end

    other_requirements =
      if defined?(@other_entry_requirements) && @other_entry_requirements.present?
        @other_entry_requirements
      else
        resolved_course&.parsed_other_entry_requirements
      end

    if other_requirements&.dig(:intro).present?
      requirements << other_requirements[:intro]
    end

    Array(other_requirements&.dig(:items)).each do |item|
      requirements << item
    end

    return "> - No additional qualification checks are currently listed on screen." if requirements.empty?

    requirements.map { |item| "> - #{item}" }.join("\n")
  end

  def lookup_feedback_content
    error_key = @lookup_error_key&.to_sym
    message = @verification_error.presence || default_lookup_error_message

    dialogue, instruction =
      case error_key
      when :ucas_and_dob_blank
        ["Could you give me both your 10-digit UCAS Personal ID and your date of birth now, and I'll re-enter them for you?", "Ask for both values and re-enter both fields before continuing."]
      when :ucas_blank
        ["Could you read out your 10-digit UCAS Personal ID for me now?", "Capture the UCAS Personal ID and retry the lookup."]
      when :dob_blank
        ["Could you confirm your date of birth in day, month, year format?", "Capture date of birth and rerun the check."]
      when :ucas_invalid
        ["Let's check that UCAS Personal ID together - it needs to be exactly 10 digits with no spaces.", "Read back the UCAS number to the caller and retry once corrected."]
      when :dob_invalid
        ["No problem - let's enter the date of birth again carefully in day, month, year order.", "Re-enter a valid date of birth format and retry."]
      when :dob_mismatch
        ["The UCAS ID and date of birth are not matching on record, so let's check both details together once more.", "Read back both fields and retry once confirmed."]
      when :ucas_current_intake_not_found, :ucas_not_found
        ["I can't see a current match yet, so let's check the UCAS ID once more and then decide the best next route together.", "Retry once with the corrected UCAS details. If still unmatched, guide to alternative verification."]
      when :email_blank
        ["Please tell me the email address you've used with us before, and I'll check it now.", "Capture the email address and retry verification."]
      when :email_invalid
        ["Could you spell the email address for me so I can enter it exactly as registered?", "Correct the email format and retry verification."]
      when :email_not_found
        ["I can't find a match on that email address, so we can try another email or switch to Student Reference Number verification.", "Offer email retry or SRN route before continuing."]
      when :srn_and_dob_blank
        ["Could you provide your Student Reference Number and your date of birth now?", "Capture both SRN and date of birth, then retry."]
      when :srn_blank
        ["Could you read out your Student Reference Number for me?", "Capture SRN and rerun verification."]
      when :srn_dob_blank
        ["Could you confirm your date of birth so I can complete the SRN check?", "Capture date of birth and rerun SRN verification."]
      when :srn_invalid
        ["Let's check that Student Reference Number together and enter it again.", "Correct SRN format and retry verification."]
      when :srn_dob_invalid
        ["No problem - let's enter your date of birth again in day, month, year order.", "Re-enter a valid date of birth and retry SRN route."]
      when :srn_dob_mismatch
        ["The Student Reference Number and date of birth are not matching, so let's verify both details together once more.", "Read back SRN and date of birth, then retry once corrected."]
      when :srn_not_found
        ["I can't find a record using that Student Reference Number yet, so let's check it again and then choose the next best route.", "Retry SRN once, then offer email verification if needed."]
      when :verification_mode_blank
        ["Please choose one route and I'll guide you through it straight away.", "Prompt for email route, SRN route, or no-identifier route."]
      when :verification_mode_conflict
        ["To keep this accurate, we'll use one verification route at a time - either email, Student Reference Number, or no identifier.", "Clear conflicting fields and select one route before proceeding."]
      else
        ["Let's check those details together and try again.", "Read the message to the caller, correct the relevant fields, and retry."]
      end

    {
      message: message,
      dialogue: dialogue,
      instruction: instruction
    }
  end

  def default_lookup_error_message
    case @lookup_state&.to_sym
    when :blank
      "Enter the requested details to continue."
    when :invalid
      "Check the details entered and try again."
    when :not_found
      "We couldn’t find a record matching those details. Please check and try again."
    else
      "Please check the details and continue."
    end
  end

  def confirmation_status_script_key
    return @current_status.to_s unless @additional_status_entries.present?

    statuses = ([@current_status.to_s] + @additional_status_entries.map { |entry| entry[:status_code].to_s }).uniq.sort
    case statuses
    when %w[C/F C/I]
      "C/F+C/I"
    when %w[C/F U/I]
      "C/F+U/I"
    when %w[C/I U/F]
      "U/F+C/I"
    when %w[U/F U/I]
      "U/F+U/I"
    else
      @current_status.to_s
    end
  end
end
