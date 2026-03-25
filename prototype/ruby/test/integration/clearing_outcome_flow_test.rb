require "test_helper"

class ClearingOutcomeFlowTest < ActionDispatch::IntegrationTest
  setup do
    DecisionLog.delete_all
    ClearingEnquiry.delete_all
    Applicant.delete_all
    Course.delete_all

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

    @foundation_course = Course.create!(
      code: "F100",
      name: "BA (Hons) Accounting and Finance with Foundation",
      tariff_points: 64,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      is_foundation: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @course_with_foundation_downsell = Course.create!(
      code: "Q100",
      name: "BA (Hons) Accounting and Finance",
      tariff_points: 120,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      cross_sell_options: [@foundation_course.name],
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @associated_foundation_ineligible = Course.create!(
      code: "C110",
      name: "BSc (Hons) Cyber Security with Foundation",
      tariff_points: 96,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      is_foundation: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @alternative_foundation_course_one = Course.create!(
      code: "C120",
      name: "BSc (Hons) Computing with Foundation",
      tariff_points: 72,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      is_foundation: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @alternative_foundation_course_two = Course.create!(
      code: "C130",
      name: "BSc (Hons) Data Analytics with Foundation",
      tariff_points: 64,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      is_foundation: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @course_with_alternative_foundation_crosssell = Course.create!(
      code: "C100",
      name: "BSc (Hons) Cyber Security",
      tariff_points: 120,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      cross_sell_options: [
        @associated_foundation_ineligible.name,
        @alternative_foundation_course_one.name,
        @alternative_foundation_course_two.name
      ],
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @course_with_no_associated_foundation_crosssell = Course.create!(
      code: "C200",
      name: "BSc (Hons) Business Analytics",
      tariff_points: 120,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      cross_sell_options: [
        @alternative_foundation_course_one.name,
        @alternative_foundation_course_two.name
      ],
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @course_without_viable_route = Course.create!(
      code: "R100",
      name: "BA (Hons) Accounting and Finance",
      tariff_points: 120,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @course_evidence_required = Course.create!(
      code: "A100",
      name: "BA (Hons) Fine Art",
      tariff_points: 120,
      script_type: "RED",
      route_type: "INTERVIEW",
      open: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @upsell_foundation_course = Course.create!(
      code: "UF10",
      name: "BSc (Hons) Marine Biology with Foundation",
      tariff_points: 64,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      is_foundation: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @upsell_full_course_open = Course.create!(
      code: "UF11",
      name: "BSc (Hons) Marine Biology",
      tariff_points: 112,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      is_foundation: false,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @upsell_closed_foundation_course = Course.create!(
      code: "UF20",
      name: "BSc (Hons) Criminology with Foundation",
      tariff_points: 64,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      is_foundation: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @upsell_full_course_closed = Course.create!(
      code: "UF21",
      name: "BSc (Hons) Criminology",
      tariff_points: 104,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: false,
      is_foundation: false,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @refer_course = Course.create!(
      code: "N104",
      name: "BA (Hons) Business",
      tariff_points: nil,
      script_type: "REFER",
      route_type: "REFER",
      open: true,
      verbal_offer_allowed: false,
      gcse_requirements: "N/A",
      entry_requirements: "TRANSFER THROUGH TO ADMISSIONS"
    )

    @auth_headers = {
      "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(
        "digital@plymouth.ac.uk",
        ENV.fetch("PROTOTYPE_PASSWORD", "changeme")
      )
    }
  end

  test "happy path routes outcome to offer capture new then final offer result" do
    start_course_flow_for(@course_without_requirements, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_CAN_PROCEED/, response.body)

    get clearing_offer_complete_path(skip_lookup: true), headers: @auth_headers
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/Share your details/i, response.body)

    assert_difference -> { Applicant.count }, +1 do
      assert_difference -> { ClearingEnquiry.count }, +1 do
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
      end
    end

    assert_redirected_to clearing_result_path
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.RESULT\.OFFER/, response.body)
    assert_match(/Congratulations! You have received a digital offer/i, response.body)
    assert_match(/Institution code:/i, response.body)
    assert_match(/P60/, response.body)
    assert_match(/UCAS Hub/i, response.body)
  end

  test "eligible outcome does not expose ucas lookup branch and sends user to new capture" do
    start_course_flow_for(@course_without_requirements, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/Great news! We can give you a digital offer/i, response.body)
    assert_match(/We can give you an offer for <strong>BSc \(Hons\) Generic Studies\.<\/strong>/i, response.body)
    assert_no_match(/Great news! You’re eligible to apply/i, response.body)
    assert_no_match(/You’re eligible to apply for <strong>BSc \(Hons\) Generic Studies\.<\/strong>/i, response.body)
    assert_no_match(/journey-outcome-highlight__icon/, response.body)
    assert_no_match(/Find with UCAS ID/i, response.body)
    assert_no_match(%r{href="#{Regexp.escape(clearing_ucas_lookup_path)}"}, response.body)
    assert_match(%r{href="#{Regexp.escape(clearing_offer_complete_path(skip_lookup: true))}"}, response.body)
  end

  test "result screen redirects back to outcome until offer capture is completed" do
    start_course_flow_for(@course_without_requirements, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    get clearing_result_path, headers: @auth_headers
    assert_redirected_to clearing_outcome_path
  end

  test "foundation downsell outcome uses foundation-route copy and complete-details cta" do
    start_course_flow_for(@course_with_foundation_downsell, tariff_points: 80)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_DOWNSELL/, response.body)
    assert_match(/You’re eligible to apply for the foundation route/i, response.body)
    assert_match(/You’re not eligible to apply for/i, response.body)
    assert_match(/BA \(Hons\) Accounting and Finance/i, response.body)
    assert_match(/BA \(Hons\) Accounting and Finance with Foundation/i, response.body)
    assert_match(/Complete your details/i, response.body)
    assert_no_match(/Course details/i, response.body)
  end

  test "foundation downsell continue action switches to foundation course and opens capture flow" do
    start_course_flow_for(@course_with_foundation_downsell, tariff_points: 80)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, headers: @auth_headers

    assert_redirected_to clearing_offer_complete_path(skip_lookup: true)
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/BA \(Hons\) Accounting and Finance with Foundation/i, response.body)
  end

  test "related foundation option appears when associated foundation is not eligible but alternative foundations are eligible" do
    start_course_flow_for(@course_with_alternative_foundation_crosssell, tariff_points: 80)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_RELATED_FOUNDATION/, response.body)
    assert_match(/You’re eligible to apply for a foundation route/i, response.body)
    assert_match(/You’re not eligible to apply for BSc \(Hons\) Cyber Security/i, response.body)
    assert_match(/Recommended alternative/i, response.body)
    assert_match(/BSc \(Hons\) Computing with Foundation/i, response.body)
    assert_match(/View all foundation courses/i, response.body)
    assert_match(/Select a course/i, response.body)
    assert_match(/Complete your details/i, response.body)
    assert_no_match(/Course details/i, response.body)
    assert_no_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_ALTERNATIVE_FOUNDATION/, response.body)
  end

  test "related foundation option continue defaults to recommended alternative and opens capture flow" do
    start_course_flow_for(@course_with_alternative_foundation_crosssell, tariff_points: 80)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, headers: @auth_headers

    assert_redirected_to clearing_offer_complete_path(skip_lookup: true)
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/BSc \(Hons\) Computing with Foundation/i, response.body)
  end

  test "related foundation option dropdown selection overrides recommended alternative" do
    start_course_flow_for(@course_with_alternative_foundation_crosssell, tariff_points: 80)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, params: { foundation_course_code: @alternative_foundation_course_two.code }, headers: @auth_headers

    assert_redirected_to clearing_offer_complete_path(skip_lookup: true)
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/BSc \(Hons\) Data Analytics with Foundation/i, response.body)
  end

  test "alternative foundation option appears when no associated foundation exists but alternatives are eligible" do
    start_course_flow_for(@course_with_no_associated_foundation_crosssell, tariff_points: 80)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_ALTERNATIVE_FOUNDATION/, response.body)
    assert_match(/You’re eligible to apply for an alternative foundation route/i, response.body)
    assert_match(/You’re not eligible for BSc \(Hons\) Business Analytics or its foundation route/i, response.body)
    assert_match(/Recommended alternative/i, response.body)
    assert_match(/BSc \(Hons\) Computing with Foundation/i, response.body)
    assert_match(/View all foundation courses/i, response.body)
    assert_match(/Complete your details/i, response.body)
    assert_no_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_RELATED_FOUNDATION/, response.body)
  end

  test "alternative foundation option continue defaults to recommended alternative and opens capture flow" do
    start_course_flow_for(@course_with_no_associated_foundation_crosssell, tariff_points: 80)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, headers: @auth_headers

    assert_redirected_to clearing_offer_complete_path(skip_lookup: true)
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/BSc \(Hons\) Computing with Foundation/i, response.body)
  end

  test "alternative foundation option dropdown selection overrides recommended alternative" do
    start_course_flow_for(@course_with_no_associated_foundation_crosssell, tariff_points: 80)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, params: { foundation_course_code: @alternative_foundation_course_two.code }, headers: @auth_headers

    assert_redirected_to clearing_offer_complete_path(skip_lookup: true)
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/BSc \(Hons\) Data Analytics with Foundation/i, response.body)
  end

  test "alternative foundation option does not appear when no eligible alternative foundation exists" do
    start_course_flow_for(@course_with_foundation_downsell, tariff_points: 50)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_FOUNDATION/, response.body)
    assert_no_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_ALTERNATIVE_FOUNDATION/, response.body)
  end

  test "refer admissions outcome does not show foundation screen for refer route courses" do
    start_course_flow_for(@refer_course, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.REFER_ADMISSIONS/, response.body)
    assert_match(/This course requires an Admissions review/i, response.body)
    assert_match(/Contact Admissions/i, response.body)
    assert_match(%r{href="tel:\+441752585858"}, response.body)
    assert_no_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_FOUNDATION/, response.body)
  end

  test "not eligible foundation outcome matches no-viable-route copy and start-over path" do
    start_course_flow_for(@course_without_viable_route, tariff_points: 0)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.NOT_ELIGIBLE_FOUNDATION/, response.body)
    assert_match(/You cannot apply for this course today/i, response.body)
    assert_match(/You are not eligible for/i, response.body)
    assert_match(/BA \(Hons\) Accounting and Finance/i, response.body)
    assert_match(/contact us/i, response.body)
    assert_match(%r{href="tel:\+441752585858"}, response.body)
    assert_match(/Start over/i, response.body)
    assert_match(%r{href="#{Regexp.escape(clearing_start_path)}"}, response.body)
    assert_no_match(/Course details/i, response.body)
    assert_no_match(/Alternative options/i, response.body)
    assert_no_match(/journey-outcome-highlight__icon/, response.body)
  end

  test "eligible evidence required outcome uses one-more-step copy and keeps admissions cta" do
    start_course_flow_for(@course_evidence_required, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_EVIDENCE_REQUIRED/, response.body)
    assert_match(/You’re eligible to apply with one more step/i, response.body)
    assert_match(/You’re eligible to apply for/i, response.body)
    assert_match(/BA \(Hons\) Fine Art/i, response.body)
    assert_match(/next step/i, response.body)
    assert_match(/Next, we’ll ask for a few contact details so we can prepare your digital offer\./i, response.body)
    assert_match(/Contact Admissions/i, response.body)
    assert_match(%r{href="tel:\+441752585858"}, response.body)
    assert_no_match(/Course details/i, response.body)
    assert_no_match(/Alternative options/i, response.body)
  end

  test "eligible upsell appears only for foundation selection with open full course and tariff met for full course" do
    start_course_flow_for(@upsell_foundation_course, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_UPSELL/, response.body)
    assert_match(/Great news! You’re eligible to apply for the full course/i, response.body)
    assert_match(/I want to apply for BSc \(Hons\) Marine Biology/i, response.body)
    assert_match(/I want to continue with my application for BSc \(Hons\) Marine Biology with Foundation/i, response.body)
    assert_match(/Complete your details/i, response.body)
    assert_no_match(/Course details/i, response.body)
  end

  test "eligible upsell does not appear when matching full course is closed" do
    start_course_flow_for(@upsell_closed_foundation_course, tariff_points: 120)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_CAN_PROCEED/, response.body)
    assert_no_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_UPSELL/, response.body)
  end

  test "eligible upsell does not appear when tariff does not meet full course requirement" do
    start_course_flow_for(@upsell_foundation_course, tariff_points: 100)

    assert_redirected_to clearing_entry_requirements_path
    follow_redirect!(headers: @auth_headers)
    assert_redirected_to clearing_outcome_path
    follow_redirect!(headers: @auth_headers)

    assert_response :success
    assert_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_CAN_PROCEED/, response.body)
    assert_no_match(/SCR\.CLR\.OUTCOME\.ELIGIBLE_UPSELL/, response.body)
  end

  test "eligible upsell selection routes to selected full course and capture new flow" do
    start_course_flow_for(@upsell_foundation_course, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, params: { upsell_route: "full" }, headers: @auth_headers

    assert_redirected_to clearing_offer_complete_path(skip_lookup: true)
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/BSc \(Hons\) Marine Biology/i, response.body)
  end

  test "eligible upsell selection routes to selected foundation course and capture new flow" do
    start_course_flow_for(@upsell_foundation_course, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, params: { upsell_route: "foundation" }, headers: @auth_headers

    assert_redirected_to clearing_offer_complete_path(skip_lookup: true)
    follow_redirect!(headers: @auth_headers)
    assert_response :success
    assert_match(/SCR\.CLR\.OFFER_CAPTURE\.NEW/, response.body)
    assert_match(/BSc \(Hons\) Marine Biology with Foundation/i, response.body)
  end

  test "eligible upsell requires a route selection before continuing" do
    start_course_flow_for(@upsell_foundation_course, tariff_points: 120)
    follow_redirect!(headers: @auth_headers)
    follow_redirect!(headers: @auth_headers)

    post clearing_outcome_path, params: { upsell_route: "" }, headers: @auth_headers

    assert_response :unprocessable_entity
    assert_match(/Select the route you want to continue with\./i, response.body)
  end

  private

  def start_course_flow_for(course, tariff_points:)
    get clearing_start_path, headers: @auth_headers
    post clearing_level_select_path, params: { level: "UG" }, headers: @auth_headers
    post clearing_course_select_path, params: { course_code: course.code }, headers: @auth_headers
    post clearing_grade_input_path, params: { grades: tariff_points }, headers: @auth_headers
  end
end
