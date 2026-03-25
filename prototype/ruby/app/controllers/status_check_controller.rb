class StatusCheckController < ApplicationController
  UCAS_HUB_URL = "https://www.ucas.com/dashboard".freeze
  INDUCTION_URL = "https://www.plymouth.ac.uk/induction".freeze
  EMAIL_VERIFICATION_CODE = "1111".freeze

  CONDITIONAL_EXPLANATION =
    "A conditional firm offer means there are conditions on your offer such as DBS, Fit2Teach, " \
    "Occupational Health checks or references. These conditions can be checked on your UCAS Hub."

  DOM_VOM_OFFERED_EXPLANATION =
    "You have a University of Plymouth DOM/VOM invitation for this intake cycle. " \
    "This is an invitation to apply to a course. Please review your UCAS Hub before starting a new enquiry."

  MULTI_CF_CI_EXPLANATION =
    "You currently hold both a conditional firm and a conditional insurance choice. " \
    "Please check the conditions on both choices in UCAS Hub and keep any required evidence ready. " \
    "If your firm conditions are met, your firm place is confirmed. If not, your insurance choice can be considered if its conditions are met. " \
    "You cannot swap firm and insurance choices later in UCAS, so contact Admissions if you need to discuss a route change."

  MULTI_CF_UI_EXPLANATION =
    "You currently hold a conditional firm choice and an unconditional insurance choice. " \
    "If you meet your firm conditions, your firm place is confirmed. If you do not meet your firm conditions, " \
    "your unconditional insurance place remains available as your backup option. " \
    "You cannot swap firm and insurance choices later in UCAS, so contact Admissions if you need to discuss a route change."

  MULTI_UF_CI_EXPLANATION =
    "You currently hold an unconditional firm choice and a conditional insurance choice. " \
    "Your firm place is already confirmed. If you are reviewing alternatives, check your insurance conditions in UCAS Hub " \
    "before deciding your next step."

  MULTI_UF_UI_EXPLANATION =
    "You currently hold an unconditional firm choice and an unconditional insurance choice. " \
    "Your firm place is already confirmed. Review both course records in UCAS Hub before deciding whether to keep your " \
    "current firm route or explore a different option with Admissions."

  def index
    @has_ucas_number = parsed_has_ucas_number(params[:has_ucas_number].presence || has_ucas_number_from_session)
    @ucas_id = params[:ucas_id].to_s.gsub(/\s/, "")
    @date_of_birth = params[:date_of_birth].presence || session.dig(:form_data, :status_check_ucas_date_of_birth)
    @lookup_state = parsed_lookup_state(params[:lookup_state])
    @lookup_error_key = parsed_lookup_error_key(params[:lookup_error_key])
    @selection_error = false
    @verification_error = nil
    @has_ucas_number = "yes" if @lookup_state.present? && @has_ucas_number.blank?
  end

  def lookup
    @has_ucas_number = parsed_has_ucas_number(params[:has_ucas_number])
    @ucas_id = normalized_ucas_id(params[:ucas_id].presence || params[:student_id])
    @date_of_birth = params[:date_of_birth].to_s
    @selection_error = false
    @verification_error = nil
    @lookup_error_key = nil

    if @has_ucas_number.blank?
      @selection_error = true
      return render :index, status: :unprocessable_entity
    end

    session[:form_data] ||= {}
    session[:form_data][:has_ucas_number] = (@has_ucas_number == "yes")
    clear_status_check_result_state! if @has_ucas_number == "yes"

    if @has_ucas_number == "no"
      session[:form_data].delete(:ucas_id)
      session[:form_data].delete(:status_check_ucas_date_of_birth)
      clear_status_check_result_state!
      redirect_to status_check_verification_path
      return
    end

    if @ucas_id.blank? || @date_of_birth.blank?
      @lookup_state = :blank
      @verification_error =
        if @ucas_id.blank? && @date_of_birth.blank?
          @lookup_error_key = :ucas_and_dob_blank
          "Please enter your 10-digit UCAS Personal ID and date of birth."
        elsif @ucas_id.blank?
          @lookup_error_key = :ucas_blank
          "Please enter your 10-digit UCAS Personal ID."
        else
          @lookup_error_key = :dob_blank
          "Please enter your date of birth."
        end
      return render :index, status: :unprocessable_entity
    end

    unless @ucas_id.match?(/^\d{10}$/)
      @lookup_state = :invalid
      @lookup_error_key = :ucas_invalid
      @verification_error = "UCAS IDs must be 10 digits."
      return render :index, status: :unprocessable_entity
    end

    parsed_lookup_date_of_birth = parsed_date_of_birth(@date_of_birth)
    unless parsed_lookup_date_of_birth
      @lookup_state = :invalid
      @lookup_error_key = :dob_invalid
      @verification_error = "Please enter a valid date of birth."
      return render :index, status: :unprocessable_entity
    end

    session[:form_data][:ucas_id] = @ucas_id
    session[:form_data][:status_check_ucas_date_of_birth] = parsed_lookup_date_of_birth

    result = SalesforceService.check_applicant(@ucas_id, intake_year: current_intake_year)

    if result[:status] == :found
      applicant = result[:data]
      if applicant&.date_of_birth.present? && applicant.date_of_birth != parsed_lookup_date_of_birth
        @lookup_state = :invalid
        @lookup_error_key = :dob_mismatch
        @verification_error = "The date of birth does not match this UCAS Personal ID. Please check and try again."
        return render :index, status: :unprocessable_entity
      end
      if result[:applications].blank?
        @lookup_state = :not_found
        @lookup_error_key = :ucas_current_intake_not_found
        @verification_error = "We couldn’t find a current intake application matching those details."
        return render :index
      end
      redirect_to status_check_path(@ucas_id)
    else
      @lookup_state = :not_found
      @lookup_error_key = :ucas_not_found
      render :index
    end
  end

  def verification
    session[:form_data] ||= {}
    @lookup_state = parsed_lookup_state(params[:lookup_state])
    @email = params[:email].presence || session[:form_data][:status_check_email]
    @student_reference = params[:student_reference].presence || session[:form_data][:status_check_student_reference]
    @student_reference_date_of_birth = params[:student_reference_date_of_birth].presence || session[:form_data][:status_check_student_reference_date_of_birth]
    @verification_mode = parsed_verification_mode(params[:verification_mode]) ||
                         session[:form_data][:status_check_verification_mode] ||
                         (session[:form_data][:status_check_no_identifier] ? "no_identifier" : nil)
    @no_identifier = @verification_mode == "no_identifier"
    @verification_error = nil
    @lookup_error_key = parsed_lookup_error_key(params[:lookup_error_key])

    return unless request.post?

    session[:form_data][:has_ucas_number] = false
    @lookup_state = nil
    @verification_mode = parsed_verification_mode(params[:verification_mode])
    @email = params[:email].to_s.strip
    @student_reference = params[:student_reference].to_s.strip
    @student_reference_date_of_birth = params[:student_reference_date_of_birth].to_s
    @lookup_error_key = nil

    if @verification_mode.blank?
      @lookup_error_key = :verification_mode_blank
      @verification_error = "Select how you want to continue."
      return render :verification, status: :unprocessable_entity
    end

    clear_status_check_email_verification_state! unless @verification_mode == "email"

    if @verification_mode == "no_identifier" &&
       (@email.present? || @student_reference.present? || @student_reference_date_of_birth.present?)
      @lookup_error_key = :verification_mode_conflict
      @verification_error = "Select an email or Student Reference Number option to enter verification details."
      return render :verification, status: :unprocessable_entity
    end

    student_reference_lookup_date_of_birth = nil
    matched_lookup = nil
    matched_applicant = nil

    case @verification_mode
    when "email"
      if @email.blank?
        @lookup_state = :blank
        @lookup_error_key = :email_blank
        @verification_error = "Enter the email address you have used with us."
        return render :verification, status: :unprocessable_entity
      end

      unless @email.match?(URI::MailTo::EMAIL_REGEXP)
        @lookup_state = :invalid
        @lookup_error_key = :email_invalid
        @verification_error = "Enter a valid email address."
        return render :verification, status: :unprocessable_entity
      end

      matched_lookup = lookup_applicant_for_verification(email: @email, student_reference: nil)
      matched_applicant = matched_lookup&.dig(:applicant)
    when "student_reference"
      if @student_reference.blank? || @student_reference_date_of_birth.blank?
        @lookup_state = :blank
        @verification_error =
          if @student_reference.blank? && @student_reference_date_of_birth.blank?
            @lookup_error_key = :srn_and_dob_blank
            "Enter your Student Reference Number and date of birth."
          elsif @student_reference.blank?
            @lookup_error_key = :srn_blank
            "Enter your Student Reference Number."
          else
            @lookup_error_key = :srn_dob_blank
            "Enter your date of birth."
          end
        return render :verification, status: :unprocessable_entity
      end

      unless valid_student_reference?(@student_reference)
        @lookup_state = :invalid
        @lookup_error_key = :srn_invalid
        @verification_error = "Enter a valid Student Reference Number."
        return render :verification, status: :unprocessable_entity
      end

      student_reference_lookup_date_of_birth = parsed_date_of_birth(@student_reference_date_of_birth)
      unless student_reference_lookup_date_of_birth
        @lookup_state = :invalid
        @lookup_error_key = :srn_dob_invalid
        @verification_error = "Enter a valid date of birth."
        return render :verification, status: :unprocessable_entity
      end

      matched_lookup = lookup_applicant_for_verification(email: nil, student_reference: @student_reference)
      matched_applicant = matched_lookup&.dig(:applicant)
    when "no_identifier"
      @email = ""
      @student_reference = ""
      @student_reference_date_of_birth = ""
    end

    @no_identifier = @verification_mode == "no_identifier"
    session[:form_data][:status_check_verification_mode] = @verification_mode
    session[:form_data][:status_check_no_identifier] = @no_identifier
    session[:form_data][:status_check_email] = @email
    session[:form_data][:status_check_student_reference] = @student_reference
    session[:form_data][:status_check_student_reference_date_of_birth] = student_reference_lookup_date_of_birth

    if @verification_mode == "no_identifier"
      clear_status_check_lookup_prefill!
      clear_status_check_result_state!
      redirect_to clearing_level_select_path
      return
    end

    unless matched_applicant
      clear_status_check_lookup_prefill!
      clear_status_check_result_state!
      clear_status_check_email_verification_state!
      @lookup_state = :not_found
      @lookup_error_key = (@verification_mode == "student_reference" ? :srn_not_found : :email_not_found)
      @verification_error = "We couldn’t find a record matching those details. Please check and try again."
      return render :verification
    end

    if @verification_mode == "student_reference" &&
       matched_applicant.date_of_birth.present? &&
       matched_applicant.date_of_birth != student_reference_lookup_date_of_birth
      clear_status_check_lookup_prefill!
      clear_status_check_result_state!
      clear_status_check_email_verification_state!
      @lookup_state = :invalid
      @lookup_error_key = :srn_dob_mismatch
      @verification_error = "The date of birth does not match this Student Reference Number. Please check and try again."
      return render :verification, status: :unprocessable_entity
    end

    if @verification_mode == "email"
      session[:form_data][:status_check_pending_email_applicant_id] = matched_applicant.id
      session[:form_data][:status_check_pending_email_person_uid] = matched_lookup[:person_uid]
      session[:form_data][:status_check_pending_email_has_current_intake_applications] =
        matched_lookup[:current_intake_applications].present?
      redirect_to status_check_email_verification_path
      return
    end

    if matched_lookup[:current_intake_applications].present?
      clear_status_check_lookup_prefill!
      store_status_check_result_person_uid!(matched_lookup[:person_uid])
      redirect_to status_check_result_path
      return
    end

    clear_status_check_result_state!
    apply_status_check_lookup_prefill!(matched_applicant)
    redirect_to clearing_level_select_path
  end

  def email_verification
    session[:form_data] ||= {}
    @verification_code = params[:verification_code].to_s.gsub(/\D/, "").first(4)
    @verification_code_state = parsed_email_code_state(params[:verification_code_state])
    @verification_error = nil
    @verification_notice = nil
    @email = session[:form_data][:status_check_email].to_s
    @pending_email_applicant_id = session[:form_data][:status_check_pending_email_applicant_id]
    @pending_email_person_uid = session[:form_data][:status_check_pending_email_person_uid]

    unless @pending_email_applicant_id.present? || @pending_email_person_uid.present?
      redirect_to status_check_verification_path, alert: "Please verify your details first."
      return
    end

    return unless request.post?

    verification_action = params[:verification_action].to_s.presence || "verify"

    case verification_action
    when "resend"
      @verification_code = ""
      @verification_code_state = :resent
      @verification_notice = "Verification code resent. For this prototype, use 1111."
      render :email_verification
    when "skip"
      clear_status_check_lookup_prefill!
      clear_status_check_email_verification_state!
      session[:form_data][:status_check_no_identifier] = true
      session[:form_data][:status_check_verification_mode] = "no_identifier"
      redirect_to clearing_level_select_path
    else
      if @verification_code.blank?
        @verification_code_state = :blank
        @verification_error = "Enter the 4-digit verification code."
        return render :email_verification, status: :unprocessable_entity
      end

      unless @verification_code.match?(/\A\d{4}\z/)
        @verification_code_state = :invalid
        @verification_error = "Verification codes must be 4 digits."
        return render :email_verification, status: :unprocessable_entity
      end

      if @verification_code != EMAIL_VERIFICATION_CODE
        @verification_code_state = :invalid
        @verification_error = "That code is incorrect. Please try again or resend the code."
        return render :email_verification, status: :unprocessable_entity
      end

      matched_applicant =
        if @pending_email_person_uid.present?
          Applicant.where(person_uid: @pending_email_person_uid).order(updated_at: :desc, id: :desc).first
        else
          Applicant.find_by(id: @pending_email_applicant_id)
        end

      unless matched_applicant
        clear_status_check_email_verification_state!
        redirect_to status_check_verification_path, alert: "We couldn't verify that record. Please try another method."
        return
      end

      has_current_intake_applications =
        if @pending_email_person_uid.present?
          Applicant.where(person_uid: @pending_email_person_uid, intake_year: current_intake_year).exists?
        else
          false
        end

      if has_current_intake_applications
        clear_status_check_lookup_prefill!
        store_status_check_result_person_uid!(@pending_email_person_uid)
      else
        clear_status_check_result_state!
        apply_status_check_lookup_prefill!(matched_applicant)
      end

      clear_status_check_email_verification_state!
      redirect_to(has_current_intake_applications ? status_check_result_path : clearing_level_select_path)
    end
  end

  def show
    @ucas_id = normalized_ucas_id(params[:id])

    if @ucas_id.blank?
      redirect_to status_check_index_path, alert: "Please enter a valid 10-digit UCAS Personal ID"
      return
    end

    result = SalesforceService.check_applicant(@ucas_id, intake_year: current_intake_year)

    if result[:status] != :found || result[:applications].blank?
      redirect_to status_check_index_path(ucas_id: @ucas_id), alert: "No application found with that UCAS ID"
      return
    end

    build_status_result_from_lookup!(result, fallback_ucas_id: @ucas_id)
  end

  def result
    session[:form_data] ||= {}
    person_uid = session[:form_data][:status_check_result_person_uid].to_s

    if person_uid.blank?
      redirect_to status_check_verification_path, alert: "Please verify your details first."
      return
    end

    lookup = SalesforceService.check_applicant(person_uid, intake_year: current_intake_year)

    if lookup[:status] != :found || lookup[:applications].blank?
      clear_status_check_result_state!
      redirect_to status_check_verification_path,
                  alert: "No current intake applications were found for that record."
      return
    end

    build_status_result_from_lookup!(lookup)
    render :show
  end

  def admissions_support
    @ucas_id = normalized_ucas_id(params[:ucas_id])
    @admissions_support_reason = params[:reason].to_s
    @course_code = params[:course_code].to_s.upcase.presence
    @course = Course.find_by(code: @course_code) if @course_code.present?
  end

  private

  def normalized_ucas_id(value)
    value.to_s.gsub(/\s/, "")
  end

  def masked_ucas_id(value)
    return "Unknown" if value.blank?

    "******#{value.to_s.last(4)}"
  end

  def parsed_lookup_state(value)
    allowed_states = %w[blank invalid not_found]
    value.to_s.in?(allowed_states) ? value.to_sym : nil
  end

  def parsed_lookup_error_key(value)
    return nil if value.blank?

    value.to_s.downcase.gsub(/[^a-z0-9]+/, "_").to_sym
  end

  def parsed_has_ucas_number(value)
    allowed_values = %w[yes no]
    value.to_s.in?(allowed_values) ? value.to_s : nil
  end

  def parsed_verification_mode(value)
    normalized = value.to_s
    normalized = "email" if normalized == "provide"

    allowed_values = %w[email student_reference no_identifier]
    normalized.in?(allowed_values) ? normalized : nil
  end

  def parsed_email_code_state(value)
    allowed_states = %w[blank invalid resent]
    value.to_s.in?(allowed_states) ? value.to_sym : nil
  end

  def has_ucas_number_from_session
    case session.dig(:form_data, :has_ucas_number)
    when true
      "yes"
    when false
      "no"
    end
  end

  def current_intake_year
    Time.current.year
  end

  def lookup_applicant_for_verification(email:, student_reference:)
    if student_reference.present?
      student_lookup_result = SalesforceService.check_applicant(student_reference, intake_year: current_intake_year)
      if student_lookup_result[:status] == :found
        return {
          applicant: student_lookup_result[:data],
          person_uid: student_lookup_result[:person_uid],
          current_intake_applications: student_lookup_result[:applications] || []
        }
      end
    end

    if email.present?
      email_lookup_result = SalesforceService.check_applicant(email, intake_year: current_intake_year)
      if email_lookup_result[:status] == :found
        return {
          applicant: email_lookup_result[:data],
          person_uid: email_lookup_result[:person_uid],
          current_intake_applications: email_lookup_result[:applications] || []
        }
      end
    end

    nil
  end

  def valid_student_reference?(value)
    value.to_s.match?(/\A[A-Za-z0-9-]+\z/)
  end

  def parsed_date_of_birth(value)
    return nil if value.blank?

    Date.iso8601(value.to_s)
  rescue ArgumentError
    nil
  end

  def apply_status_check_lookup_prefill!(applicant)
    clear_status_check_lookup_prefill!
    return unless applicant

    session[:form_data][:applicant_id] = applicant.id
    session[:form_data][:full_name] = applicant.full_name
    session[:form_data][:email] = applicant.email
    session[:form_data][:phone] = applicant.phone
    session[:form_data][:date_of_birth] = applicant.date_of_birth
    session[:form_data][:ucas_id] = applicant.ucas_id
    session[:form_data][:level] = applicant.clearing_level if applicant.clearing_level.in?(%w[UG PG])

    if applicant.clearing_course_code.present?
      prefill_course = Course.find_by(code: applicant.clearing_course_code.upcase)
      if prefill_course
        session[:form_data][:course_code] = prefill_course.code
        session[:form_data][:course_name] = prefill_course.name
      end
    end

    if applicant.clearing_tariff_points.present? && applicant.clearing_tariff_points.between?(0, 168)
      session[:form_data][:tariff_points] = applicant.clearing_tariff_points
    end

    unless applicant.clearing_gcse_requirements_met.nil?
      session[:form_data][:gcse_requirements_met] = applicant.clearing_gcse_requirements_met
    end

    unless applicant.clearing_other_requirements_met.nil?
      session[:form_data][:other_requirements_met] = applicant.clearing_other_requirements_met
    end

    session[:form_data][:pre_filled] = false
    session[:form_data][:prefill_source] = "status_check_verification_lookup"
  end

  def clear_status_check_lookup_prefill!
    session[:form_data].delete(:applicant_id)
    session[:form_data].delete(:full_name)
    session[:form_data].delete(:email)
    session[:form_data].delete(:phone)
    session[:form_data].delete(:date_of_birth)
    session[:form_data].delete(:ucas_id)
    session[:form_data].delete(:level)
    session[:form_data].delete(:course_code)
    session[:form_data].delete(:course_name)
    session[:form_data].delete(:tariff_points)
    session[:form_data].delete(:additional_requirements_met)
    session[:form_data].delete(:gcse_requirements_met)
    session[:form_data].delete(:other_requirements_met)
    session[:form_data].delete(:entry_requirements_required)
    session[:form_data].delete(:address)
    session[:form_data].delete(:privacy_notice_acknowledged)
    session[:form_data].delete(:pre_filled)
    session[:form_data].delete(:prefill_source)
  end

  def clear_status_check_email_verification_state!
    session[:form_data].delete(:status_check_pending_email_applicant_id)
    session[:form_data].delete(:status_check_pending_email_person_uid)
    session[:form_data].delete(:status_check_pending_email_has_current_intake_applications)
    session[:form_data].delete(:status_check_email_date_of_birth)
  end

  def clear_status_check_result_state!
    session[:form_data].delete(:status_check_result_person_uid)
    session[:form_data].delete(:status_check_rejected_course_codes)
  end

  def store_status_check_result_person_uid!(person_uid)
    clear_status_check_result_state!
    session[:form_data][:status_check_result_person_uid] = person_uid
  end

  def build_status_result_from_lookup!(lookup, fallback_ucas_id: nil)
    applications = lookup[:applications] || []
    primary_application = lookup[:primary_application] || applications.first
    @applicant = lookup[:data] || primary_application

    course_codes = applications.map(&:prior_interest).compact.uniq
    courses_by_code = Course.where(code: course_codes).index_by(&:code)

    entries = applications.map { |application| build_status_entry(application, courses_by_code) }
    @primary_status_entry = entries.find { |entry| entry[:application].id == primary_application&.id }
    @primary_status_entry ||= entries.first
    @additional_status_entries = entries.reject { |entry| entry == @primary_status_entry }

    primary_application_for_view = @primary_status_entry&.dig(:application) || @applicant
    @current_status = @primary_status_entry&.dig(:status_code).to_s
    @alert_reason = primary_application_for_view&.alert_reason
    @prior_interest = primary_application_for_view&.prior_interest
    @course_name = @primary_status_entry&.dig(:course_name)
    @student_reference_number = primary_application_for_view&.student_id.presence || @applicant&.student_id
    @masked_ucas_id = masked_ucas_id(@applicant&.ucas_id.presence || fallback_ucas_id)
    @status_label = @primary_status_entry&.dig(:status_label) || status_label(@current_status)
    @detail_title, @detail_body = detail_content_for_result(entries)
    @detail_body = @alert_reason if @alert_reason.present? && @current_status == "R_ALERT"
    @primary_action = primary_action_for(@current_status)
    @status_summary_heading = @current_status == "DOM_VOM_OFFERED" ? "Your current confirmation status is:" : "Your current application status is:"
    @primary_context_heading = @current_status == "DOM_VOM_OFFERED" ? "You have been invited to apply for:" : "Primary application"
    @additional_context_heading = @current_status == "DOM_VOM_OFFERED" ? "Other current-intake application statuses" : "Other current-intake applications"
    persist_rejected_course_codes_for_clearing!(applications, @current_status)
  end

  def build_status_entry(application, courses_by_code)
    status_code = normalized_status_code_for(application)
    detail_title, detail_body = detail_content_for(status_code)
    application_context_bits = []
    application_context_bits << application.student_id if application.student_id.present?
    application_context_bits << masked_ucas_id(application.ucas_id) if application.ucas_id.present?
    application_context = application_context_bits.presence || ["Application ##{application.id}"]

    {
      application: application,
      status_code: status_code,
      status_label: status_label(status_code),
      detail_title: detail_title,
      detail_body: detail_body,
      course_code: application.prior_interest,
      course_name: courses_by_code[application.prior_interest]&.name,
      application_context: application_context.join(" • ")
    }
  end

  def normalized_status_code_for(application)
    return "DOM_VOM_OFFERED" if application&.dom_vom_offered?

    application&.current_status.to_s
  end

  def persist_rejected_course_codes_for_clearing!(applications, primary_status_code)
    rejected_statuses = %w[R R_ALERT]
    rejected_codes = applications.filter_map do |application|
      status_code = normalized_status_code_for(application)
      next unless rejected_statuses.include?(status_code)

      application.prior_interest.to_s.upcase.presence
    end.uniq

    if rejected_codes.present? && primary_status_code.in?(rejected_statuses)
      session[:form_data][:status_check_rejected_course_codes] = rejected_codes
    else
      session[:form_data].delete(:status_check_rejected_course_codes)
    end
  end

  def status_label(status_code)
    case status_code
    when "DOM_VOM_OFFERED"
      "DOM/VOM offered"
    when "U/F"
      "Unconditional firm"
    when "C/F"
      "Conditional firm"
    when "U/I"
      "Unconditional insurance"
    when "C/I"
      "Conditional insurance"
    when "_/F", "_/I"
      "Decision pending update"
    when "_/_"
      "Application received"
    when "U/_", "C/_"
      "Action required"
    when "R_ALERT"
      "Further review required"
    when "R"
      "Unsuccessful"
    when "W", "D", "C/D", "U/D"
      "Withdrawn or declined"
    else
      status_code.presence || "Unknown"
    end
  end

  def detail_content_for(status_code)
    case status_code
    when "DOM_VOM_OFFERED"
      ["What does this mean?", DOM_VOM_OFFERED_EXPLANATION]
    when "C/F"
      ["What does this mean?", CONDITIONAL_EXPLANATION]
    when "U/F"
      [nil, nil]
    when "U/I", "C/I"
      ["What does this mean?", "You currently hold an insurance offer with Plymouth. Please review your latest update in UCAS Hub."]
    when "_/_"
      ["What does this mean?", "We have received your application and a decision has not yet been made. Please keep checking your UCAS Hub for updates."]
    when "_/F", "_/I"
      ["What does this mean?", "A decision has been made and is being transmitted to UCAS. Please refresh your UCAS Hub again shortly."]
    when "U/_", "C/_"
      ["What does this mean?", "There is an update on your application that needs your attention. Please check your UCAS Hub as soon as possible."]
    when "R_ALERT"
      ["What does this mean?", "We are unable to confirm your place right now. Please read the update in your UCAS Hub carefully."]
    when "R"
      ["What does this mean?", "Your application was not successful in this cycle. If vacancies remain, you may still be able to reapply through Clearing."]
    when "W", "D", "C/D", "U/D"
      ["What does this mean?", "This application was withdrawn or declined. You can start a new Clearing enquiry if you still want a place."]
    else
      [nil, nil]
    end
  end

  def detail_content_for_result(entries)
    status_codes = entries.map { |entry| entry[:status_code].to_s }
    return detail_content_for(@current_status) if status_codes.size <= 1

    multi_application_detail_content(status_codes)
  end

  def multi_application_detail_content(status_codes)
    combination = status_codes.uniq.sort

    case combination
    when %w[C/F C/I]
      ["What does this mean?", MULTI_CF_CI_EXPLANATION]
    when %w[C/F U/I]
      ["What does this mean?", MULTI_CF_UI_EXPLANATION]
    when %w[C/I U/F]
      ["What does this mean?", MULTI_UF_CI_EXPLANATION]
    when %w[U/F U/I]
      ["What does this mean?", MULTI_UF_UI_EXPLANATION]
    else
      [
        "What does this mean?",
        "You have more than one current-intake application status. Review each course update in UCAS Hub so you can decide your next step."
      ]
    end
  end

  def primary_action_for(status_code)
    case status_code
    when "DOM_VOM_OFFERED"
      {
        label: "Check UCAS hub",
        url: UCAS_HUB_URL,
        aria_label: "Open UCAS Hub to review your current offer",
        new_tab: true
      }
    when "U/F"
      {
        label: "View induction and enrolment",
        url: INDUCTION_URL,
        aria_label: "Open Plymouth induction and enrolment guidance",
        new_tab: true
      }
    when "U/I"
      {
        label: "Check course vacancies",
        url: clearing_level_select_path,
        aria_label: "Start checking course vacancies in Clearing",
        new_tab: false
      }
    when "C/F"
      {
        label: "Review outstanding conditions in Applicant Portal",
        url: nil,
        aria_label: "Review outstanding conditions in Applicant Portal",
        new_tab: false
      }
    when "C/I"
      {
        label: "Check firm-choice update in UCAS Hub",
        url: UCAS_HUB_URL,
        aria_label: "Open UCAS Hub to review your firm-choice update",
        new_tab: true
      }
    when "_/_"
      {
        label: "Check UCAS Hub for updates",
        url: UCAS_HUB_URL,
        aria_label: "Open UCAS Hub to check for application updates",
        new_tab: true
      }
    when "_/F", "_/I"
      {
        label: "Refresh UCAS Hub shortly",
        url: UCAS_HUB_URL,
        aria_label: "Open UCAS Hub to refresh your application status",
        new_tab: true
      }
    when "U/_", "C/_"
      {
        label: "Respond in UCAS Hub",
        url: UCAS_HUB_URL,
        aria_label: "Open UCAS Hub to respond to your application update",
        new_tab: true
      }
    when "R_ALERT"
      {
        label: "Start a new Clearing enquiry",
        url: clearing_level_select_path,
        aria_label: "Start a new Clearing enquiry",
        new_tab: false
      }
    when "R", "W", "D", "C/D", "U/D"
      {
        label: "Start a new Clearing enquiry",
        url: clearing_level_select_path,
        aria_label: "Start a new Clearing enquiry",
        new_tab: false
      }
    else
      {
        label: "Open UCAS Hub",
        url: UCAS_HUB_URL,
        aria_label: "Open UCAS Hub",
        new_tab: true
      }
    end
  end
end
