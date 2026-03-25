require "test_helper"

class ClearingCourseExclusionsTest < ActionDispatch::IntegrationTest
  setup do
    DecisionLog.delete_all
    ClearingEnquiry.delete_all
    Applicant.delete_all
    Course.delete_all

    Course.create!(
      code: "X100",
      name: "BSc (Hons) Generic Studies",
      tariff_points: 96,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    Course.create!(
      code: "M102",
      name: "MPharm (Hons) Pharmacy",
      tariff_points: 136,
      script_type: "REFER",
      route_type: "REFER",
      open: false,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    Course.create!(
      code: "A100",
      name: "MBBS Medicine",
      tariff_points: 144,
      script_type: "REFER",
      route_type: "REFER",
      open: false,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    Course.create!(
      code: "B740",
      name: "BSc (Hons) Mental Health Nursing",
      tariff_points: 120,
      script_type: "RED",
      route_type: "INTERVIEW",
      open: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    Course.create!(
      code: "B784",
      name: "BSc (Hons) Paramedic Science",
      tariff_points: 104,
      script_type: "RED",
      route_type: "INTERVIEW",
      open: false,
      gcse_requirements: nil,
      entry_requirements: nil,
      cross_sell_options: ["BSc (Hons) Mental Health Nursing"]
    )

    @auth_headers = {
      "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(
        "digital@plymouth.ac.uk",
        ENV.fetch("PROTOTYPE_PASSWORD", "changeme")
      )
    }
  end

  test "course select includes excluded specialist routes as selectable options" do
    get clearing_course_select_path, headers: @auth_headers

    assert_response :success
    assert_match(/M102 - MPharm \(Hons\) Pharmacy/, response.body)
    assert_match(/A100 - MBBS Medicine/, response.body)
    assert_match(/A206 - BDS Dentistry/, response.body)
  end

  test "course select includes inline link to top-up guidance screen" do
    get clearing_course_select_path, headers: @auth_headers

    assert_response :success
    assert_match(/Learn how top-up courses work at Plymouth/, response.body)
    assert_match(%r{href="#{Regexp.escape(clearing_top_up_info_path)}"}, response.body)
  end

  test "pharmacy specialist code routes to pharmacy exit page" do
    post clearing_course_select_path, params: { course_code: "M102" }, headers: @auth_headers

    assert_redirected_to clearing_pharmacy_exit_path
  end

  test "dentistry specialist code routes to medicine and dentistry exit page even without a course record" do
    post clearing_course_select_path, params: { course_code: "A206" }, headers: @auth_headers

    assert_redirected_to clearing_medicine_exit_path
  end

  test "closed course with alternatives routes to no vacancies screen" do
    post clearing_course_select_path, params: { course_code: "B784" }, headers: @auth_headers

    assert_redirected_to clearing_no_vacancies_path
  end

  test "closed course with no viable alternatives routes to admissions support" do
    Course.create!(
      code: "B163",
      name: "Physiotherapy - MSc Pre-Registration",
      tariff_points: 120,
      script_type: "REFER",
      route_type: "REFER",
      open: false,
      gcse_requirements: nil,
      entry_requirements: nil,
      cross_sell_options: ["Non-existent alternative course"]
    )

    post clearing_course_select_path, params: { course_code: "B163" }, headers: @auth_headers
    assert_redirected_to clearing_no_vacancies_path

    follow_redirect!(headers: @auth_headers)
    assert_redirected_to status_check_admissions_support_path(reason: "no_vacancies", course_code: "B163")

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CONF\.ADMISSIONS_SUPPORT/, response.body)
    assert_match(/no viable alternative vacancies/i, response.body)
    assert_match(/Physiotherapy - MSc Pre-Registration/i, response.body)
  end

  test "no vacancies screen presents alternatives and full course search back link" do
    post clearing_course_select_path, params: { course_code: "B784" }, headers: @auth_headers
    assert_redirected_to clearing_no_vacancies_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.COURSE_NO_VACANCIES/, response.body)
    assert_match(/That course currently has no vacancies/i, response.body)
    assert_match(/B740 - BSc \(Hons\) Mental Health Nursing/, response.body)
    assert_match(/Back to full course search/, response.body)
    assert_match(%r{href="#{Regexp.escape(clearing_course_select_path)}"}, response.body)
  end

  test "vom no vacancies script lists alternative course options for call handlers" do
    get clearing_start_path(view: "vom"), headers: @auth_headers
    post clearing_course_select_path, params: { course_code: "B784" }, headers: @auth_headers
    assert_redirected_to clearing_no_vacancies_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.VOM\.CLR\.COURSE_NO_VACANCIES/, response.body)
    assert_match(/BSc \(Hons\) Paramedic Science/, response.body)
    assert_match(/currently has no vacancies in Clearing/i, response.body)
    assert_match(/The options I can offer are:/i, response.body)
    assert_match(/Option 1:/i, response.body)
    assert_match(/Which of these would you like me to continue with\?/i, response.body)
    assert_match(/If you&#39;d prefer, we can go back and do a full course search instead\./i, response.body)
    assert_no_match(/call-script-panel__instruction/, response.body)
    assert_no_match(/Instruction:/, response.body)
    assert_match(/BSc \(Hons\) Mental Health Nursing \(B740\)/, response.body)
  end

  test "selecting an alternative on no vacancies screen continues to grade input" do
    post clearing_course_select_path, params: { course_code: "B784" }, headers: @auth_headers
    assert_redirected_to clearing_no_vacancies_path

    post clearing_no_vacancies_path, params: { course_code: "B740" }, headers: @auth_headers
    assert_redirected_to clearing_grade_input_path
  end

  test "rejected status check course is excluded from clearing selection and blocked on manual submit" do
    rejected_applicant = Applicant.create!(
      student_id: "SRN-REJECT-001",
      full_name: "Rejected Course Candidate",
      email: "rejected.course@example.com",
      date_of_birth: Date.parse("2001-02-03"),
      current_status: "R",
      prior_interest: "X100",
      ucas_id: "3030303030",
      intake_year: Time.current.year,
      residency: "UK"
    )

    get status_check_path(rejected_applicant.ucas_id), headers: @auth_headers
    assert_response :success
    assert_match(/Start a new Clearing enquiry/, response.body)

    get clearing_level_select_path, headers: @auth_headers
    assert_response :success

    post clearing_level_select_path, params: { level: "UG" }, headers: @auth_headers
    assert_redirected_to clearing_course_select_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_no_match(/X100 - BSc \(Hons\) Generic Studies/, response.body)
    assert_match(/B740 - BSc \(Hons\) Mental Health Nursing/, response.body)

    post clearing_course_select_path, params: { course_code: "X100" }, headers: @auth_headers
    assert_response :unprocessable_entity
    assert_match(/cannot start a new enquiry on a course that has already been rejected/i, response.body)
  end

  test "rejected course cannot appear as a cross-sell alternative after r alert status check" do
    rejected_alert_applicant = Applicant.create!(
      student_id: "SRN-REJECT-002",
      full_name: "Rejected Alert Candidate",
      email: "rejected.alert@example.com",
      date_of_birth: Date.parse("2001-02-03"),
      current_status: "R_ALERT",
      prior_interest: "B740",
      alert_reason: "Failed DBS check",
      ucas_id: "4040404040",
      intake_year: Time.current.year,
      residency: "UK"
    )

    get status_check_path(rejected_alert_applicant.ucas_id), headers: @auth_headers
    assert_response :success
    assert_match(/Failed DBS check/, response.body)
    assert_match(/Start a new Clearing enquiry/, response.body)

    get clearing_level_select_path, headers: @auth_headers
    post clearing_level_select_path, params: { level: "UG" }, headers: @auth_headers
    assert_redirected_to clearing_course_select_path
    follow_redirect!(headers: @auth_headers)

    post clearing_course_select_path, params: { course_code: "B784" }, headers: @auth_headers
    assert_redirected_to clearing_no_vacancies_path

    follow_redirect!(headers: @auth_headers)
    assert_redirected_to status_check_admissions_support_path(reason: "no_vacancies", course_code: "B784")

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CONF\.ADMISSIONS_SUPPORT/, response.body)
    assert_match(/no viable alternative vacancies/i, response.body)
    assert_match(/BSc \(Hons\) Paramedic Science/, response.body)
  end

  test "top-up guidance screen is available from clearing flow" do
    get clearing_top_up_info_path, headers: @auth_headers

    assert_response :success
    assert_match(/How do top-up courses work at Plymouth\?/, response.body)
    assert_match(/View top-up courses/, response.body)
  end
end
