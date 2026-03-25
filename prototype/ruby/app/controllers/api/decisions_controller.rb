class Api::DecisionsController < ApplicationController
  skip_before_action :verify_authenticity_token
  
  before_action :validate_decision_params
  
  def create
    # Calculate eligibility based on student data
    course_code = decision_params[:course_code]
    tariff_points = decision_params[:tariff_points].to_i
    additional_requirements_met = parse_additional_requirements_met(decision_params[:additional_requirements_met])
    
    # Validate inputs
    if course_code.blank?
      render json: { error: 'Course code is required' }, status: :unprocessable_entity
      return
    end
    
    if tariff_points < 0 || tariff_points > 168
      render json: { error: 'Tariff points must be between 0 and 168' }, status: :unprocessable_entity
      return
    end
    
    # Call SalesforceService to make decision
    result = SalesforceService.make_decision(
      course_code,
      tariff_points,
      additional_requirements_met: additional_requirements_met
    )
    
    # Log decision
    log_decision(result, tariff_points)
    
    # Format response
    response = format_decision_response(result)
    
    render json: response, status: :ok
  rescue => e
    Rails.logger.error("Decision API error: #{e.message}")
    render json: { error: 'Internal server error', message: e.message }, status: :internal_server_error
  end
  
  private
  
  def validate_decision_params
    unless params[:course_code].present? && params[:tariff_points].present?
      render json: { error: 'Missing required parameters: course_code, tariff_points' }, status: :bad_request
    end
  end
  
  def decision_params
    params.permit(:course_code, :tariff_points, :level, :residency, :additional_requirements_met)
  end

  def parse_additional_requirements_met(value)
    return nil if value.nil?
    if value.is_a?(String)
      value = value.strip
      return nil if value.empty?
    end

    ActiveModel::Type::Boolean.new.cast(value)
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

  def format_decision_response(result)
    {
      outcome: result[:outcome],
      reason: result[:reason],
      course_code: result[:course_code],
      course_name: result[:course_name],
      is_open: result[:is_open],
      gcse_requirements: result[:gcse_requirements],
      entry_requirements: result[:entry_requirements],
      script_type: result[:script_type],
      route_type: result[:route_type],
      academic_call_required: result[:academic_call_required],
      cross_sell_options: result[:cross_sell_options] || [],
      upsell_course: result[:upsell_course],
      tariff_gap: result[:tariff_gap],
      next_step: determine_next_step(result[:outcome])
    }
  end

  def determine_next_step(outcome)
    case outcome
    when 'VERBAL_OFFER_MADE', 'DIGITAL_OFFER', 'INTERVIEW_NEEDED', 'PORTFOLIO_NEEDED'
      'ucas_lookup'
    when 'REJECT', 'COURSE_CLOSED'
      'explore_alternatives'
    when 'NON_VERBAL_OFFER', 'REFER_ADMISSIONS'
      'refer_admissions'
    else
      'refer_admissions'
    end
  end
end
