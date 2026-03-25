class ClearingOutcomeMapper
  OUTCOME_PHONE_CTA = "tel:+441752585858".freeze

  STATE_CONFIG = {
    eligible_can_proceed: {
      screen_id: "SCR.CLR.OUTCOME.ELIGIBLE_CAN_PROCEED",
      badge_label: "Eligible",
      badge_class: "journey-result__badge--success"
    },
    eligible_upsell: {
      screen_id: "SCR.CLR.OUTCOME.ELIGIBLE_UPSELL",
      badge_label: "Alternative route",
      badge_class: "journey-result__badge--info"
    },
    eligible_evidence_required: {
      screen_id: "SCR.CLR.OUTCOME.ELIGIBLE_EVIDENCE_REQUIRED",
      badge_label: "Evidence required",
      badge_class: "journey-result__badge--progress"
    },
    requirement_barrier: {
      screen_id: "SCR.CLR.OUTCOME.REQUIREMENT_BARRIER",
      badge_label: "Further review",
      badge_class: "journey-result__badge--progress"
    },
    refer_admissions: {
      screen_id: "SCR.CLR.OUTCOME.REFER_ADMISSIONS",
      badge_label: "Admissions review",
      badge_class: "journey-result__badge--progress"
    },
    not_eligible_downsell: {
      screen_id: "SCR.CLR.OUTCOME.NOT_ELIGIBLE_DOWNSELL",
      badge_label: "Alternative option",
      badge_class: "journey-result__badge--info"
    },
    not_eligible_related_foundation: {
      screen_id: "SCR.CLR.OUTCOME.NOT_ELIGIBLE_CROSSSELL_A",
      badge_label: "Related foundation",
      badge_class: "journey-result__badge--muted"
    },
    not_eligible_alternative_foundation: {
      screen_id: "SCR.CLR.OUTCOME.NOT_ELIGIBLE_CROSSSELL_B",
      badge_label: "Alternative foundation",
      badge_class: "journey-result__badge--muted"
    },
    not_eligible_foundation: {
      screen_id: "SCR.CLR.OUTCOME.NOT_ELIGIBLE_FOUNDATION",
      badge_label: "Unable to offer",
      badge_class: "journey-result__badge--muted"
    }
  }.freeze

  class << self
    def state_for(result)
      return :not_eligible_foundation unless result.is_a?(Hash)

      outcome = result[:outcome]
      cross_sell_options = Array(result[:cross_sell_options])

      case outcome
      when "VERBAL_OFFER_MADE", "DIGITAL_OFFER"
        :eligible_can_proceed
      when "UPSELL_OPPORTUNITY"
        :eligible_upsell
      when "INTERVIEW_NEEDED", "INTERVIEW_REQUIRED", "PORTFOLIO_NEEDED"
        :eligible_evidence_required
      when "NON_VERBAL_OFFER", "REFERENCE_HOLD"
        :requirement_barrier
      when "COURSE_CLOSED"
        :not_eligible_foundation
      when "REJECT"
        if associated_foundation_eligible?(result, cross_sell_options)
          :not_eligible_downsell
        elsif associated_foundation_present?(result) && alternative_foundation_available?(result)
          :not_eligible_related_foundation
        elsif !associated_foundation_present?(result) && alternative_foundation_available?(result)
          :not_eligible_alternative_foundation
        else
          :not_eligible_foundation
        end
      when "REFER_ADMISSIONS"
        :refer_admissions
      else
        :not_eligible_foundation
      end
    end

    def screen_id_for(result)
      STATE_CONFIG.fetch(state_for(result), STATE_CONFIG[:not_eligible_foundation])[:screen_id]
    end

    def badge_for(state)
      config = STATE_CONFIG.fetch(state, STATE_CONFIG[:not_eligible_foundation])
      [config[:badge_label], config[:badge_class]]
    end

    def primary_path_for(state)
      case state
      when :eligible_can_proceed
        :offer_capture_new
      when :eligible_upsell, :not_eligible_downsell, :not_eligible_related_foundation, :not_eligible_alternative_foundation
        :course_select
      when :eligible_evidence_required, :requirement_barrier, :refer_admissions
        :contact_admissions
      else
        :start_over
      end
    end

    def actionable?(state)
      state == :eligible_can_proceed
    end

    private

    def associated_foundation_eligible?(result, cross_sell_options)
      if result.key?(:associated_foundation_eligible)
        result[:associated_foundation_eligible] == true
      else
        foundation_alternative_available?(cross_sell_options)
      end
    end

    def alternative_foundation_available?(result)
      Array(result[:alternative_foundation_options]).present?
    end

    def associated_foundation_present?(result)
      result[:associated_foundation_course].is_a?(Hash) && result[:associated_foundation_course][:code].present?
    end

    def foundation_alternative_available?(cross_sell_options)
      cross_sell_options.any? do |option|
        code = option[:code].presence

        if code
          course = Course.find_by(code: code)
          next true if course&.is_foundation
        end

        option[:name].to_s.match?(/foundation/i)
      end
    end
  end
end
