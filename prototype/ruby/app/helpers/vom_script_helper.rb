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

    'clearing/triage_main' => "
### **TRIAGE**

> Thanks, **[Name]**. How can I help you today?
\n*   **If applying:** \"That's great! I can certainly help you with a Clearing application today.\"
*   **If checking status:** \"No problem, I can check the current status of your application for you.\"
*   **If withdrawing:** \"I can provide you with the information you need to process a withdrawal.\"
",

    'clearing/international_exit' => "
### **INTERNATIONAL APPLICANT**

> As you are an international applicant, your application will need to be handled by our specialist International team.
\n> They are the experts on visa and entry requirements and will be able to support you best.
\n> I can connect you to them directly now if you wish?
\n> Alternatively, you can call them on **+44 1752 585858** at a time that suits you.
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
\n> *[Warm Transfer to Admissions]*
",

    'clearing/accommodation_info' => "
### **ACCOMMODATION**

> No problem. I'm going to connect you to our Accommodation team who can advise on rooms, booking windows, and next steps.
\n> Please hold for just a moment while I transfer you.
\n> *[Warm Transfer to Accommodation]*
",

    'clearing/deferral_info' => "
### **DEFERRALS**

> I can help with that. Deferral requests need to be reviewed by our Admissions team.
\n> Please hold for just a moment while I transfer you.
\n> *[Warm Transfer to Admissions]*
",

    # --- ID Check Phase ---

    'status_check/index' => "
### **IDENTITY CHECK**

> Great. To find your record on our system, could I please take your date of birth, email address, and your reference number?
\n> This would be your **UCAS Personal ID** (the 10-digit number) or your Student Reference Number if you have one.
\n> *[Enter ID into the box]*
",

    'status_check/show' => "
### **APPLICATION STATUS**

> Thank you for those details. I've successfully found your record on our system.
\n> Let me just bring up your application status...
\n> *[Read the status displayed on screen]*
",

    # --- Application Phase ---

    'clearing/level_select' => "
### **LEVEL OF STUDY**

> Okay, let's get a new application started for you.
\n> Are you looking to study an **Undergraduate** degree (like a BSc or BA) or are you interested in a **Postgraduate** course?
",

    'clearing/pg_exit' => "
### **POSTGRADUATE**

> Thank you for your interest. Our digital clearing service is currently designed for Undergraduate courses only.
\n> However, our Admissions team would be delighted to help you with a Postgraduate enquiry.
\n> I can connect you to them directly now if you wish?
\n> Alternatively, you can give them a call on **+44 1752 585858** at a time that suits you.
",

    'clearing/course_select' => "
### **COURSE SELECTION**

> Which course are you interested in studying with us at Plymouth?
\n> *[Select the course from the list]*
",

    'clearing/pharmacy_exit' => "
### **PHARMACY EXCEPTION**

> For Pharmacy applications, we actually partner effectively with the **University of Bath**.
\n> You will need to contact them directly to apply for the MPharm course.
\n> Would you like me to provide you with their contact details?
",

    'clearing/medicine_exit' => "
### **COURSE UNAVAILABLE**

> I'm afraid we cannot process applications for Medicine or Dentistry over this general Clearing hotline.
\n> You will need to speak to our specialist Admissions team for advice on these programmes.
\n> I can connect you to them directly now if you wish?
\n> Alternatively, you can call them on **+44 1752 585858**.
",

    'clearing/grade_input' => "
### **QUALIFICATIONS**

