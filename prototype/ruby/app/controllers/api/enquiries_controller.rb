class Api::EnquiriesController < ApplicationController
  skip_before_action :verify_authenticity_token
  
  before_action :validate_enquiry_params
  
  def create
    # Create new enquiry and generate confirmation
    enquiry_data = enquiry_params
    
    # Find or create applicant
    applicant = find_or_create_applicant(enquiry_data)
    
    unless applicant
      render json: { error: 'Failed to create applicant', message: 'Invalid applicant data' }, status: :unprocessable_entity
      return
    end
    
    # Find course
    course = Course.find_by(code: enquiry_data[:course_code].upcase)
    
    unless course
      render json: { error: 'Course not found', message: "No course found with code: #{enquiry_data[:course_code]}" }, status: :not_found
      return
    end
    
    # Create clearing enquiry
    enquiry_details = {
      applicant_id: applicant.id,
      course_id: course.id,
      tariff_input: enquiry_data[:tariff_points]&.to_i,
      outcome: enquiry_data[:outcome] || 'VERBAL_OFFER_MADE'
    }
    
    result = SalesforceService.create_clearing_enquiry(enquiry_details)
    
    if result[:status] == :created
      response = {
        success: true,
        enquiry_id: result[:enquiry_id],
        message: 'Your application has been submitted successfully',
        email_sent: result[:email_sent],
        applicant: {
          id: applicant.id,
          full_name: applicant.full_name,
          email: applicant.email
        },
        course: {
          code: course.code,
          name: course.name
        }
      }
      
      render json: response, status: :created
    else
      render json: { error: 'Failed to create enquiry', message: result[:message] }, status: :unprocessable_entity
    end
  rescue => e
    Rails.logger.error("Enquiry API error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    render json: { error: 'Internal server error', message: e.message }, status: :internal_server_error
  end
  
  private
  
  def validate_enquiry_params
    required_params = [:full_name, :email, :course_code]
    missing_params = required_params.select { |param| params[param].blank? }
    
    if missing_params.any?
      render json: { 
        error: 'Missing required parameters', 
        missing: missing_params 
      }, status: :bad_request
    end
  end
  
  def enquiry_params
    params.permit(
      :full_name,
      :email,
      :phone,
      :ucas_id,
      :course_code,
      :level,
      :residency,
      :tariff_points,
      :outcome
    )
  end

  def find_or_create_applicant(data)
    # Try to find existing applicant by UCAS ID or email
    applicant = nil
    
    if data[:ucas_id].present?
      normalized_ucas = data[:ucas_id].gsub(/\s/, '')
      applicant = Applicant.find_by(ucas_id: normalized_ucas)
    end
    
    applicant ||= Applicant.find_by(email: data[:email]) if data[:email].present?
    
    # Create new applicant if not found
    unless applicant
      applicant = Applicant.create!(
        full_name: data[:full_name],
        email: data[:email],
        phone: data[:phone],
        ucas_id: data[:ucas_id]&.gsub(/\s/, ''),
        residency: data[:residency] || 'UK'
      )
    end
    
    applicant
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error("Failed to create applicant: #{e.message}")
    nil
  end
end
