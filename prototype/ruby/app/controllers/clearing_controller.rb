class ClearingController < ApplicationController
  EXCLUDED_COURSE_FALLBACKS = {
    "M102" => "MPharm (Hons) Pharmacy",
    "A100" => "MBBS Medicine",
    "A206" => "BDS Dentistry"
  }.freeze

  before_action :initialize_session, except: [:start]
  before_action :load_courses, only: [:course_select]
  before_action :load_result, only: [:outcome, :result]
  
  def start
    # Reset session and start new clearing flow
    reset_clearing_session
    session[:clearing_step] = 'start'
    session[:form_data] = {}
  end

  def triage_residency
    session[:clearing_step] = 'triage_residency'
    session[:form_data] ||= {}

    # This endpoint is primarily a POST handler from the start screen.
    return redirect_to(clearing_start_path) unless params[:residency].present?

    residency = params[:residency].to_s.upcase
    session[:form_data][:residency] = residency

    # CH-NAV-02: Redirect international students to exit page
    if residency == 'INTL'
      redirect_to clearing_international_exit_path and return
    end

    redirect_to clearing_triage_main_path
  end

  def triage_main
    session[:clearing_step] = 'triage_main'
    session[:form_data] ||= {}
    @selected_action = params[:action_choice].presence || session[:form_data][:triage_choice]

    return unless request.post?

    if params[:action_choice].blank?
      @triage_error = 'Select an option to continue.'
      return render :triage_main, status: :unprocessable_entity
    end

    session[:form_data][:triage_choice] = params[:action_choice]

    case params[:action_choice]
    when 'apply'
      redirect_to status_check_index_path
    when 'status'
      redirect_to status_check_index_path
    when 'withdraw'
      redirect_to clearing_withdrawal_info_path
    when 'change_course'
      redirect_to clearing_change_course_info_path
    when 'accommodation'
      redirect_to clearing_accommodation_info_path
    when 'defer'
      redirect_to clearing_deferral_info_path
    else
      redirect_to clearing_start_path
    end
  end

  def level_select
    session[:clearing_step] = 'level_select'
    session[:form_data] ||= {}
    @selected_level = params[:level].presence || session[:form_data][:level]

    return unless request.post?

    if params[:level].present?
      level = params[:level].upcase
      session[:form_data][:level] = level
      
      # CH-NAV-03: Redirect postgraduate students to exit page
      if level == 'PG'
        redirect_to clearing_pg_exit_path and return
      end

      redirect_to clearing_course_select_path
    else
      @level_error = 'Select a study level to continue.'
      render :level_select, status: :unprocessable_entity
    end
  end

  def course_select
    session[:clearing_step] = 'course_select'
    session[:form_data] ||= {}
    @selected_course_code = params[:course_code].presence || session[:form_data][:course_code]
    
    return unless request.post?

    if params[:course_code].present?
      course_code = params[:course_code].upcase

      if status_check_rejected_course_codes.include?(course_code)
        @selected_course_code = params[:course_code]
        @course_error = "You cannot start a new enquiry on a course that has already been rejected. Select a different course."
        return render :course_select, status: :unprocessable_entity
      end

      # Ensure specialist exclusions route even when course records are closed/missing.
      if course_code == "M102"
        redirect_to clearing_pharmacy_exit_path and return
      end

      if %w[A100 A206].include?(course_code)
        redirect_to clearing_medicine_exit_path and return
      end

      course = Course.find_by(code: course_code)
      
      unless course
        @selected_course_code = params[:course_code]
        @course_error = 'Select a valid course to continue.'
        return render :course_select, status: :unprocessable_entity
      end
      
      # CH-NAV-06: Pharmacy exclusion
      if course.name.downcase.include?('pharmacy')
        redirect_to clearing_pharmacy_exit_path and return
      end
      
      # CH-NAV-07: Medicine/Dental exclusion
      if course.name.downcase.include?('medicine') || 
         course.name.downcase.include?('dental')
        redirect_to clearing_medicine_exit_path and return
      end

      if !course.open && course.cross_sell_options.present?
        session[:form_data][:unavailable_course_code] = course.code
        session[:form_data][:unavailable_course_name] = course.name
        session[:form_data].delete(:course_code)
        session[:form_data].delete(:course_name)
        session[:form_data].delete(:additional_requirements_met)
        session[:form_data].delete(:gcse_requirements_met)
        session[:form_data].delete(:other_requirements_met)
        session[:form_data].delete(:entry_requirements_required)
        redirect_to clearing_no_vacancies_path and return
      end
      previous_course_code = session[:form_data][:course_code]
      session[:form_data][:course_code] = course_code
      session[:form_data][:course_name] = course.name
      session[:form_data].delete(:unavailable_course_code)
      session[:form_data].delete(:unavailable_course_name)
      clear_requirement_answers! if previous_course_code != course_code
      redirect_to clearing_grade_input_path and return
    end

    @course_error = 'Select a course to continue.'
    render :course_select, status: :unprocessable_entity
  end

  def no_vacancies
    session[:clearing_step] = "no_vacancies"
    session[:form_data] ||= {}

    unavailable_code = session[:form_data][:unavailable_course_code]
    @unavailable_course = Course.find_by(code: unavailable_code) if unavailable_code.present?

    unless @unavailable_course
      flash[:alert] = "Select a course to continue."
      redirect_to clearing_course_select_path and return
    end

    @cross_sell_courses = available_cross_sell_courses_for(@unavailable_course)

    if @cross_sell_courses.empty?
      redirect_to status_check_admissions_support_path(
        reason: "no_vacancies",
        course_code: @unavailable_course.code
      ) and return
    end

    @selected_cross_sell_code = params[:course_code].presence || session[:form_data][:course_code]
    @selected_cross_sell_code = nil unless @cross_sell_courses.any? { |course| course.code == @selected_cross_sell_code }

    return unless request.post?

    if params[:course_code].blank?
      @no_vacancies_error = "Select an alternative course to continue."
      return render :no_vacancies, status: :unprocessable_entity
    end

    selected_course = @cross_sell_courses.find { |course| course.code == params[:course_code].upcase }
    unless selected_course
      @selected_cross_sell_code = params[:course_code]
      @no_vacancies_error = "Select a valid alternative course to continue."
      return render :no_vacancies, status: :unprocessable_entity
    end

    session[:form_data][:course_code] = selected_course.code
    session[:form_data][:course_name] = selected_course.name
    session[:form_data].delete(:unavailable_course_code)
    session[:form_data].delete(:unavailable_course_name)
    session[:form_data].delete(:additional_requirements_met)
    session[:form_data].delete(:gcse_requirements_met)
    session[:form_data].delete(:other_requirements_met)
    session[:form_data].delete(:entry_requirements_required)

    redirect_to clearing_grade_input_path
  end

  def grade_input
    session[:clearing_step] = 'grade_input'
    session[:form_data] ||= {}
    
    if params[:grades].present?
      tariff_points = params[:grades].to_i
      
      # Validation
      if tariff_points < 0 || tariff_points > 168
        flash[:alert] = 'Please enter a valid tariff between 0 and 168'
        redirect_to clearing_grade_input_path and return
      end
      
      previous_tariff_points = session[:form_data][:tariff_points]
      session[:form_data][:tariff_points] = tariff_points
      session[:form_data][:course_code] = params[:course_code] if params[:course_code].present?
      clear_requirement_answers! if previous_tariff_points.to_i != tariff_points

      if session[:form_data][:course_code].present?
        course = Course.find_by(code: session[:form_data][:course_code])
        session[:form_data][:course_name] = course.name if course
      end

      redirect_to clearing_entry_requirements_path and return
    end
  end

  def entry_requirements
    session[:clearing_step] = 'entry_requirements'
    session[:form_data] ||= {}

    @course_code = session[:form_data][:course_code]
    @tariff_points = session[:form_data][:tariff_points]

    unless @course_code.present? && @tariff_points.present?
      flash[:alert] = 'Please provide tariff details first.'
      return redirect_to(clearing_grade_input_path)
    end

    @course = Course.find_by(code: @course_code)
    unless @course
      flash[:alert] = 'Course not found. Please start again.'
      return redirect_to(clearing_start_path)
    end

    session[:form_data][:course_name] = @course.name
    @other_entry_requirements = @course.parsed_other_entry_requirements
    @has_gcse_requirements = @course.gcse_requirements.present?
    @has_other_requirements = @other_entry_requirements[:items].present?
    @base_result = SalesforceService.make_decision(@course_code, @tariff_points.to_i, additional_requirements_met: nil)
    @entry_requirements_required = entry_requirements_applicable?(@course, @base_result)
    session[:form_data][:entry_requirements_required] = @entry_requirements_required

    unless @entry_requirements_required
      session[:form_data].delete(:additional_requirements_met)
      session[:form_data].delete(:gcse_requirements_met)
      session[:form_data].delete(:other_requirements_met)
      return redirect_to(clearing_outcome_path)
    end

    @gcse_requirements_met = session[:form_data][:gcse_requirements_met]
    @other_requirements_met = session[:form_data][:other_requirements_met]

    return unless request.post?

    if missing_requirement_answers?
      @entry_requirements_error = 'Select yes or no for each requirement section to continue.'
      return render :entry_requirements, status: :unprocessable_entity
    end

    session[:form_data][:gcse_requirements_met] = cast_boolean_param(params[:gcse_requirements_met]) if @has_gcse_requirements
    session[:form_data][:other_requirements_met] = cast_boolean_param(params[:other_requirements_met]) if @has_other_requirements
    session[:form_data][:additional_requirements_met] = all_requirements_confirmed?
    redirect_to clearing_outcome_path
  end

  def outcome
    session[:clearing_step] = "outcome"

    unless @result
      flash[:alert] = "Session expired. Please start again."
      redirect_to clearing_start_path and return
    end

    session[:result] = @result
    @outcome_state = ClearingOutcomeMapper.state_for(@result)
    @outcome_screen_id = ClearingOutcomeMapper.screen_id_for(@result)
    @badge_label, @badge_class = ClearingOutcomeMapper.badge_for(@outcome_state)
    @back_path = session.dig(:form_data, :entry_requirements_required) ? clearing_entry_requirements_path : clearing_grade_input_path
    @primary_path = outcome_primary_path(@outcome_state)
    @primary_label = outcome_primary_label(@outcome_state)
    @upsell_selected_route = session.dig(:form_data, :upsell_route).presence
    @foundation_alternative_selected_code =
      session.dig(:form_data, :foundation_alternative_code).to_s.upcase.presence ||
      session.dig(:form_data, :crosssell_foundation_code).to_s.upcase.presence
    @foundation_alternative_dropdown_code = nil

    if @outcome_state == :eligible_upsell
      @primary_path = clearing_outcome_path
      @primary_label = "Review courses"
      return handle_eligible_upsell_selection if request.post?
    elsif @outcome_state == :not_eligible_downsell
      @primary_path = clearing_outcome_path
      @primary_label = "Choose foundation route"
      return handle_not_eligible_downsell_selection if request.post?
    elsif @outcome_state.in?([:not_eligible_related_foundation, :not_eligible_alternative_foundation])
      @primary_path = clearing_outcome_path
      @primary_label = @outcome_state == :not_eligible_related_foundation ? "Complete your details" : "Review courses"
      prepare_not_eligible_foundation_alternative_options
      return handle_not_eligible_foundation_alternative_selection if request.post?
    elsif request.post?
      return redirect_to(@primary_path)
    end
  end

  def result
    session[:clearing_step] = "result"
    completed_enquiry = session[:completed_enquiry]

    if completed_enquiry.present?
      @result ||= session[:result]
      @result ||= {
        outcome: "DIGITAL_OFFER",
        course_name: completed_enquiry[:course_name],
        course_code: completed_enquiry[:course_code]
      }
      @contact_email = completed_enquiry[:email]
      @course_name = completed_enquiry[:course_name]
      @course_code = completed_enquiry[:course_code]
      @email = completed_enquiry[:email]
      @enquiry_id = completed_enquiry[:enquiry_id]
      session[:result] = @result
      return
    end

    if @result.present?
      redirect_to clearing_outcome_path and return
    end

    flash[:alert] = "Session expired. Please start again."
    redirect_to clearing_start_path
  end

  def ucas_lookup
    session[:clearing_step] = 'ucas_lookup'
    session[:form_data] ||= {}
    @course_code = session[:form_data][:course_code]
    @course_name = session[:form_data][:course_name]
    @no_ucas_confirmed = session[:form_data][:has_ucas_number] == false
    @ucas_id = params[:ucas_id].presence || session[:form_data][:ucas_id]
    @lookup_state = params[:lookup_state].to_s.in?(%w[blank invalid not_found]) ? params[:lookup_state].to_sym : nil
    @lookup_resolution = params[:resolution].to_s
    session[:form_data][:skip_lookup] = false unless @no_ucas_confirmed

    if @no_ucas_confirmed
      session[:form_data][:skip_lookup] = true
      session[:form_data][:pre_filled] = false
      clear_prefilled_lookup_data
      return redirect_to(clearing_offer_complete_path(skip_lookup: true))
    end

    return unless request.post?

    @ucas_id = params[:ucas_id].to_s.gsub(/\s/, '')

    if @lookup_resolution == 'no_ucas'
      session[:form_data][:has_ucas_number] = false
      session[:form_data][:skip_lookup] = true
      session[:form_data][:pre_filled] = false
      clear_prefilled_lookup_data
      return redirect_to(clearing_offer_complete_path(skip_lookup: true))
    end

    if @ucas_id.blank?
      @lookup_state = :blank
      return render :ucas_lookup
    end

    unless @ucas_id.match?(/^\d{10}$/)
      @lookup_state = :invalid
      return render :ucas_lookup
    end

    session[:form_data][:ucas_id] = @ucas_id

    result = SalesforceService.search_by_ucas_id(@ucas_id)

    if result[:status] == :found
      applicant = result[:data]
      session[:form_data][:applicant_id] = applicant.id
      session[:form_data][:full_name] = applicant.full_name
      session[:form_data][:email] = applicant.email
      session[:form_data][:phone] = applicant.phone
      session[:form_data][:date_of_birth] = applicant.date_of_birth
      session[:form_data][:pre_filled] = true
      session[:form_data][:skip_lookup] = false

      redirect_to clearing_offer_complete_path and return
    end

    session[:form_data][:pre_filled] = false
    clear_prefilled_lookup_data
    @lookup_state = :not_found
    render :ucas_lookup
  end

  def offer_complete
    session[:clearing_step] = 'offer_complete'
    session[:form_data] ||= {}
    current_outcome = session.dig(:result, :outcome)

    unless %w[VERBAL_OFFER_MADE DIGITAL_OFFER].include?(current_outcome)
      redirect_to clearing_outcome_path and return
    end

    if params[:skip_lookup].present?
      session[:form_data][:skip_lookup] = true
      session[:form_data][:pre_filled] = false
      unless session[:form_data][:prefill_source] == "status_check_verification_lookup"
        session[:form_data].delete(:applicant_id)
        session[:form_data].delete(:full_name)
        session[:form_data].delete(:email)
        session[:form_data].delete(:phone)
        session[:form_data].delete(:date_of_birth)
      end
    end

    # Pre-fill data if available
    @pre_filled = session[:form_data][:pre_filled] || false
    @capture_mode = @pre_filled ? 'confirm' : 'new'
    @full_name = session[:form_data][:full_name]
    @date_of_birth = session[:form_data][:date_of_birth]
    @email = session[:form_data][:email]
    @phone = session[:form_data][:phone]
    @ucas_id = session[:form_data][:ucas_id]
    @course_code = session[:form_data][:course_code]
    @course_name = session[:form_data][:course_name]
    if @course_name.blank? && @course_code.present?
      course = Course.find_by(code: @course_code)
      @course_name = course&.name
      session[:form_data][:course_name] = @course_name if @course_name.present?
    end
    @address = session[:form_data][:address]
    @privacy_notice_acknowledged = session[:form_data][:privacy_notice_acknowledged] == true
    @capture_back_path =
      if @capture_mode == 'new' && session.dig(:form_data, :skip_lookup)
        clearing_outcome_path
      else
        clearing_ucas_lookup_path
      end
    
    if request.post?
      if @capture_mode == 'new'
        @address = params[:address].to_s.strip
        @privacy_notice_acknowledged = ActiveModel::Type::Boolean.new.cast(params[:privacy_notice_acknowledged]) == true

        unless @privacy_notice_acknowledged
          @full_name = params[:full_name]
          @date_of_birth = params[:date_of_birth]
          @email = params[:email]
          @phone = params[:phone]
          @ucas_id = params[:ucas_id]
          flash.now[:alert] = 'Confirm you have read the privacy notice to continue.'
          return render :offer_complete, status: :unprocessable_entity
        end

        session[:form_data][:address] = @address if @address.present?
        session[:form_data][:privacy_notice_acknowledged] = true
      end

      # Create or find applicant
      applicant = find_or_create_applicant(applicant_params)
      
      unless applicant
        flash[:alert] = 'Error creating enquiry. Please try again.'
        redirect_to clearing_offer_complete_path and return
      end

      course = Course.find_by(code: session[:form_data][:course_code])
      unless course
        flash[:alert] = 'Course not found. Please start again.'
        redirect_to clearing_start_path and return
      end
      
      # Create clearing enquiry
      enquiry_details = {
        applicant_id: applicant.id,
        course_id: course.id,
        tariff_input: session[:form_data][:tariff_points],
        outcome: session[:result]&.dig(:outcome) || 'VERBAL_OFFER_MADE'
      }
      
      result = SalesforceService.create_clearing_enquiry(enquiry_details)
      
      if result[:status] == :created
        completed_enquiry = {
          enquiry_id: result[:enquiry_id],
          email: applicant.email,
          course_code: course.code,
          course_name: course.name,
          entry_requirements_required: session.dig(:form_data, :entry_requirements_required) == true
        }

        final_result = {
          outcome: "DIGITAL_OFFER",
          course_name: course.name,
          course_code: course.code
        }

        # Clear working session after successful submission, while keeping confirmation data.
        reset_clearing_session
        session[:completed_enquiry] = completed_enquiry
        session[:result] = final_result

        redirect_to clearing_result_path and return
      else
        flash[:alert] = result[:message] || 'Error creating enquiry'
        redirect_to clearing_offer_complete_path
      end
    end
  end

  private

  def handle_eligible_upsell_selection
    @upsell_selected_route = params[:upsell_route].to_s
    allowed_routes = %w[full foundation]

    unless allowed_routes.include?(@upsell_selected_route)
      @upsell_error = "Select the route you want to continue with."
      return render(:outcome, status: :unprocessable_entity)
    end

    selected_course = selected_course_for_upsell_route(@upsell_selected_route)
    unless selected_course
      flash[:alert] = "The full course is no longer available. Continue with the foundation route or choose another course."
      return redirect_to(clearing_outcome_path)
    end

    session[:form_data][:upsell_route] = @upsell_selected_route
    session[:form_data].delete(:foundation_alternative_code)
    session[:form_data].delete(:crosssell_foundation_code)
    session[:form_data][:course_code] = selected_course[:code]
    session[:form_data][:course_name] = selected_course[:name]
    session[:result][:course_code] = selected_course[:code]
    session[:result][:course_name] = selected_course[:name]
    session[:result][:outcome] = "VERBAL_OFFER_MADE"

    if prefilled_upsell_applicant_data?
      return redirect_to(clearing_result_path) if complete_upsell_enquiry_from_prefill(selected_course)
    end

    redirect_to clearing_offer_complete_path(skip_lookup: true)
  end

  def selected_course_for_upsell_route(route)
    if route == "full"
      upsell_code = @result.dig(:upsell_course, :code).to_s.upcase
      upsell_course = Course.find_by(code: upsell_code)
      return nil unless upsell_course&.open

      { code: upsell_course.code, name: upsell_course.name }
    else
      { code: @result[:course_code], name: @result[:course_name] }
    end
  end

  def handle_not_eligible_downsell_selection
    selected_course = selected_foundation_course_for_downsell
    unless selected_course
      flash[:alert] = "The foundation route is no longer available. Please choose another course."
      return redirect_to(clearing_course_select_path)
    end

    session[:form_data][:course_code] = selected_course[:code]
    session[:form_data][:course_name] = selected_course[:name]
    session[:result][:course_code] = selected_course[:code]
    session[:result][:course_name] = selected_course[:name]
    session[:result][:outcome] = "VERBAL_OFFER_MADE"

    redirect_to clearing_offer_complete_path(skip_lookup: true)
  end

  def selected_foundation_course_for_downsell
    cross_sell_options = Array(@result[:cross_sell_options])

    cross_sell_options.each do |option|
      option_hash =
        if option.respond_to?(:with_indifferent_access)
          option.with_indifferent_access
        elsif option.is_a?(Hash)
          option
        else
          {}
        end
      option_code = option_hash[:code].to_s.upcase
      option_name = option_hash[:name].to_s

      if option_code.present?
        course = Course.find_by(code: option_code)
        return { code: course.code, name: course.name } if course&.open && course.is_foundation
      end

      next if option_name.blank?

      course = Course.where(is_foundation: true, open: true).find_by("LOWER(name) = ?", option_name.downcase)
      return { code: course.code, name: course.name } if course
    end

    nil
  end

  def prepare_not_eligible_foundation_alternative_options
    @foundation_alternative_options = selectable_foundation_alternative_options
    recommended_from_result = @result[:recommended_foundation_course]
    @recommended_foundation_option =
      resolve_foundation_alternative_option(recommended_from_result) || @foundation_alternative_options.first
    @foundation_alternative_selected_code ||= @recommended_foundation_option&.dig(:code)
    unless @foundation_alternative_options.any? { |option| option[:code].to_s.casecmp?(@foundation_alternative_selected_code.to_s) }
      @foundation_alternative_selected_code = @recommended_foundation_option&.dig(:code)
    end
  end

  def handle_not_eligible_foundation_alternative_selection
    @foundation_alternative_dropdown_code = params[:foundation_course_code].to_s.upcase.presence
    @foundation_alternative_selected_code = params[:recommended_foundation_code].to_s.upcase.presence || @foundation_alternative_selected_code
    prepare_not_eligible_foundation_alternative_options

    selected_code =
      @foundation_alternative_dropdown_code.presence ||
      @foundation_alternative_selected_code.presence ||
      @recommended_foundation_option&.dig(:code)

    selected_course = @foundation_alternative_options.find { |option| option[:code].to_s.casecmp?(selected_code.to_s) }
    unless selected_course
      @foundation_alternative_error = "Select a foundation course to continue."
      return render(:outcome, status: :unprocessable_entity)
    end

    session[:form_data][:foundation_alternative_code] = selected_course[:code]
    session[:form_data].delete(:crosssell_foundation_code)
    session[:form_data].delete(:upsell_route)
    session[:form_data][:course_code] = selected_course[:code]
    session[:form_data][:course_name] = selected_course[:name]
    session[:result][:course_code] = selected_course[:code]
    session[:result][:course_name] = selected_course[:name]
    session[:result][:outcome] = "VERBAL_OFFER_MADE"

    redirect_to clearing_offer_complete_path(skip_lookup: true)
  end

  def selectable_foundation_alternative_options
    tariff_points = session.dig(:form_data, :tariff_points).to_i
    options_from_result = Array(@result[:alternative_foundation_options]).filter_map do |option|
      resolve_foundation_alternative_option(option)
    end
    return options_from_result.uniq { |option| option[:code] } if options_from_result.present?

    Array(@result[:cross_sell_options]).filter_map do |option|
      resolved = resolve_foundation_alternative_option(option)
      next unless resolved
      next unless resolved[:tariff_points].present? && tariff_points >= resolved[:tariff_points].to_i

      resolved
    end.uniq { |option| option[:code] }
  end

  def resolve_foundation_alternative_option(option)
    option_hash = option.respond_to?(:with_indifferent_access) ? option.with_indifferent_access : {}
    option_code = option_hash[:code].to_s.upcase.presence
    option_name = option_hash[:name].to_s.presence

    course =
      if option_code
        Course.find_by(code: option_code)
      elsif option_name
        Course.find_by("LOWER(name) = ?", option_name.downcase)
      end

    return nil unless course&.is_foundation && course.open

    { code: course.code, name: course.name, tariff_points: course.tariff_points }
  end

  def prefilled_upsell_applicant_data?
    prefill_source = session.dig(:form_data, :prefill_source)
    pre_filled = session.dig(:form_data, :pre_filled) == true
    has_identity_fields = %i[full_name email phone date_of_birth].all? { |key| session.dig(:form_data, key).present? }
    (prefill_source == "status_check_verification_lookup" || pre_filled) && has_identity_fields
  end

  def complete_upsell_enquiry_from_prefill(selected_course)
    applicant_attributes = ActionController::Parameters.new(
      full_name: session.dig(:form_data, :full_name),
      date_of_birth: session.dig(:form_data, :date_of_birth),
      email: session.dig(:form_data, :email),
      phone: session.dig(:form_data, :phone),
      ucas_id: session.dig(:form_data, :ucas_id)
    ).permit(:full_name, :date_of_birth, :email, :phone, :ucas_id)

    applicant = find_or_create_applicant(applicant_attributes)
    return false unless applicant

    course = Course.find_by(code: selected_course[:code])
    return false unless course

    enquiry_details = {
      applicant_id: applicant.id,
      course_id: course.id,
      tariff_input: session.dig(:form_data, :tariff_points),
      outcome: "VERBAL_OFFER_MADE"
    }

    result = SalesforceService.create_clearing_enquiry(enquiry_details)
    return false unless result[:status] == :created

    completed_enquiry = {
      enquiry_id: result[:enquiry_id],
      email: applicant.email,
      course_code: course.code,
      course_name: course.name,
      entry_requirements_required: session.dig(:form_data, :entry_requirements_required) == true
    }

    final_result = {
      outcome: "DIGITAL_OFFER",
      course_name: course.name,
      course_code: course.code
    }

    reset_clearing_session
    session[:completed_enquiry] = completed_enquiry
    session[:result] = final_result
    true
  end

  def outcome_primary_path(outcome_state)
    case ClearingOutcomeMapper.primary_path_for(outcome_state)
    when :offer_capture_new
      clearing_offer_complete_path(skip_lookup: true)
    when :course_select
      clearing_course_select_path
    when :contact_admissions
      ClearingOutcomeMapper::OUTCOME_PHONE_CTA
    else
      clearing_start_path
    end
  end

  def outcome_primary_label(outcome_state)
    case ClearingOutcomeMapper.primary_path_for(outcome_state)
    when :offer_capture_new
      "Complete your details"
    when :course_select
      outcome_state == :not_eligible_downsell ? "Complete your details" : "Review courses"
    when :contact_admissions
      "Contact Admissions"
    else
      "Start over"
    end
  end

  def initialize_session
    session[:clearing_step] ||= 'start'
    session[:form_data] ||= {}
  end

  def load_courses
    excluded_codes = EXCLUDED_COURSE_FALLBACKS.keys
    blocked_codes = status_check_rejected_course_codes
    @courses = Course.all.select do |course|
      next false if blocked_codes.include?(course.code)

      course.open || excluded_codes.include?(course.code) || course.cross_sell_options.present?
    end

    existing_codes = @courses.map(&:code)
    (excluded_codes - existing_codes).each do |code|
      next if blocked_codes.include?(code)

      @courses << Course.new(code: code, name: EXCLUDED_COURSE_FALLBACKS.fetch(code))
    end

    @courses.sort_by!(&:name)
  end

  def available_cross_sell_courses_for(course)
    blocked_codes = status_check_rejected_course_codes
    Array(course.cross_sell_options).filter_map do |option_name|
      resolved_course = Course.find_by("LOWER(name) = ?", option_name.to_s.downcase)
      resolved_course if resolved_course&.open && !blocked_codes.include?(resolved_course.code)
    end.uniq(&:code)
  end

  def load_result
    # Priority: params (from form POST) then session (from previous steps)
    course_code = params[:course_code].presence || session[:form_data][:course_code]
    tariff_raw = params[:grades]
    tariff_raw = nil if tariff_raw.is_a?(String) && tariff_raw.strip.empty?
    tariff_raw = session[:form_data][:tariff_points] if tariff_raw.nil?

    additional_requirements_met = additional_requirements_met_param

    # Sync to session if we got them from params
    if params[:course_code].present? || params[:grades].present?
      session[:form_data][:course_code] = course_code
      session[:form_data][:tariff_points] = tariff_raw.to_i
      session[:form_data].delete(:entry_requirements_required)
      session[:form_data].delete(:additional_requirements_met) unless params.key?(:additional_requirements_met)
      session[:form_data].delete(:gcse_requirements_met)
      session[:form_data].delete(:other_requirements_met)
      
      # Also sync course name if possible
      course = Course.find_by(code: course_code)
      session[:form_data][:course_name] = course.name if course
    end

    session[:form_data][:additional_requirements_met] = additional_requirements_met unless additional_requirements_met.nil?

    return unless course_code.present? && !tariff_raw.nil?

    tariff_points = tariff_raw.to_i
    course = Course.find_by(code: course_code)

    if session[:form_data][:entry_requirements_required].nil?
      base_result = SalesforceService.make_decision(course_code, tariff_points, additional_requirements_met: nil)
      session[:form_data][:entry_requirements_required] = entry_requirements_applicable?(course, base_result)
    end

    # Call SalesforceService to make decision
    @result = SalesforceService.make_decision(
      course_code,
      tariff_points,
      additional_requirements_met: session[:form_data][:additional_requirements_met]
    )

    blocked_codes = status_check_rejected_course_codes
    if blocked_codes.present?
      %i[cross_sell_options eligible_foundation_options alternative_foundation_options].each do |key|
        next unless @result[key].is_a?(Array)

        @result[key] = @result[key].reject do |option|
          blocked_codes.include?(option[:code].to_s.upcase)
        end
      end

      if @result[:recommended_foundation_course].is_a?(Hash) &&
         blocked_codes.include?(@result.dig(:recommended_foundation_course, :code).to_s.upcase)
        @result[:recommended_foundation_course] = Array(@result[:alternative_foundation_options]).first
      end

      if @result[:associated_foundation_course].is_a?(Hash) &&
         blocked_codes.include?(@result.dig(:associated_foundation_course, :code).to_s.upcase)
        @result[:associated_foundation_course] = nil
        @result[:associated_foundation_eligible] = false
      end
    end

    # Log decision
    log_decision(@result, tariff_points)
  end

  def status_check_rejected_course_codes
    Array(session.dig(:form_data, :status_check_rejected_course_codes))
      .map { |code| code.to_s.upcase.presence }
      .compact
      .uniq
  end

  def additional_requirements_met_param
    return nil unless params.key?(:additional_requirements_met)

    value = params[:additional_requirements_met]
    if value.is_a?(String)
      value = value.strip
      return nil if value.empty?
    end

    ActiveModel::Type::Boolean.new.cast(value)
  end

  def cast_boolean_param(value)
    return nil if value.nil?
    return nil if value.is_a?(String) && value.strip.empty?

    ActiveModel::Type::Boolean.new.cast(value)
  end

  def missing_requirement_answers?
    return true if @has_gcse_requirements && cast_boolean_param(params[:gcse_requirements_met]).nil?
    return true if @has_other_requirements && cast_boolean_param(params[:other_requirements_met]).nil?

    false
  end

  def all_requirements_confirmed?
    confirmed = true
    confirmed &&= session[:form_data][:gcse_requirements_met] if @has_gcse_requirements
    confirmed &&= session[:form_data][:other_requirements_met] if @has_other_requirements
    confirmed
  end

  def entry_requirements_applicable?(course, decision_result)
    return false unless course.present?
    return false unless course.confirmable_requirements_present?

    tariff_met_path_for_requirements_screen?(decision_result[:outcome])
  end

  def tariff_met_path_for_requirements_screen?(outcome)
    %w[VERBAL_OFFER_MADE DIGITAL_OFFER INTERVIEW_NEEDED INTERVIEW_REQUIRED PORTFOLIO_NEEDED UPSELL_OPPORTUNITY].include?(outcome)
  end

  def clear_prefilled_lookup_data
    session[:form_data].delete(:applicant_id)
    session[:form_data].delete(:full_name)
    session[:form_data].delete(:email)
    session[:form_data].delete(:phone)
    session[:form_data].delete(:date_of_birth)
    session[:form_data].delete(:prefill_source)
  end

  def clear_requirement_answers!
    session[:form_data].delete(:additional_requirements_met)
    session[:form_data].delete(:gcse_requirements_met)
    session[:form_data].delete(:other_requirements_met)
    session[:form_data].delete(:entry_requirements_required)
  end

  def log_decision(result, tariff_points)
    course = Course.find_by(code: result[:course_code])
    return unless course
    
    DecisionLog.create(
      course: course,
      tariff_input: tariff_points,
      decision_outcome: result[:outcome],
      reason: result[:reason]
    )
  rescue => e
    Rails.logger.error("Failed to log decision: #{e.message}")
  end

  def find_or_create_applicant(params)
    normalized_ucas_id = params[:ucas_id].to_s.gsub(/\s/, '').presence

    # Try to find existing applicant (prefer explicit session match)
    applicant = nil
    if session[:form_data][:applicant_id]
      applicant = Applicant.find_by(id: session[:form_data][:applicant_id])
    end

    # Secondary matching to avoid dupes
    applicant ||= Applicant.find_by(ucas_id: normalized_ucas_id) if normalized_ucas_id
    applicant ||= Applicant.find_by(email: params[:email]) if params[:email].present?

    attrs = {
      full_name: params[:full_name],
      email: params[:email],
      phone: params[:phone],
      ucas_id: normalized_ucas_id,
      date_of_birth: params[:date_of_birth],
      residency: session[:form_data][:residency] || (applicant&.residency.presence) || 'UK'
    }

    if applicant
      applicant.update!(attrs)
    else
      applicant = Applicant.create!(attrs)
    end

    session[:form_data][:applicant_id] = applicant.id
    session[:form_data][:full_name] = applicant.full_name
    session[:form_data][:email] = applicant.email
    session[:form_data][:phone] = applicant.phone
    session[:form_data][:date_of_birth] = applicant.date_of_birth
    session[:form_data][:ucas_id] = applicant.ucas_id

    applicant
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error("Failed to create applicant: #{e.message}")
    nil
  end

  def applicant_params
    params.permit(:full_name, :date_of_birth, :email, :phone, :ucas_id, :address, :privacy_notice_acknowledged)
  end
  
  # Info/Exit page actions
  public
  
  def international_exit
    session[:clearing_step] = 'international_exit'
  end
  
  def withdrawal_info
    session[:clearing_step] = 'withdrawal_info'
  end
  
  def change_course_info
    session[:clearing_step] = 'change_course_info'
  end
  
  def accommodation_info
    session[:clearing_step] = 'accommodation_info'
  end
  
  def deferral_info
    session[:clearing_step] = 'deferral_info'
  end
  
  def pg_exit
    session[:clearing_step] = 'pg_exit'
  end
  
  def pharmacy_exit
    session[:clearing_step] = 'pharmacy_exit'
  end
  
  def medicine_exit
    session[:clearing_step] = 'medicine_exit'
  end

  def top_up_info
    session[:clearing_step] = 'top_up_info'
  end
end
