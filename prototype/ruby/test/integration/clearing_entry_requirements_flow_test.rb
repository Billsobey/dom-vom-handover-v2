require "test_helper"

class ClearingEntryRequirementsFlowTest < ActionDispatch::IntegrationTest
  setup do
    DecisionLog.delete_all
    ClearingEnquiry.delete_all
    Applicant.delete_all
    Course.delete_all

    @course_with_requirements = Course.create!(
      code: "V100",
      name: "BA (Hons) History",
      tariff_points: 104,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      gcse_requirements: "GCSE English and Maths at Grade 4/C or above",
      entry_requirements: "Typical offer: 104 UCAS tariff points"
    )

    @course_without_requirements = Course.create!(
      code: "X100",
      name: "BSc (Hons) Generic Studies",
      tariff_points: 96,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @course_with_gcse_and_additional = Course.create!(
      code: "B741",
      name: "BSc (Hons) Adult Nursing",
      tariff_points: 120,
      script_type: "RED",
      route_type: "INTERVIEW",
      open: true,
      gcse_requirements: "GCSE Grade 4/C in English, Maths and Science",
      entry_requirements: "Interview and DBS check required. Must demonstrate values-based practice."
    )

    @auth_headers = {
      "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(
        "digital@plymouth.ac.uk",
        ENV.fetch("PROTOTYPE_PASSWORD", "changeme")
      )
    }
  end

  test "tariff met with requirements sends user to entry requirements screen and emits screen id" do
    start_course_flow_for(@course_with_requirements, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/Tell us more about your qualifications/, response.body)
    assert_match(/SCR\.CLR\.ENTRY_REQUIREMENTS/, response.body)
    assert_no_match(/Typical offer|UCAS tariff points/i, response.body)
  end

  test "tariff met with no requirements skips entry requirements screen to outcome" do
    start_course_flow_for(@course_without_requirements, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/Great news! We can give you a digital offer/i, response.body)
    assert_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_CAN_PROCEED/, response.body)
  end

  test "entry requirements answer is required" do
    start_course_flow_for(@course_with_requirements, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)

    post clearing_entry_requirements_path, params: { gcse_requirements_met: "", other_requirements_met: "" }, headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Select yes or no for each requirement section to continue\./, response.body)
  end

  test "entry requirements screen separates GCSE and additional requirement panels with contextual heading" do
    start_course_flow_for(@course_with_gcse_and_additional, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success

    assert_equal 2, response.body.scan(/entry-requirements-panel/).size
    assert_match(/GCSE Grade 4\/C in English, Maths and Science/, response.body)
    assert_match(/Additional course requirements/, response.body)
    assert_match(/Interview and DBS check required\./, response.body)
    assert_match(/Must demonstrate values-based practice\./, response.body)
  end

  test "entry requirements yes preserves existing tariff met result on outcome screen" do
    start_course_flow_for(@course_with_requirements, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)

    post clearing_entry_requirements_path,
         params: { gcse_requirements_met: "true", other_requirements_met: "true" },
         headers: @auth_headers

    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/Great news! We can give you a digital offer/i, response.body)
    assert_match(/Complete your details/i, response.body)
    assert_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_CAN_PROCEED/, response.body)
    assert_no_match(/Further review/i, response.body)
  end

  test "entry requirements no routes to requirement barrier outcome with admissions call to action" do
    start_course_flow_for(@course_with_requirements, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)

    post clearing_entry_requirements_path,
         params: { gcse_requirements_met: "false", other_requirements_met: "true" },
         headers: @auth_headers

    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.REQUIREMENT_BARRIER/, response.body)
    assert_match(/You’re eligible to apply, with a further check after your offer/i, response.body)
    assert_match(/You’re eligible to apply for/i, response.body)
    assert_match(/next steps/i, response.body)
    assert_match(/Contact Admissions/i, response.body)
    assert_match(%r{href="tel:\+441752585858"}, response.body)
    assert_no_match(/Course details/i, response.body)
    assert_no_match(/Alternative options/i, response.body)
  end

  private

  def start_course_flow_for(course, tariff_points:)
    get clearing_start_path, headers: @auth_headers
    post clearing_level_select_path, params: { level: "UG" }, headers: @auth_headers
    post clearing_course_select_path, params: { course_code: course.code }, headers: @auth_headers
    post clearing_grade_input_path, params: { grades: tariff_points }, headers: @auth_headers
  end
end
