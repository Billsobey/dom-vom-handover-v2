require "test_helper"

class StatusCheckResultCtaTest < ActionDispatch::IntegrationTest
  setup do
    ClearingEnquiry.delete_all
    Applicant.delete_all
    Course.delete_all

    Course.create!(
      code: "X100",
      name: "BSc (Hons) Generic Studies",
      tariff_points: 96,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true
    )

    @auth_headers = {
      "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(
        "digital@plymouth.ac.uk",
        ENV.fetch("PROTOTYPE_PASSWORD", "changeme")
      )
    }
  end

  test "each status code shows the expected primary next-step action" do
    expected_actions = {
      "DOM_VOM_OFFERED" => { label: "Open UCAS Hub", href: "https://www.ucas.com/dashboard" },
      "U/F" => { label: "View induction and enrolment", href: "https://www.plymouth.ac.uk/induction" },
      "U/I" => { label: "Check course vacancies", href: clearing_level_select_path },
      "C/F" => { label: "Review outstanding conditions in Applicant Portal", href: nil },
      "C/I" => { label: "Check firm-choice update in UCAS Hub", href: "https://www.ucas.com/dashboard" },
      "_/_" => { label: "Check UCAS Hub for updates", href: "https://www.ucas.com/dashboard" },
      "_/F" => { label: "Refresh UCAS Hub shortly", href: "https://www.ucas.com/dashboard" },
      "_/I" => { label: "Refresh UCAS Hub shortly", href: "https://www.ucas.com/dashboard" },
      "U/_" => { label: "Respond in UCAS Hub", href: "https://www.ucas.com/dashboard" },
      "C/_" => { label: "Respond in UCAS Hub", href: "https://www.ucas.com/dashboard" },
      "R_ALERT" => { label: "Start a new Clearing enquiry", href: clearing_level_select_path },
      "R" => { label: "Start a new Clearing enquiry", href: clearing_level_select_path },
      "W" => { label: "Start a new Clearing enquiry", href: clearing_level_select_path },
      "D" => { label: "Start a new Clearing enquiry", href: clearing_level_select_path },
      "C/D" => { label: "Start a new Clearing enquiry", href: clearing_level_select_path },
      "U/D" => { label: "Start a new Clearing enquiry", href: clearing_level_select_path }
    }

    expected_actions.each_with_index do |(status, expectation), index|
      applicant = create_applicant_for_status(status, index)

      get status_check_path(applicant.ucas_id), headers: @auth_headers
      assert_response :success, "Expected success for status #{status}"
      assert_match(/#{Regexp.escape(expectation[:label])}/, response.body, "Expected CTA label for status #{status}")
      if expectation[:href].present?
        assert_match(%r{href="#{Regexp.escape(expectation[:href])}"}, response.body, "Expected CTA link for status #{status}")
      else
        assert_no_match(%r{href="https://www\.ucas\.com/dashboard"}, response.body, "Expected no UCAS Hub link for status #{status}")
      end
    end
  end

  test "r alert status surfaces failed dbs reason and clearing-only cta" do
    applicant = create_applicant_for_status("R_ALERT", 103)
    applicant.update!(alert_reason: "Failed DBS check")

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/Failed DBS check/, response.body)
    assert_match(/Start a new Clearing enquiry/, response.body)
    assert_match(%r{href="#{Regexp.escape(clearing_level_select_path)}"}, response.body)
  end

  test "dom vom offered status shows expected label detail and CTA" do
    applicant = create_applicant_for_status("DOM_VOM_OFFERED", 101)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/You are holding an informal offer\?/, response.body)
    assert_match(/Holding an invite to apply/i, response.body)
    assert_match(/holding an informal offer/i, response.body)
    assert_match(/invitation to apply to a course/i, response.body)
    assert_match(/Open UCAS Hub/, response.body)
    assert_match(%r{href="https://www.ucas.com/dashboard"}, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "vom mode uses dom vom offered status script and screen id" do
    applicant = create_applicant_for_status("DOM_VOM_OFFERED", 102)

    get status_check_path(applicant.ucas_id, view: "vom"), headers: @auth_headers

    assert_response :success
    assert_match(/SCR\.VOM\.CONF\.RESULT\.DOM_VOM_OFFERED/, response.body)
    assert_match(/DOM\/VOM invitation in this intake cycle/i, response.body)
    assert_match(/invitation to apply to a course/i, response.body)
  end

  test "dom vom offered status avoids application wording in headings" do
    applicant = create_applicant_for_status("DOM_VOM_OFFERED", 105)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/You are holding an informal offer\?/, response.body)
    assert_match(/Holding an invite to apply/, response.body)
    assert_no_match(/Your current application status is:/, response.body)
  end

  test "single unconditional firm result uses confirmed-place summary copy" do
    applicant = create_applicant_for_status("U/F", 106)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/Your place is confirmed/, response.body)
    assert_match(/Course:\s*<\/span>\s*<strong>BSc \(Hons\) Generic Studies<\/strong>/, response.body)
    assert_match(/UCAS code:\s*<\/span>\s*<strong>X100<\/strong>/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Unconditional firm<\/strong>/, response.body)
    assert_match(/We(?:&apos;|')ll send you a <strong>confirmation email<\/strong>/, response.body)
    assert_match(/<strong>induction pages<\/strong>/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single conditional firm result uses conditional-offer summary copy" do
    applicant = create_applicant_for_status("C/F", 107)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/You have a conditional offer/, response.body)
    assert_match(/Course:\s*<\/span>\s*<strong>BSc \(Hons\) Generic Studies<\/strong>/, response.body)
    assert_match(/UCAS code:\s*<\/span>\s*<strong>X100<\/strong>/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Conditional firm<\/strong>/, response.body)
    assert_match(/Check <strong>Applicant portal<\/strong> to look at the <strong>outstanding conditions<\/strong>/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single unconditional insurance result uses insurance-confirmed summary copy" do
    applicant = create_applicant_for_status("U/I", 108)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/Your insurance place is confirmed/, response.body)
    assert_match(/Course:\s*<\/span>\s*<strong>BSc \(Hons\) Generic Studies<\/strong>/, response.body)
    assert_match(/UCAS code:\s*<\/span>\s*<strong>X100<\/strong>/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Unconditional insurance<\/strong>/, response.body)
    assert_match(/firm choice does not confirm your place/, response.body)
    assert_match(/check that your course still has vacancies first/, response.body)
    assert_match(/self-release from your firm choice in UCAS Hub/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single conditional insurance result uses conditional-insurance summary copy" do
    applicant = create_applicant_for_status("C/I", 109)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/You have a conditional insurance offer/, response.body)
    assert_match(/Course:\s*<\/span>\s*<strong>BSc \(Hons\) Generic Studies<\/strong>/, response.body)
    assert_match(/UCAS code:\s*<\/span>\s*<strong>X100<\/strong>/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Conditional insurance<\/strong>/, response.body)
    assert_match(/Please contact your firm choice first/, response.body)
    assert_match(/offer with University of Plymouth will move to conditional firm/, response.body)
    assert_match(/need to meet any outstanding conditions/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single pending firm update result uses application-received summary copy" do
    applicant = create_applicant_for_status("_/F", 110)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/Your application has been received/, response.body)
    assert_match(/Course:\s*<\/span>\s*<strong>BSc \(Hons\) Generic Studies<\/strong>/, response.body)
    assert_match(/UCAS code:\s*<\/span>\s*<strong>X100<\/strong>/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Decision pending update<\/strong>/, response.body)
    assert_match(/made a decision\. It is being updated in UCAS/, response.body)
    assert_match(/Check <strong>UCAS hub<\/strong> regularly for updates/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single pending insurance update result uses application-received summary copy" do
    applicant = create_applicant_for_status("_/I", 111)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/Your application has been received/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Decision pending update<\/strong>/, response.body)
    assert_match(/Check <strong>UCAS hub<\/strong> regularly for updates/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single action-required statuses use action summary copy" do
    ["U/_", "C/_"].each_with_index do |status, idx|
      applicant = create_applicant_for_status(status, 112 + idx)

      get status_check_path(applicant.ucas_id), headers: @auth_headers

      assert_response :success
      assert_match(/Your application requires an action/, response.body)
      assert_match(/Current application status:\s*<\/span>\s*<strong>Action required<\/strong>/, response.body)
      assert_match(/Check <strong>UCAS hub<\/strong> to view the details and respond/, response.body)
      assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
    end
  end

  test "single rejected result uses warning summary copy" do
    applicant = create_applicant_for_status("R", 114)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/Your application was unsuccessful/, response.body)
    assert_match(/Course:\s*<\/span>\s*<strong>BSc \(Hons\) Generic Studies<\/strong>/, response.body)
    assert_match(/UCAS code:\s*<\/span>\s*<strong>X100<\/strong>/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Rejected<\/strong>/, response.body)
    assert_match(/unable to offer you a place/, response.body)
    assert_match(/<strong>digital offer service<\/strong>/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single declined result uses warning summary copy" do
    applicant = create_applicant_for_status("D", 115)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/You have declined your offer/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Declined<\/strong>/, response.body)
    assert_match(/<strong>digital offer service<\/strong>/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single U/D and C/D results use declined-offer warning summary copy" do
    ["U/D", "C/D"].each_with_index do |status, idx|
      applicant = create_applicant_for_status(status, 118 + idx)

      get status_check_path(applicant.ucas_id), headers: @auth_headers

      assert_response :success
      assert_match(/You have declined your offer/, response.body)
      assert_match(/Current application status:\s*<\/span>\s*<strong>Declined<\/strong>/, response.body)
      assert_match(/<strong>digital offer service<\/strong>/, response.body)
      assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
    end
  end

  test "single withdrawn result uses warning summary copy" do
    applicant = create_applicant_for_status("W", 116)

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/You have withdrawn your application/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Withdrawn<\/strong>/, response.body)
    assert_match(/<strong>digital offer service<\/strong>/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "single rejected alert result uses warning summary copy with rejection reason" do
    applicant = create_applicant_for_status("R_ALERT", 117)
    applicant.update!(alert_reason: "Failed DBS check")

    get status_check_path(applicant.ucas_id), headers: @auth_headers

    assert_response :success
    assert_match(/Your application was unsuccessful/, response.body)
    assert_match(/Current application status:\s*<\/span>\s*<strong>Rejected with an Alert<\/strong>/, response.body)
    assert_match(/Reason for rejection:\s*<\/span>\s*<strong>Failed DBS check<\/strong>/, response.body)
    assert_match(/unable to offer you a place/, response.body)
    assert_match(/<strong>digital offer service<\/strong>/, response.body)
    assert_no_match(/We’ve successfully matched your UCAS record/, response.body)
  end

  test "result screen ids use normalized tokens without slash underscores" do
    {
      "U/F" => "UF",
      "C/F" => "CF",
      "U/I" => "UI",
      "C/I" => "CI",
      "_/F" => "_F",
      "_/I" => "_I",
      "U/_" => "U_",
      "C/_" => "C_",
      "U/D" => "UD",
      "C/D" => "CD"
    }.each_with_index do |(status, token), index|
      applicant = create_applicant_for_status(status, 200 + index)
      get status_check_path(applicant.ucas_id), headers: @auth_headers

      assert_response :success
      assert_match(/data-dom-screen-id="SCR\.CONF\.RESULT\.#{token}"/, response.body)
    end
  end

  test "vom mode uses conditional firm plus unconditional insurance permutation script for multi results" do
    Applicant.create!(
      full_name: "Multi CF UI",
      email: "multi-cf-ui@example.com",
      current_status: "C/F",
      prior_interest: "X100",
      ucas_id: "8181818181",
      student_id: "SRN818181",
      person_uid: "multi-cf-ui-person",
      intake_year: Time.current.year,
      residency: "UK"
    )
    Applicant.create!(
      full_name: "Multi CF UI",
      email: "multi-cf-ui@example.com",
      current_status: "U/I",
      prior_interest: "V100",
      ucas_id: "8181818181",
      student_id: "SRN818181",
      person_uid: "multi-cf-ui-person",
      intake_year: Time.current.year,
      residency: "UK"
    )

    get status_check_path("8181818181", view: "vom"), headers: @auth_headers

    assert_response :success
    assert_match(/currently hold <strong>Conditional Firm<\/strong> and <strong>Unconditional Insurance<\/strong>/i, response.body)
    assert_match(/Unconditional Insurance choice remains available as your backup/i, response.body)
  end

  test "vom mode uses conditional firm plus conditional insurance permutation script for multi results" do
    Applicant.create!(
      full_name: "Multi CF CI",
      email: "multi-cf-ci@example.com",
      current_status: "C/F",
      prior_interest: "X100",
      ucas_id: "8282828282",
      student_id: "SRN828282",
      person_uid: "multi-cf-ci-person",
      intake_year: Time.current.year,
      residency: "UK"
    )
    Applicant.create!(
      full_name: "Multi CF CI",
      email: "multi-cf-ci@example.com",
      current_status: "C/I",
      prior_interest: "V100",
      ucas_id: "8282828282",
      student_id: "SRN828282",
      person_uid: "multi-cf-ci-person",
      intake_year: Time.current.year,
      residency: "UK"
    )

    get status_check_path("8282828282", view: "vom"), headers: @auth_headers

    assert_response :success
    assert_match(/currently hold two active choices with us: <strong>Conditional Firm<\/strong> and <strong>Conditional Insurance<\/strong>/i, response.body)
    assert_match(/Both choices have conditions/i, response.body)
  end

  test "vom mode uses unconditional firm plus conditional insurance permutation script for multi results" do
    Applicant.create!(
      full_name: "Multi UF CI",
      email: "multi-uf-ci@example.com",
      current_status: "U/F",
      prior_interest: "X100",
      ucas_id: "8383838383",
      student_id: "SRN838383",
      person_uid: "multi-uf-ci-person",
      intake_year: Time.current.year,
      residency: "UK"
    )
    Applicant.create!(
      full_name: "Multi UF CI",
      email: "multi-uf-ci@example.com",
      current_status: "C/I",
      prior_interest: "V100",
      ucas_id: "8383838383",
      student_id: "SRN838383",
      person_uid: "multi-uf-ci-person",
      intake_year: Time.current.year,
      residency: "UK"
    )

    get status_check_path("8383838383", view: "vom"), headers: @auth_headers

    assert_response :success
    assert_match(/currently hold <strong>Unconditional Firm<\/strong> and <strong>Conditional Insurance<\/strong>/i, response.body)
    assert_match(/Firm place is already confirmed/i, response.body)
  end

  test "vom mode uses unconditional firm plus unconditional insurance permutation script for multi results" do
    Applicant.create!(
      full_name: "Multi UF UI",
      email: "multi-uf-ui@example.com",
      current_status: "U/F",
      prior_interest: "X100",
      ucas_id: "8484848484",
      student_id: "SRN848484",
      person_uid: "multi-uf-ui-person",
      intake_year: Time.current.year,
      residency: "UK"
    )
    Applicant.create!(
      full_name: "Multi UF UI",
      email: "multi-uf-ui@example.com",
      current_status: "U/I",
      prior_interest: "V100",
      ucas_id: "8484848484",
      student_id: "SRN848484",
      person_uid: "multi-uf-ui-person",
      intake_year: Time.current.year,
      residency: "UK"
    )

    get status_check_path("8484848484", view: "vom"), headers: @auth_headers

    assert_response :success
    assert_match(/currently hold <strong>Unconditional Firm<\/strong> and <strong>Unconditional Insurance<\/strong>/i, response.body)
    assert_match(/Firm place is already confirmed/i, response.body)
  end

  test "vom r alert script includes alert reason instruction without insertion wording" do
    applicant = create_applicant_for_status("R_ALERT", 104)
    applicant.update!(alert_reason: "Failed DBS check")

    get status_check_path(applicant.ucas_id, view: "vom"), headers: @auth_headers

    assert_response :success
    assert_match(/The note on your file says this is due to:\s*<strong>Failed DBS check<\/strong>/i, response.body)
    assert_match(/Instruction:\s*(?:<\/strong>\s*)?Check the Salesforce alert reason\./i, response.body)
    assert_no_match(/insert it below/i, response.body)
  end

  private

  def create_applicant_for_status(status, index)
    is_dom_vom_offered = status == "DOM_VOM_OFFERED"

    Applicant.create!(
      full_name: "Status #{status} Applicant",
      email: "status-#{index}@example.com",
      current_status: (is_dom_vom_offered ? "C/F" : status),
      prior_interest: "X100",
      ucas_id: format("%010d", index + 1),
      person_uid: "status-person-#{index}",
      intake_year: Time.current.year,
      dom_offer_made: is_dom_vom_offered,
      residency: "UK"
    )
  end
end
