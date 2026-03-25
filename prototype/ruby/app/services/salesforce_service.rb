# app/services/salesforce_service.rb
# Simulates Salesforce/CRM operations for Digital Offers
# Ported from MockSalesforce.js
class SalesforceService
  STATUS_PRECEDENCE = [
    "DOM_VOM_OFFERED",
    "U/F",
    "C/F",
    "U/I",
    "C/I",
    "U/_",
    "C/_",
    "_/F",
    "_/I",
    "_/_",
    "R_ALERT",
    "R",
    "W",
    "D",
    "C/D",
    "U/D"
  ].freeze

  STATUS_PRIORITY = STATUS_PRECEDENCE.each_with_index.to_h do |status_code, index|
    [status_code, STATUS_PRECEDENCE.length - index]
  end.freeze

  class << self
    # Searches for an existing applicant by student ID
    # @param student_id [String] Student ID or email
    # @return [Hash] { status: :found/:not_found, data: Applicant }
    def check_applicant(student_id, intake_year: Time.current.year)
      return { status: :not_found } if student_id.blank?

      normalized_identifier = student_id.to_s.gsub(/\s/, "")
      normalized_email = student_id.to_s.strip.downcase

      identifier_matches = []
      identifier_matches.concat(Applicant.where(student_id: [student_id.to_s, normalized_identifier]).to_a)
      identifier_matches.concat(Applicant.where(ucas_id: normalized_identifier).to_a)
      identifier_matches.concat(Applicant.where("LOWER(email) = ?", normalized_email).to_a)
      identifier_matches.concat(Applicant.where(person_uid: student_id.to_s).to_a)
      identifier_matches.uniq!(&:id)

      return { status: :not_found } if identifier_matches.empty?

      person_uid = resolve_person_uid(identifier_matches, intake_year: intake_year)
      return { status: :not_found } if person_uid.blank?

      current_intake_applications = Applicant.where(person_uid: person_uid, intake_year: intake_year).to_a
      primary_application = primary_application_for(current_intake_applications)
      primary_data = primary_application || latest_applicant(identifier_matches)

      {
        status: :found,
        data: primary_data,
        current_status: normalized_status_for(primary_data),
        alert_reason: primary_data&.alert_reason,
        prior_interest: primary_data&.prior_interest,
        applications: current_intake_applications,
        primary_application: primary_application,
        multiple_current_intake_applications: current_intake_applications.size > 1,
        person_uid: person_uid
      }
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
    def make_decision(course_code, tariff_points, additional_requirements_met: nil)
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
        tariff_input: tariff_points,
        is_open: course.open,
        gcse_requirements: course.gcse_requirements,
        entry_requirements: course.entry_requirements,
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
      outcome_result = OfferCalculatorService.calculate_outcome(course, tariff_points)

      if additional_requirements_met == false &&
         tariff_met_outcome?(outcome_result[:outcome]) &&
         course.confirmable_requirements_present?
        outcome_result = {
          outcome: 'NON_VERBAL_OFFER',
          reason: 'Tariff met, but additional entry requirements were not confirmed.'
        }
      end

      if outcome_result[:outcome] == "REJECT"
        outcome_result = outcome_result.merge(reject_cross_sell_context(course, tariff_points))
      end

      outcome_result.merge(base_result)
    end

    private

    def resolve_person_uid(identifier_matches, intake_year:)
      person_uids = identifier_matches.map(&:person_uid).compact.reject(&:blank?).uniq
      return nil if person_uids.empty?

      person_uids.max_by do |uid|
        current_intake = Applicant.where(person_uid: uid, intake_year: intake_year).to_a
        primary_current = primary_application_for(current_intake)
        primary_status_priority = STATUS_PRIORITY.fetch(normalized_status_for(primary_current), 0)
        populated_status_count = current_intake.count { |application| normalized_status_for(application).present? }
        latest_current = latest_applicant(current_intake)
        latest_any = Applicant.where(person_uid: uid).order(updated_at: :desc, id: :desc).first

        [
          current_intake.any? ? 1 : 0,
          primary_status_priority,
          populated_status_count,
          current_intake.size,
          latest_current&.updated_at || Time.at(0),
          latest_any&.updated_at || Time.at(0),
          latest_any&.id || 0
        ]
      end
    end

    def primary_application_for(applications)
      applications.max_by do |application|
        [
          STATUS_PRIORITY.fetch(normalized_status_for(application), 0),
          application.updated_at || Time.at(0),
          application.id || 0
        ]
      end
    end

    def normalized_status_for(applicant)
      return nil unless applicant
      return "DOM_VOM_OFFERED" if applicant.dom_vom_offered?

      applicant.current_status.to_s.presence
    end

    def latest_applicant(applications)
      applications.max_by do |application|
        [application.updated_at || Time.at(0), application.id || 0]
      end
    end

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

    def reject_cross_sell_context(course, student_tariff)
      cross_sell_options = parse_cross_sell_options(course)
      associated_foundation_course = associated_foundation_course_for(course, cross_sell_options)
      associated_foundation_eligible = foundation_course_eligible?(associated_foundation_course, student_tariff)

      foundation_cross_sell_courses = foundation_cross_sell_courses_for(cross_sell_options)
      eligible_foundation_options =
        foundation_cross_sell_courses
          .select { |foundation_course| foundation_course_eligible?(foundation_course, student_tariff) }
          .map { |foundation_course| course_option_payload(foundation_course) }

      alternative_foundation_options =
        if associated_foundation_course
          eligible_foundation_options.reject do |option|
            option[:code].to_s.casecmp?(associated_foundation_course.code.to_s)
          end
        else
          eligible_foundation_options
        end

      {
        cross_sell_options: cross_sell_options,
        associated_foundation_course: course_option_payload(associated_foundation_course),
        associated_foundation_eligible: associated_foundation_eligible,
        eligible_foundation_options: eligible_foundation_options,
        alternative_foundation_options: alternative_foundation_options,
        recommended_foundation_course: alternative_foundation_options.first
      }
    end

    def associated_foundation_course_for(course, cross_sell_options)
      foundation_cross_sell_courses = foundation_cross_sell_courses_for(cross_sell_options)
      return nil if foundation_cross_sell_courses.empty?

      base_name = course.name.to_s.strip
      return nil if base_name.blank?

      candidate_names = [
        "#{base_name} with Foundation",
        "#{base_name} with Foundation Year",
        "#{base_name} with Integrated Foundation Year"
      ]

      exact_match = foundation_cross_sell_courses.find do |foundation_course|
        candidate_names.any? { |candidate_name| foundation_course.name.to_s.casecmp?(candidate_name) }
      end
      return exact_match if exact_match

      foundation_suffix = /\s+with\s+(integrated\s+)?foundation(\s+year)?\s*\z/i
      base_without_foundation = base_name.gsub(foundation_suffix, "").strip
      return nil if base_without_foundation.blank?

      foundation_cross_sell_courses.find do |foundation_course|
        foundation_course.name.to_s.downcase.start_with?(base_without_foundation.downcase) &&
          foundation_course.name.to_s.match?(/foundation/i)
      end
    end

    def foundation_cross_sell_courses_for(cross_sell_options)
      cross_sell_options.filter_map do |option|
        option_hash = option.is_a?(Hash) ? option.with_indifferent_access : {}
        code = option_hash[:code].to_s.upcase.presence
        name = option_hash[:name].to_s.presence

        course =
          if code
            Course.find_by(code: code)
          elsif name
            Course.find_by("LOWER(name) = ?", name.downcase)
          end

        course if course&.is_foundation
      end.uniq(&:code)
    end

    def foundation_course_eligible?(course, student_tariff)
      course.present? && course.open && course.tariff_points.present? && student_tariff.to_i >= course.tariff_points.to_i
    end

    def course_option_payload(course)
      return nil unless course

      {
        code: course.code,
        name: course.name,
        tariff_points: course.tariff_points
      }
    end

    def tariff_met_outcome?(outcome)
      %w[VERBAL_OFFER_MADE DIGITAL_OFFER INTERVIEW_NEEDED INTERVIEW_REQUIRED PORTFOLIO_NEEDED UPSELL_OPPORTUNITY].include?(outcome)
    end
  end
end
