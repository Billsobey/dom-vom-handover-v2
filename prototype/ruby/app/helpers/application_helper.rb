module ApplicationHelper
  def dom_screen_id
    key = "#{controller_name}/#{action_name}"

    case key
    when "clearing/start"
      "SCR.CLR.START"
    when "clearing/triage_residency"
      "SCR.CLR.TRIAGE_RESIDENCY"
    when "clearing/triage_main"
      "SCR.CLR.TRIAGE_MAIN"
    when "clearing/level_select"
      "SCR.CLR.LEVEL_SELECT"
    when "clearing/course_select"
      "SCR.CLR.COURSE_SELECT"
    when "clearing/no_vacancies"
      "SCR.CLR.COURSE_NO_VACANCIES"
    when "clearing/grade_input"
      "SCR.CLR.GRADE_INPUT"
    when "clearing/entry_requirements"
      "SCR.CLR.ENTRY_REQUIREMENTS"
    when "clearing/outcome"
      result = @result || session[:result]
      ClearingOutcomeMapper.screen_id_for(result)
    when "clearing/result"
      "SCR.CLR.RESULT.OFFER"
    when "clearing/ucas_lookup"
      if @no_ucas_confirmed
        "SCR.CLR.UCAS_LOOKUP.NO_UCAS"
      else
        case @lookup_state&.to_sym
        when :blank
          "SCR.CLR.UCAS_LOOKUP.BLANK"
        when :invalid
          "SCR.CLR.UCAS_LOOKUP.INVALID"
        when :not_found
          "SCR.CLR.UCAS_LOOKUP.NOT_FOUND"
        else
          "SCR.CLR.UCAS_LOOKUP.ENTRY"
        end
      end
    when "clearing/offer_complete"
      case @capture_mode
      when "confirm"
        "SCR.CLR.OFFER_CAPTURE.CONFIRM"
      else
        "SCR.CLR.OFFER_CAPTURE.NEW"
      end
    when "clearing/international_exit"
      "SCR.CLR.EXIT.INTERNATIONAL"
    when "clearing/withdrawal_info"
      "SCR.CLR.INFO.WITHDRAWAL"
    when "clearing/change_course_info"
      "SCR.CLR.INFO.CHANGE_COURSE"
    when "clearing/accommodation_info"
      "SCR.CLR.INFO.ACCOMMODATION"
    when "clearing/deferral_info"
      "SCR.CLR.INFO.DEFERRAL"
    when "clearing/pg_exit"
      "SCR.CLR.EXIT.POSTGRADUATE"
    when "clearing/pharmacy_exit"
      "SCR.CLR.EXIT.PHARMACY"
    when "clearing/medicine_exit"
      "SCR.CLR.EXIT.MEDICINE_DENTISTRY"
    when "clearing/top_up_info"
      "SCR.CLR.EXIT.TOP_UP"
    when "status_check/index", "status_check/lookup"
      if @has_ucas_number == "no"
        "SCR.CONF.UCAS_LOOKUP.NO_UCAS"
      else
        case @lookup_state&.to_sym
        when :blank
          "SCR.CONF.UCAS_LOOKUP.BLANK"
        when :invalid
          "SCR.CONF.UCAS_LOOKUP.INVALID"
        when :not_found
          "SCR.CONF.UCAS_LOOKUP.NOT_FOUND"
        else
          "SCR.CONF.UCAS_LOOKUP.ENTRY"
        end
      end
    when "status_check/verification"
      case @lookup_state&.to_sym
      when :blank
        "SCR.CONF.UCAS_LOOKUP.NO_UCAS.BLANK"
      when :invalid
        "SCR.CONF.UCAS_LOOKUP.NO_UCAS.INVALID"
      when :not_found
        "SCR.CONF.UCAS_LOOKUP.NO_UCAS.NOT_FOUND"
      else
        "SCR.CONF.UCAS_LOOKUP.NO_UCAS"
      end
    when "status_check/email_verification"
      case @verification_code_state&.to_sym
      when :blank
        "SCR.CONF.UCAS_LOOKUP.EMAIL_VERIFY.BLANK"
      when :invalid
        "SCR.CONF.UCAS_LOOKUP.EMAIL_VERIFY.INVALID"
      when :resent
        "SCR.CONF.UCAS_LOOKUP.EMAIL_VERIFY.RESENT"
      else
        "SCR.CONF.UCAS_LOOKUP.EMAIL_VERIFY"
      end
    when "status_check/show", "status_check/result"
      status_tokens = confirmation_status_tokens
      if status_tokens.length > 1
        "SCR.CONF.RESULT.MULTI.#{status_tokens.join('_')}"
      else
        token = status_tokens.first || "UNKNOWN"
        "SCR.CONF.RESULT.#{token}"
      end
    when "status_check/admissions_support"
      "SCR.CONF.ADMISSIONS_SUPPORT"
    else
      "SCR.#{controller_name.upcase}.#{action_name.upcase}"
    end
  end

  def vom_screen_id
    return nil unless vom_mode?

    base_id = dom_screen_id
    return nil if base_id.blank?

    "SCR.VOM.#{base_id.delete_prefix('SCR.')}"
  end

  def confirmation_status_tokens
    status_codes = [@current_status.to_s]
    status_codes.concat(Array(@additional_status_entries).map { |entry| entry[:status_code].to_s })
    status_codes
      .reject(&:blank?)
      .uniq
      .map { |code| confirmation_status_token_for(code) }
      .sort
  end

  def confirmation_status_token_for(code)
    case code.to_s
    when "U/F" then "UF"
    when "C/F" then "CF"
    when "U/I" then "UI"
    when "C/I" then "CI"
    when "U/_" then "U_"
    when "C/_" then "C_"
    when "_/F" then "_F"
    when "_/I" then "_I"
    when "_/_" then "__"
    when "C/D" then "CD"
    when "U/D" then "UD"
    else
      code.to_s.upcase.gsub(/[^A-Z0-9]+/, "_").gsub(/\A_+|_+\z/, "").presence || "UNKNOWN"
    end
  end

  def journey_progress_state
    key = "#{controller_name}/#{action_name}"
    result = @result || session[:result]
    outcome_state = ClearingOutcomeMapper.state_for(result)
    include_entry_requirements =
      if key == "clearing/result" && session[:completed_enquiry].present?
        session.dig(:completed_enquiry, :entry_requirements_required) == true
      else
        session.dig(:form_data, :entry_requirements_required) == true
      end
    actionable_result = ClearingOutcomeMapper.actionable?(outcome_state)

    standard_total = include_entry_requirements ? 10 : 9
    outcome_step = include_entry_requirements ? 7 : 6
    final_non_actionable_step = outcome_step
    ucas_lookup_step = include_entry_requirements ? 8 : 7
    offer_capture_step = include_entry_requirements ? 9 : 8
    offer_result_step = include_entry_requirements ? 10 : 9

    current, total =
      case key
      when "clearing/start"
        [1, standard_total]
      when "clearing/triage_main"
        [2, standard_total]
      when "clearing/level_select"
        [3, standard_total]
      when "clearing/course_select"
        [4, standard_total]
      when "clearing/no_vacancies"
        [4, standard_total]
      when "clearing/grade_input"
        [5, standard_total]
      when "clearing/entry_requirements"
        [6, standard_total]
      when "clearing/outcome"
        actionable_result ? [outcome_step, standard_total] : [outcome_step, final_non_actionable_step]
      when "clearing/ucas_lookup"
        [ucas_lookup_step, standard_total]
      when "clearing/offer_complete"
        [offer_capture_step, standard_total]
      when "clearing/result"
        [offer_result_step, standard_total]
      when "clearing/international_exit"
        [2, 2]
      when "clearing/withdrawal_info", "clearing/change_course_info", "clearing/accommodation_info", "clearing/deferral_info"
        [3, 3]
      when "clearing/pg_exit"
        [4, 4]
      when "clearing/pharmacy_exit", "clearing/medicine_exit", "clearing/top_up_info"
        [5, 5]
      when "status_check/index", "status_check/lookup"
        [1, 2]
      when "status_check/verification"
        [2, 2]
      when "status_check/email_verification"
        [2, 2]
      when "status_check/show", "status_check/result", "status_check/admissions_support"
        [2, 2]
      else
        [1, 1]
      end

    percent = ((current.to_f / total) * 100).round

    {
      current: current,
      total: total,
      percent: percent,
      label: "Step #{current} of #{total}"
    }
  end

  def view_toggle_url(view)
    preserved_params = request.query_parameters.symbolize_keys.except(
      :authenticity_token,
      :button,
      :commit,
      :utf8
    )

    if defined?(@lookup_state) && @lookup_state.present?
      preserved_params[:lookup_state] = @lookup_state
    end

    if defined?(@lookup_error_key) && @lookup_error_key.present?
      preserved_params[:lookup_error_key] = @lookup_error_key
    end

    if defined?(@lookup_resolution) && @lookup_resolution.present?
      preserved_params[:resolution] = @lookup_resolution
    end

    if defined?(@has_ucas_number) && @has_ucas_number.present?
      preserved_params[:has_ucas_number] = @has_ucas_number
    end

    query = preserved_params.merge(view: view).to_query
    query.present? ? "#{request.path}?#{query}" : request.path
  end
end
