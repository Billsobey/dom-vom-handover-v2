class ClearingController < ApplicationController
  before_action :initialize_session, except: [:start]
  before_action :load_courses, only: [:course_select]
  before_action :load_result, only: [:result]
  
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
    
    if params[:action_choice].present?
      case params[:action_choice]
      when 'apply'
        redirect_to clearing_level_select_path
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
  end

  def level_select
    session[:clearing_step] = 'level_select'
    session[:form_data] ||= {}
    
    if params[:level].present?
      level = params[:level].upcase
      session[:form_data][:level] = level
      
      # CH-NAV-03: Redirect postgraduate students to exit page
      if level == 'PG'
        redirect_to clearing_pg_exit_path and return
      end

      redirect_to clearing_course_select_path
    end
  end

  def course_select
    session[:clearing_step] = 'course_select'
    session[:form_data] ||= {}
    
    if params[:course_code].present?
      course_code = params[:course_code].upcase
      course = Course.find_by(code: course_code)
      
      unless course
        flash[:alert] = 'Invalid course selection'
        redirect_to clearing_course_select_path and return
      end
      
      # CH-NAV-06: Pharmacy exclusion
      if course_code == 'M102' || course.name.downcase.include?('pharmacy')
        redirect_to clearing_pharmacy_exit_path and return
      end
      
      # CH-NAV-07: Medicine/Dental exclusion
      if ['A100', 'A206'].include?(course_code) || 
         course.name.downcase.include?('medicine') || 
         course.name.downcase.include?('dental')
        redirect_to clearing_medicine_exit_path and return
      end
      
      session[:form_data][:course_code] = course_code
      session[:form_data][:course_name] = course.name
      redirect_to clearing_grade_input_path and return
    end
    
    # Load courses for dropdown (already done by before_action)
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
      
      session[:form_data][:tariff_points] = tariff_points
      session[:form_data][:course_code] = params[:course_code] if params[:course_code].present?
      
      redirect_to clearing_result_path and return
    end
  end

  def result
    session[:clearing_step] = 'result'
    
    # Result loaded by before_action
    unless @result
      flash[:alert] = 'Session expired. Please start again.'
      redirect_to clearing_start_path and return
    end
    
    # Store result in session for later use
    session[:result] = @result
  end

  def ucas_lookup
    session[:clearing_step] = 'ucas_lookup'
    session[:form_data] ||= {}
    
    if params[:ucas_id].present?
      ucas_id = params[:ucas_id].gsub(/\s/, '')
      
      # Validate UCAS ID format (10 digits)
      unless ucas_id.match?(/^\d{10}$/)
        flash[:alert] = 'Please enter a valid 10-digit UCAS Personal ID'
        redirect_to clearing_ucas_lookup_path and return
      end
      
      session[:form_data][:ucas_id] = ucas_id
      
      # Search for existing applicant
      result = SalesforceService.search_by_ucas_id(ucas_id)
      
      if result[:status] == :found
        applicant = result[:data]
        session[:form_data][:applicant_id] = applicant.id
        session[:form_data][:full_name] = applicant.full_name
        session[:form_data][:email] = applicant.email
        session[:form_data][:phone] = applicant.phone
        session[:form_data][:date_of_birth] = applicant.date_of_birth
        session[:form_data][:pre_filled] = true
      else
        session[:form_data][:pre_filled] = false
      end
      
      redirect_to clearing_offer_complete_path and return
    end
  end

  def offer_complete
    session[:clearing_step] = 'offer_complete'
    session[:form_data] ||= {}

    if params[:skip_lookup].present?
      session[:form_data][:pre_filled] = false
      session[:form_data].delete(:applicant_id)
      session[:form_data].delete(:full_name)
      session[:form_data].delete(:email)
      session[:form_data].delete(:phone)
      session[:form_data].delete(:date_of_birth)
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
    
    if request.post?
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
        @enquiry_id = result[:enquiry_id]
        @email = applicant.email
        @course_code = course.code
        @course_name = course.name
        @capture_mode = 'complete'
        
        # Clear session after successful submission
        reset_clearing_session
        
        render :offer_complete
      else
        flash[:alert] = result[:message] || 'Error creating enquiry'
        redirect_to clearing_offer_complete_path
      end
    end
  end

  private

  def initialize_session
    session[:clearing_step] ||= 'start'
    session[:form_data] ||= {}
  end

  def load_courses
    @courses = Course.where(open: true).order(:name)
  end

  def load_result
    # Priority: params (from form POST) then session (from previous steps)
    course_code = params[:course_code].presence || session[:form_data][:course_code]
    tariff_raw = params[:grades]
    tariff_raw = nil if tariff_raw.is_a?(String) && tariff_raw.strip.empty?
    tariff_raw = session[:form_data][:tariff_points] if tariff_raw.nil?

    # Sync to session if we got them from params
    if params[:course_code].present? || params[:grades].present?
      session[:form_data][:course_code] = course_code
      session[:form_data][:tariff_points] = tariff_raw.to_i
      
      # Also sync course name if possible
      course = Course.find_by(code: course_code)
      session[:form_data][:course_name] = course.name if course
    end
    
    return unless course_code.present? && !tariff_raw.nil?

    tariff_points = tariff_raw.to_i
    
    # Call SalesforceService to make decision
    @result = SalesforceService.make_decision(course_code, tariff_points)
    
    # Log decision
    log_decision(@result, tariff_points)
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
    params.permit(:full_name, :date_of_birth, :email, :phone, :ucas_id)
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
end
