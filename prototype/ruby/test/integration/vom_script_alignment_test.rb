require "test_helper"

class VomScriptAlignmentTest < ActionDispatch::IntegrationTest
  setup do
    DecisionLog.delete_all
    ClearingEnquiry.delete_all
    Applicant.delete_all
    Course.delete_all

    @course = Course.create!(
      code: "X100",
      name: "BSc (Hons) Generic Studies",
      tariff_points: 96,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @auth_headers = {
      "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(
        "digital@plymouth.ac.uk",
        ENV.fetch("PROTOTYPE_PASSWORD", "changeme")
      )
    }
  end

  test "outcome and final result scripts stay aligned to refactored journey states" do
    start_vom_flow_for(@course, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success

    assert_match(/SCR\.VOM\.CLR\.OUTCOME\.ELIGIBLE_CAN_PROCEED/, response.body)
    assert_match(/capture contact details/i, response.body)
    assert_no_match(/institution code.*P60/i, response.body)

    get clearing_offer_complete_path(skip_lookup: true), headers: @auth_headers
    assert_response :success

    post clearing_offer_complete_path,
         params: {
           full_name: "Jamie Test",
           date_of_birth: "2003-02-14",
           email: "jamie@example.com",
           phone: "07123456789",
           address: "1 Test Street, Plymouth, PL1 1AA",
           privacy_notice_acknowledged: "1"
         },
         headers: @auth_headers

    assert_redirected_to clearing_result_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success

    assert_match(/SCR\.VOM\.CLR\.RESULT\.OFFER/, response.body)
    assert_match(/enquiry reference/i, response.body)
    assert_match(/institution code.*P60/i, response.body)
  end

  test "grade input in vom mode includes tariff helper mini app" do
    get clearing_start_path(view: "vom"), headers: @auth_headers
    post clearing_level_select_path, params: { level: "UG" }, headers: @auth_headers
    post clearing_course_select_path, params: { course_code: @course.code }, headers: @auth_headers

    assert_redirected_to clearing_grade_input_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success

    assert_match(/SCR\.VOM\.CLR\.GRADE_INPUT/, response.body)
    assert_match(/Open Tariff Cheat Sheet/, response.body)
    assert_match(/data-tariff-helper/, response.body)
  end

  private

  def start_vom_flow_for(course, tariff_points:)
    get clearing_start_path(view: "vom"), headers: @auth_headers
    post clearing_level_select_path, params: { level: "UG" }, headers: @auth_headers
    post clearing_course_select_path, params: { course_code: course.code }, headers: @auth_headers
    post clearing_grade_input_path, params: { grades: tariff_points }, headers: @auth_headers
  end
end
