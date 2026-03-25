require "test_helper"

class StatusCheckVerificationFlowTest < ActionDispatch::IntegrationTest
  setup do
    ClearingEnquiry.delete_all
    Applicant.delete_all
    Course.delete_all

    @auth_headers = {
      "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(
        "digital@plymouth.ac.uk",
        ENV.fetch("PROTOTYPE_PASSWORD", "changeme")
      )
    }
  end

  test "selecting no on status lookup entry routes to verification screen" do
    get status_check_index_path, headers: @auth_headers
    assert_response :success

    post status_check_lookup_path, params: { has_ucas_number: "no" }, headers: @auth_headers
    assert_redirected_to status_check_verification_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/Can we verify your record another way\?/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.NO_UCAS/, response.body)
  end

  test "ucas lookup requires ucas id and date of birth" do
    post status_check_lookup_path,
         params: { has_ucas_number: "yes", ucas_id: "1234567890", date_of_birth: "" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Please enter your date of birth/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.BLANK/, response.body)
  end

  test "ucas lookup rejects mismatched date of birth" do
    Applicant.create!(
      student_id: "2026888",
      ucas_id: "1234567890",
      full_name: "UCAS Mismatch Candidate",
      email: "ucas.mismatch@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "ucas_lookup_dob_mismatch",
      residency: "UK"
    )

    post status_check_lookup_path,
         params: { has_ucas_number: "yes", ucas_id: "1234567890", date_of_birth: "1999-01-01" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/does not match this UCAS Personal ID/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.INVALID/, response.body)
  end

  test "verification step requires details or no-details selection" do
    post status_check_verification_path,
         params: { verification_mode: "", email: "", student_reference: "", student_reference_date_of_birth: "" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Select how you want to continue/i, response.body)
  end

  test "verification step requires email when email mode is selected" do
    post status_check_verification_path,
         params: { verification_mode: "email", email: "" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Enter the email address you have used with us/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.NO_UCAS\.BLANK/, response.body)
  end

  test "verification step requires srn and dob when srn mode is selected" do
    post status_check_verification_path,
         params: { verification_mode: "student_reference", student_reference: "", student_reference_date_of_birth: "" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Enter your Student Reference Number and date of birth/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.NO_UCAS\.BLANK/, response.body)
  end

  test "verification step sends caller into clearing flow when user selects no identifier option" do
    post status_check_verification_path,
         params: { verification_mode: "no_identifier" },
         headers: @auth_headers

    assert_redirected_to clearing_level_select_path
  end

  test "verification step rejects contradictory no-identifier plus details input" do
    post status_check_verification_path,
         params: { verification_mode: "no_identifier", email: "person@example.com" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Select an email or Student Reference Number option to enter verification details/i, response.body)
  end

  test "verification step validates email format when email mode is selected" do
    post status_check_verification_path,
         params: { verification_mode: "email", email: "bad-email" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Enter a valid email address/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.NO_UCAS\.INVALID/, response.body)
  end

  test "verification step validates student reference format when srn mode is selected" do
    post status_check_verification_path,
         params: { verification_mode: "student_reference", student_reference: "SRN 123456", student_reference_date_of_birth: "2000-01-01" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Enter a valid Student Reference Number/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.NO_UCAS\.INVALID/, response.body)
  end

  test "verification step shows not-found feedback for unmatched email mode lookup" do
    post status_check_verification_path,
         params: { verification_mode: "email", email: "email.match@example.com" },
         headers: @auth_headers

    assert_response :success
    assert_match(/We couldn’t find a record matching those details/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.NO_UCAS\.NOT_FOUND/, response.body)
  end

  test "verification step routes matching email lookup to email verification code page" do
    Applicant.create!(
      student_id: "SRN555001",
      full_name: "Email Match Candidate",
      email: "email.match@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "verification_lookup_email",
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "email", email: "email.match@example.com" },
         headers: @auth_headers

    assert_redirected_to status_check_email_verification_path
  end

  test "verification step matches email case-insensitively and routes to code page" do
    Applicant.create!(
      student_id: "SRN555002",
      full_name: "Case Match Candidate",
      email: "case.match@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "verification_lookup_email_case",
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "email", email: "Case.Match@Example.com" },
         headers: @auth_headers

    assert_redirected_to status_check_email_verification_path
  end

  test "email verification page rejects incorrect code" do
    Applicant.create!(
      student_id: "SRN555003",
      full_name: "Email Code Candidate",
      email: "email.code@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "verification_lookup_email_code",
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "email", email: "email.code@example.com" },
         headers: @auth_headers
    assert_redirected_to status_check_email_verification_path

    post status_check_email_verification_path,
         params: { verification_action: "verify", verification_code: "1234" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/incorrect/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.EMAIL_VERIFY\.INVALID/, response.body)
  end

  test "email verification page can resend code" do
    Applicant.create!(
      student_id: "SRN555004",
      full_name: "Email Resend Candidate",
      email: "email.resend@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "verification_lookup_email_resent",
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "email", email: "email.resend@example.com" },
         headers: @auth_headers
    assert_redirected_to status_check_email_verification_path

    post status_check_email_verification_path,
         params: { verification_action: "resend" },
         headers: @auth_headers

    assert_response :success
    assert_match(/Verification code resent/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.EMAIL_VERIFY\.RESENT/, response.body)
  end

  test "email verification page skip continues as new enquiry" do
    Applicant.create!(
      student_id: "SRN555005",
      full_name: "Email Skip Candidate",
      email: "email.skip@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "verification_lookup_email_skip",
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "email", email: "email.skip@example.com" },
         headers: @auth_headers
    assert_redirected_to status_check_email_verification_path

    post status_check_email_verification_path,
         params: { verification_action: "skip" },
         headers: @auth_headers

    assert_redirected_to clearing_level_select_path
  end

  test "verification step routes into clearing flow when user provides matching srn and dob" do
    Applicant.create!(
      student_id: "SRN123456",
      full_name: "SRN Match Candidate",
      email: "srn.match@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "verification_lookup_srn",
      intake_year: Time.current.year - 1,
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "student_reference", student_reference: "SRN123456", student_reference_date_of_birth: "2000-01-01" },
         headers: @auth_headers

    assert_redirected_to clearing_level_select_path
  end

  test "verification step routes matched srn current-intake records to confirmation result" do
    Applicant.create!(
      student_id: "SRN2026001",
      person_uid: "multi-intake-srn",
      full_name: "SRN Multi Intake Candidate",
      email: "srn.multi@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "C/F",
      prior_interest: "C800",
      ucas_id: "6060606060",
      intake_year: Time.current.year,
      source: "verification_lookup_srn_multi",
      residency: "UK"
    )

    Applicant.create!(
      student_id: "SRN2026001",
      person_uid: "multi-intake-srn",
      full_name: "SRN Multi Intake Candidate",
      email: "srn.multi@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "U/I",
      prior_interest: "V100",
      ucas_id: "6060606060",
      intake_year: Time.current.year,
      source: "verification_lookup_srn_multi",
      residency: "UK"
    )

    post status_check_verification_path,
         params: {
           verification_mode: "student_reference",
           student_reference: "SRN2026001",
           student_reference_date_of_birth: "2000-01-01"
         },
         headers: @auth_headers

    assert_redirected_to status_check_result_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CONF\.RESULT\.MULTI/, response.body)
    assert_match(/Conditional firm/i, response.body)
    assert_match(/Other current-intake applications/i, response.body)
    assert_match(/conditional firm choice and an unconditional insurance choice/i, response.body)
    additional_index = response.body.index("Other current-intake applications")
    detail_index = response.body.index("What does this mean?")
    assert_not_nil additional_index
    assert_not_nil detail_index
    assert_operator additional_index, :<, detail_index
  end

  test "verification step rejects srn lookup when date of birth mismatches" do
    Applicant.create!(
      student_id: "SRN654321",
      full_name: "SRN DOB Mismatch Candidate",
      email: "srn.dob.mismatch@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      source: "verification_lookup_srn_dob",
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "student_reference", student_reference: "SRN654321", student_reference_date_of_birth: "1999-05-20" },
         headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/does not match this Student Reference Number/i, response.body)
    assert_match(/SCR\.CONF\.UCAS_LOOKUP\.NO_UCAS\.INVALID/, response.body)
  end

  test "matched verification lookup pre-populates clearing journey and offer capture new" do
    Course.create!(
      code: "C800",
      name: "BSc (Hons) Psychology",
      tariff_points: 112,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      verbal_offer_allowed: true,
      is_foundation: false,
      deferrals_accepted: true,
      academic_call_required: false,
      gcse_requirements: "GCSE Grade 4/C in English, Maths and Science",
      entry_requirements: "Typical offer: 112 UCAS tariff points from A-levels or equivalent. Must include a science subject.",
      cross_sell_options: []
    )

    Applicant.create!(
      student_id: "2026999",
      full_name: "Prefill Journey Candidate",
      email: "prefill.lookup@example.com",
      phone: "07700 111222",
      date_of_birth: Date.parse("2006-07-14"),
      source: "verification_prefill_test",
      intake_year: Time.current.year - 1,
      residency: "UK",
      clearing_level: "UG",
      clearing_course_code: "C800",
      clearing_tariff_points: 120,
      clearing_gcse_requirements_met: true,
      clearing_other_requirements_met: true
    )

    post status_check_verification_path,
         params: { verification_mode: "email", email: "prefill.lookup@example.com" },
         headers: @auth_headers
    assert_redirected_to status_check_email_verification_path

    post status_check_email_verification_path,
         params: { verification_action: "verify", verification_code: "1111" },
         headers: @auth_headers
    assert_redirected_to clearing_level_select_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.LEVEL_SELECT/, response.body)
    assert_match(/name="level"[^>]*value="UG"[^>]*checked/, response.body)

    post clearing_level_select_path, params: { level: "UG" }, headers: @auth_headers
    assert_redirected_to clearing_course_select_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/C800 - BSc \(Hons\) Psychology/, response.body)

    post clearing_course_select_path, params: { course_code: "C800" }, headers: @auth_headers
    assert_redirected_to clearing_grade_input_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/name="grades"/, response.body)
    assert_match(/value="120"/, response.body)

    post clearing_grade_input_path, params: { grades: "120", course_code: "C800" }, headers: @auth_headers
    assert_redirected_to clearing_entry_requirements_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/name="gcse_requirements_met"[^>]*value="true"[^>]*checked/, response.body)
    assert_match(/name="other_requirements_met"[^>]*value="true"[^>]*checked/, response.body)

    post clearing_entry_requirements_path,
         params: { gcse_requirements_met: "true", other_requirements_met: "true" },
         headers: @auth_headers
    assert_redirected_to clearing_outcome_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success

    get clearing_offer_complete_path(skip_lookup: true), headers: @auth_headers
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/value="Prefill Journey Candidate"/, response.body)
    assert_match(/value="prefill.lookup@example.com"/, response.body)
    assert_match(/value="07700 111222"/, response.body)
    assert_match(/value="2006-07-14"/, response.body)
  end

  test "email verification routes matched current-intake records to confirmation result" do
    Applicant.create!(
      student_id: "SRNEMAIL2026A",
      person_uid: "multi-intake-email",
      full_name: "Email Multi Intake Candidate",
      email: "multi.email@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "C/F",
      prior_interest: "C800",
      ucas_id: "6262626262",
      intake_year: Time.current.year,
      source: "verification_lookup_email_multi",
      residency: "UK"
    )

    Applicant.create!(
      student_id: "SRNEMAIL2026A",
      person_uid: "multi-intake-email",
      full_name: "Email Multi Intake Candidate",
      email: "multi.email@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "C/I",
      prior_interest: "V100",
      ucas_id: "6262626262",
      intake_year: Time.current.year,
      source: "verification_lookup_email_multi",
      residency: "UK"
    )

    post status_check_verification_path,
         params: { verification_mode: "email", email: "multi.email@example.com" },
         headers: @auth_headers
    assert_redirected_to status_check_email_verification_path

    post status_check_email_verification_path,
         params: { verification_action: "verify", verification_code: "1111" },
         headers: @auth_headers

    assert_redirected_to status_check_result_path

    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CONF\.RESULT\.MULTI/, response.body)
    assert_match(/Conditional firm/i, response.body)
    assert_match(/Other current-intake applications/i, response.body)
    assert_match(/both a conditional firm and a conditional insurance choice/i, response.body)
    additional_index = response.body.index("Other current-intake applications")
    detail_index = response.body.index("What does this mean?")
    assert_not_nil additional_index
    assert_not_nil detail_index
    assert_operator additional_index, :<, detail_index
  end
end
