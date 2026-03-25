class ApplicationController < ActionController::Base
  http_basic_authenticate_with name: "digital@plymouth.ac.uk", password: ENV.fetch("PROTOTYPE_PASSWORD", "changeme")

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  
  before_action :set_view_mode
  before_action :normalize_session_state
  
  helper_method :dom_mode?, :vom_mode?, :view_mode
  
  private

  # Rails session cookies serialize hashes as JSON by default, which stringifies keys.
  # Our flow stores nested hashes in session (form_data/result) and reads them using symbols,
  # so we normalize to deep-indifferent access on every request to avoid "missing" values.
  def normalize_session_state
    session[:form_data] = deep_indifferent_hash(session[:form_data] || {})

    if session[:result].is_a?(Hash)
      session[:result] = deep_indifferent_hash(session[:result])
    end

    if session[:completed_enquiry].is_a?(Hash)
      session[:completed_enquiry] = deep_indifferent_hash(session[:completed_enquiry])
    end
  end

  def deep_indifferent_hash(obj)
    case obj
    when Hash
      obj.each_with_object({}.with_indifferent_access) do |(k, v), out|
        out[k] = deep_indifferent_hash(v)
      end
    when Array
      obj.map { |v| deep_indifferent_hash(v) }
    else
      obj
    end
  end
  
  def set_view_mode
    if params[:view].present?
      session[:view_mode] = params[:view].downcase
    end
  end

  # View mode helpers (DOM vs VOM)
  def view_mode
    session[:view_mode] || 'dom'
  end

  def dom_mode?
    view_mode == 'dom'
  end

  def vom_mode?
    view_mode == 'vom'
  end

  # Session management helpers
  def reset_clearing_session
    session[:clearing_step] = nil
    session[:form_data] = nil
    session[:result] = nil
    session[:completed_enquiry] = nil
  end

  def clear_form_data
    session[:form_data] = {}
  end

  # Error handlers
  def record_not_found(exception)
    respond_to do |format|
      format.html { render file: "#{Rails.root}/public/404.html", status: :not_found, layout: false }
      format.json { render json: { error: 'Record not found', message: exception.message }, status: :not_found }
    end
  end

  def record_invalid(exception)
    respond_to do |format|
      format.html { redirect_back fallback_location: root_path, alert: exception.message }
      format.json { render json: { error: 'Validation failed', message: exception.message }, status: :unprocessable_entity }
    end
  end
end
