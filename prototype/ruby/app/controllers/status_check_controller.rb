class StatusCheckController < ApplicationController
  def index
    # Display form to enter student/enquiry ID
  end

  def lookup
    identifier = params[:student_id].to_s.strip

    if identifier.blank?
      redirect_to status_check_index_path, alert: "Please enter a valid Student or UCAS Number"
      return
    end

    result = SalesforceService.check_applicant(identifier)

    if result[:status] == :found
      redirect_to status_check_path(identifier)
    else
      redirect_to clearing_level_select_path, alert: "Record not found. Proceeding as new enquiry."
    end
  end

  def show
    # Look up and display student application status
    @enquiry_id = params[:id].to_s.strip
    
    if @enquiry_id.blank?
      redirect_to status_check_index_path, alert: 'Please enter a valid enquiry ID'
      return
    end
    
    # Query status from Salesforce/database
    result = SalesforceService.check_applicant(@enquiry_id)
    
    if result[:status] == :found
      @applicant = result[:data]
      @current_status = result[:current_status].to_s
      @alert_reason = result[:alert_reason]
      @prior_interest = result[:prior_interest]

      # Mirror the React prototype's "FOUND" screen messaging.
      @title = "Welcome back, #{@applicant.full_name}"
      @message = "We found your application."
      @subtext = "Please check your UCAS Hub for the latest decision."
      @action_label = "Go to UCAS Hub"

      case @current_status
      when "U/F", "U/I"
        @title = (@current_status == "U/F") ? "Congratulations!" : "Insurance Choice"
        @message = (@current_status == "U/F") ? "Your place is confirmed." : "You currently hold an insurance offer with us."
        @subtext =
          if @current_status == "U/F"
            "We are delighted to accept you. Please check UCAS Hub for your confirmation letter."
          else
            "If your Firm choice has not confirmed you, contact them first. If you want Plymouth and there are vacancies, you may need to self-release in UCAS Hub."
          end
      when "C/F"
        @title = "Place Pending"
        @message = "We are waiting for your results."
        @subtext = "If you have met your conditions, your status will update shortly. If you have missed your conditions, please check UCAS Hub first."
        @action_label = "Check UCAS Hub"
      when "R_ALERT"
        @title = "Update on your application"
        @message = "We are unable to confirm your place."
        @subtext = "Please read the feedback on your UCAS Hub carefully. If you want formal feedback, you can request it by email."
      when "C/I"
        @title = "Insurance Choice"
        @message = "Please contact your Firm choice."
        @subtext = "You are currently holding an insurance offer with us. You must be released by your Firm choice before we can confirm you."
      when "_/_"
        @title = "Application Received"
        @message = "We have received your application."
        @subtext = "A decision has not yet been made. Please keep checking your UCAS Hub for updates."
      when "U/_", "C/_"
        @title = "Action Required"
        @message = "An update is waiting for your response."
        @subtext = "You may have an alternative offer or a direct application that needs confirmation. Please check UCAS Hub or contact Admissions by email."
      when "R"
        @title = "Application Outcome"
        @message = "Your application was not successful in the cycle."
        @subtext = "You may be able to reapply through UCAS Clearing if there are vacancies."
      when "W", "D", "C/D", "U/D"
        @title = "Application Update"
        @message = "Your application was withdrawn or declined."
        @subtext = "You can reapply through UCAS Clearing if you wish to pursue a place."
      end

      @course_name = Course.find_by(code: @prior_interest)&.name
    else
      flash[:alert] = 'No application found with that ID'
      redirect_to status_check_index_path
    end
  end
end
