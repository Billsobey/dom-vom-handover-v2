# app/services/offer_calculator_service.rb
# Tariff comparison and offer calculation logic
# Ported from MockSalesforce.js decision logic
class OfferCalculatorService
  class << self
    # Calculate offer outcome based on tariff comparison
    # @param course [Course] The course being applied to
    # @param student_tariff [Integer] Student's tariff points
    # @return [Hash] { outcome: String, reason: String, ... }
    def calculate_outcome(course, student_tariff)
      required_tariff = course.tariff_points

      return refer_to_admissions unless required_tariff

      if student_tariff >= required_tariff
        route_based_outcome(course)
      else
        tariff_not_met_outcome(course, student_tariff, required_tariff)
      end
    end

    # Check if foundation applicant qualifies for full degree (upsell)
    # @param foundation_course [Course] Foundation course
    # @param student_tariff [Integer] Student's tariff points
    # @return [Course, nil] Full course if upsell possible, nil otherwise
    def check_upsell(foundation_course, student_tariff)
      return nil unless foundation_course.is_foundation

      base_name = extract_base_course_name(foundation_course.name)
      return nil unless base_name

      # Find full course matching base name
      full_course = Course.where(is_foundation: false)
                          .where("LOWER(name) LIKE ?", "%#{base_name.downcase}%")
                          .where("tariff_points <= ?", student_tariff)
                          .where.not(tariff_points: nil)
                          .first

      full_course
    end

    private

    # Extract base course name from foundation course name
    # e.g., "Psychology with Foundation Year" -> "Psychology"
    def extract_base_course_name(foundation_name)
      return nil if foundation_name.blank?

      # Remove common foundation suffixes
      base = foundation_name.gsub(/\s*with\s+(integrated\s+)?foundation(\s+year)?\s*/i, '').strip
      base.presence
    end

    # Outcome when tariff requirements are met
    def route_based_outcome(course)
      case course.route_type
      when 'INTERVIEW'
        {
          outcome: 'INTERVIEW_NEEDED',
          reason: 'Academic criteria met. Interview required.'
        }
      when 'PORTFOLIO'
        {
          outcome: 'PORTFOLIO_NEEDED',
          reason: 'Academic criteria met. Portfolio review required.'
        }
      when 'REFER'
        {
          outcome: 'REFER_ADMISSIONS',
          reason: 'Refer to Admissions team.'
        }
      else # VERBAL_OFFER
        {
          outcome: 'VERBAL_OFFER_MADE',
          reason: 'Tariff met. Eligible for verbal offer.'
        }
      end
    end

    # Outcome when tariff not met
    def tariff_not_met_outcome(course, student_tariff, required_tariff)
      gap = required_tariff - student_tariff
      cross_sell = parse_cross_sell_options(course)

      # Near miss (within 8 points) - non-verbal offer
      if gap <= 8
        {
          outcome: 'NON_VERBAL_OFFER',
          reason: 'Near miss. Referred to Admissions Tutor.',
          tariff_gap: gap,
          cross_sell_options: cross_sell
        }
      else
        # CH-OUT-24: Cross-sell for rejection
        {
          outcome: 'REJECT',
          reason: 'Tariff not met.',
          tariff_gap: gap,
          cross_sell_options: cross_sell
        }
      end
    end

    def refer_to_admissions
      {
        outcome: 'REFER_ADMISSIONS',
        reason: 'No tariff information available. Refer to Admissions.'
      }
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
