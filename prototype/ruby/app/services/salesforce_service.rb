# app/services/salesforce_service.rb
# Simulates Salesforce/CRM operations for Digital Offers
# Ported from MockSalesforce.js
class SalesforceService
  class << self
    # Searches for an existing applicant by student ID
    # @param student_id [String] Student ID or email
    # @return [Hash] { status: :found/:not_found, data: Applicant }
    def check_applicant(student_id)
      return { status: :not_found } if student_id.blank?

      applicant = Applicant.find_by(student_id: student_id) ||
                  Applicant.find_by(email: student_id)

      if applicant
        {
          status: :found,
          data: applicant,
          current_status: applicant.current_status,
          alert_reason: applicant.alert_reason,
          prior_interest: applicant.prior_interest
        }
      else
        { status: :not_found }
      end
    end

    # Searches for an applicant by UCAS Personal ID
    # Used to pre-populate details after offer
    # @param ucas_id [String] 10-digit UCAS Personal ID
    # @return [Hash] { status: :found/:not_found, data: Applicant }
    def search_by_ucas_id(ucas_id)
      return { status: :not_found } if ucas_id.blank?

      normalized_id = ucas_id.gsub(/\s/, '')
      applicant = Applicant.find_by(ucas_id: normalized_id)

      if applicant
        {
          status: :found,
          data: applicant,
          source: applicant.source
        }
      else
        { status: :not_found }
      end
    end

    # Creates a clearing enquiry record
    # @param details [Hash] Student and course details
    # @option details [Integer] :applicant_id
    # @option details [Integer] :course_id
    # @option details [Integer] :tariff_input
    # @option details [String] :outcome
    # @return [Hash] { status: :created, enquiry_id: String, details: ClearingEnquiry }
    def create_clearing_enquiry(details)
      enquiry_id = generate_enquiry_id

      enquiry = ClearingEnquiry.create!(
        enquiry_id: enquiry_id,
        applicant_id: details[:applicant_id],
        course_id: details[:course_id],
        tariff_input: details[:tariff_input],
        outcome: details[:outcome],
        email_sent: true
      )

      {
        status: :created,
        enquiry_id: enquiry_id,
        email_sent: true,
        details: enquiry
      }
    rescue ActiveRecord::RecordInvalid => e
      {
        status: :error,
        message: e.message
      }
    end

    # Decision engine - determines offer outcome based on course and tariff
    # @param course_code [String] UCAS course code
    # @param tariff_points [Integer] Student's tariff points
    # @return [Hash] Decision result with outcome and reasoning
    def make_decision(course_code, tariff_points)
      course = Course.find_by(code: course_code.upcase)

      unless course
        return {
          outcome: 'ERROR',
          reason: 'Course not found.',
          course_code: course_code
        }
      end

      base_result = {
        course: course_code,
        course_code: course_code,
        course_name: course.name,
        is_open: course.open,
        gcse_requirements: course.gcse_requirements,
        script_type: course.script_type,
        route_type: course.route_type,
        academic_call_required: course.academic_call_required
      }

      # CH-OUT-25: Course availability check
      unless course.open
        return base_result.merge(
          outcome: 'COURSE_CLOSED',
          reason: 'This course is not currently accepting applications.',
          cross_sell_options: parse_cross_sell_options(course)
        )
      end

      # CH-OUT-27: Up-sell check for foundation applicants
      if course.is_foundation && course.tariff_points && tariff_points >= course.tariff_points
        upsell_course = OfferCalculatorService.check_upsell(course, tariff_points)
        if upsell_course
          return base_result.merge(
            outcome: 'UPSELL_OPPORTUNITY',
            reason: "Tariff exceeds foundation requirements. Student may qualify for #{upsell_course.name}.",
            upsell_course: {
              code: upsell_course.code,
              name: upsell_course.name,
              tariff_points: upsell_course.tariff_points
            }
          )
        end
      end

      # Check tariff requirements
      unless course.tariff_points
        return base_result.merge(
          outcome: 'REFER_ADMISSIONS',
          reason: 'No tariff information available. Refer to Admissions.'
        )
      end

      # Calculate outcome
      OfferCalculatorService.calculate_outcome(course, tariff_points).merge(base_result)
    end

    private

    def generate_enquiry_id
      timestamp = Time.current.to_i.to_s[-6..]
      "CLR-#{timestamp}"
    end

    def parse_cross_sell_options(course)
      return [] unless course.cross_sell_options.is_a?(Array)

      course.cross_sell_options.map do |option_name|
        resolved = Course.find_by("LOWER(name) = ?", option_name.downcase)
        if resolved
          { code: resolved.code, name: resolved.name, tariff_points: resolved.tariff_points }
        else
          { name: option_name, code: nil, tariff_points: nil }
        end
      end
    end
  end
end