> To check your eligibility for this course, I just need to capture your current tariff points.
\n> **Could you confirm your total UCAS Tariff points?**
\n> *[Enter points]*
\n> *[If they don't know]*: \"That's not a problem. If you tell me your grades (for example, your A-levels or BTEC results), we can work it out together.\" 

\n> And could you also confirm that you have achieved passing grades in GCSE Maths and English?
",

    'clearing/ucas_lookup' => "
### **OFFER MADE — CAPTURING DETAILS**

> I'm delighted to let you know that you have been made a **Digital Offer** for **{{COURSE_NAME}}**.
\n> To complete this and send you a confirmation email, do you have your **10-digit UCAS Personal ID** to hand?
\n> This is the reference number on your UCAS correspondence.
\n> *[If they have it, enter it now and search]*
\n> *[If they don't have it, proceed to collect details manually]*
",

    'clearing/offer_complete_confirm' => "
### **RECORD FOUND — CONFIRMING DETAILS**

> Great news — I've found your record on our system.
\n> Can I just confirm a few details with you?
\n> - **Name:** {{FULL_NAME}}
\n> - **Email:** {{EMAIL}}
\n> - **Mobile:** {{MOBILE}}
\n> Is all of that correct? *[Update any changes]*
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
> Looking at your profile, we need to review your application just a little further before we can make a final decision.
\n> I'm going to refer your details to our Admissions team now.
\n> They will review your broader application and let you know if they wish to proceed.
\n> Please hold while I consult with them.
",
    'REFERENCE_HOLD' => "
### **NON-VERBAL OFFER**

> Thank you for expressing your interest.
> Looking at your profile, we need to review your application just a little further before we can make a final decision.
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

> **[Cross-sell section - if alternatives available]**
> I can see that we have some related courses that might be a great fit for you. Let me tell you about a couple of options:

> **{{CROSS_SELL_OPTION_1}}** — This course has similar subject matter and a slightly lower entry requirement.

> Would you like me to check your eligibility for one of these alternatives?

> **[If no alternatives]**
> Alternatively, you might also consider our **Foundation Year programmes**, which are specifically designed to prepare you for degree-level study. Many students find this a brilliant stepping stone.

    > Would you like me to tell you more about the Foundation Year options we have available?
"
  }

  STATUS_SCRIPTS = {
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
\n> Can I just check whether you have looked on your UCAS Hub for the list of outstanding conditions?
\n> **Have you met all of these conditions including any outstanding exam results?**
\n> *   **YES:** \"Okay, that's great. I'll pass you to Admissions to finalize that.\" *[Transfer to Admissions]*
> *   **NO (Waiting for results):** \"Okay, no problem. As we are still waiting for your results, we will simply update our decision once we receive them. Your offer is perfectly secure until then.\"
",

    'C/I' => "
### **CONDITIONAL INSURANCE (C/I)**

> You are currently holding a **Conditional Insurance** offer with us.
\n> As you are currently Conditional Firm with another institution, you generally need to contact your Firm choice first to see why you are still conditional with them.
\n> If that doesn't work out and you are rejected from your Firm choice, you will change to Conditional Firm with us.
",

    'R' => "
### **REJECTED (R)**

> **Application Status**
\n> I'm afraid that the update on your application is that it was **not successful** in this cycle.
\n> I know this is disappointing news. If you would like formal feedback on how this decision was reached, you can request it by emailing **admissions@plymouth.ac.uk**.
",

    'R_ALERT' => "
### **REJECTED (With Alert)**

> **Application Status**
\n> I'm afraid that update on your application is that we cannot confirm your place at this time.
\n> *[Check Salesforce Alert Reason]*
\n> The note on your file says this is due to: **{{REASON}}**.
\n> Do you have any questions about this that I can answer for you?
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

  def current_vom_script
    key = "#{controller_name}/#{action_name}"
    
    # Special handling for result page which depends on dynamic outcome
    if key == 'clearing/result' && @result.present?
      script = VOM_OUTCOME_SCRIPTS[@result[:outcome]] || VOM_OUTCOME_SCRIPTS['REJECT']
      return format_script(script)
    end

    # Status scripts are driven by the applicant status code (mirrors the React prototype).
    if key == 'status_check/show' && @current_status.present?
      return format_script(STATUS_SCRIPTS[@current_status] || VOM_SCRIPTS[key])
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
      return format_script(template) if template
    end

    return format_script(VOM_SCRIPTS[key]) if VOM_SCRIPTS[key]

    nil
  end

  def format_script(template)
    return nil if template.nil?
    
    # Values from session or instance variables
    course_name = @result&.dig(:course_name) || @course_name || session[:form_data]&.[](:course_name) || 'this course'
    course_code = @result&.dig(:course_code) || @course_code || session[:form_data]&.[](:course_code) || ''
    
    # Format cross-sells
    cross_options = @result&.dig(:cross_sell_options) || session[:result]&.[](:cross_sell_options) || []
    cross_sell_1 = cross_options[0] ? "#{cross_options[0][:name]} (#{cross_options[0][:code]})" : ""
    cross_sell_2 = cross_options[1] ? "#{cross_options[1][:name]} (#{cross_options[1][:code]})" : ""
    
    upsell_course = @result&.dig(:upsell_course) || session[:result]&.[](:upsell_course)

    full_name = @full_name || session[:form_data]&.[](:full_name) || ''
    email = @email || session[:form_data]&.[](:email) || ''
    mobile = @phone || session[:form_data]&.[](:phone) || ''
    reason = @alert_reason || @applicant&.alert_reason || ''
    
    replacements = {
      '{{COURSE_NAME}}' => course_name,
      '{{COURSE_CODE}}' => course_code,
      '{{CROSS_SELL_OPTION_1}}' => cross_sell_1,
      '{{CROSS_SELL_OPTION_2}}' => cross_sell_2,
      '{{UPSELL_COURSE_NAME}}' => upsell_course ? upsell_course[:name] : '',
      '{{UPSELL_COURSE_CODE}}' => upsell_course ? upsell_course[:code] : '',
      '{{CONTACT_PHONE}}' => session[:form_data]&.[](:phone) || 'the number you provided',
      '{{CONTACT_EMAIL}}' => session[:form_data]&.[](:email) || 'the email you provided',
      '{{FULL_NAME}}' => full_name,
      '{{EMAIL}}' => email,
      '{{MOBILE}}' => mobile,
      '{{REASON}}' => reason,
      '{{ENQUIRY_ID}}' => @enquiry_id || 'PENDING'
    }
    
    script = template
    replacements.each do |key, value|
      script = script.gsub(key, value.to_s)
    end
    
    simple_markdown(script).html_safe
  end

  def simple_markdown(text)
    return "" if text.blank?

    lines = text.to_s.split(/\r?\n/)
    out = +""

    in_blockquote = false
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
        out << "<blockquote>" unless in_blockquote
        in_blockquote = true
        out << "<p>#{inline_markdown(Regexp.last_match(1).strip)}</p>"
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
end
