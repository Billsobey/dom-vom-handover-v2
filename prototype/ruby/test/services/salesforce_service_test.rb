require "test_helper"

class SalesforceServiceTest < ActiveSupport::TestCase
  setup do
    DecisionLog.delete_all
    ClearingEnquiry.delete_all
    Applicant.delete_all
    Course.delete_all

    @verbal_with_requirements = Course.create!(
      code: "V100",
      name: "BA (Hons) History",
      tariff_points: 104,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      gcse_requirements: "GCSE English and Maths at Grade 4/C or above",
      entry_requirements: "Typical offer: 104 UCAS tariff points"
    )

    @verbal_without_requirements = Course.create!(
      code: "X100",
      name: "BSc (Hons) Generic Studies",
      tariff_points: 96,
      script_type: "GREEN",
      route_type: "VERBAL_OFFER",
      open: true,
      gcse_requirements: nil,
      entry_requirements: nil
    )

    @interview_course = Course.create!(
      code: "B741",
      name: "BSc (Hons) Adult Nursing",
      tariff_points: 120,
      script_type: "RED",
      route_type: "INTERVIEW",
      open: true,
      gcse_requirements: "GCSE English, Maths and Science at Grade 4/C or above",
      entry_requirements: "Interview and DBS required"
    )

    @portfolio_course = Course.create!(
      code: "W400",
      name: "BA (Hons) Fine Art",
      tariff_points: 104,
      script_type: "BLUE",
      route_type: "PORTFOLIO",
      open: true,
      gcse_requirements: "GCSE English at Grade 4/C or above",
      entry_requirements: "Portfolio review required"
    )
  end

  test "tariff met and no requirements keeps existing outcome" do
    result = SalesforceService.make_decision("X100", 100)

    assert_equal "VERBAL_OFFER_MADE", result[:outcome]
  end

  test "tariff met and additional requirements not met becomes non verbal offer" do
    result = SalesforceService.make_decision("V100", 120, additional_requirements_met: false)

    assert_equal "NON_VERBAL_OFFER", result[:outcome]
    assert_match(/additional entry requirements/i, result[:reason])
  end

  test "tariff met and requirements confirmed keeps existing verbal offer outcome" do
    result = SalesforceService.make_decision("V100", 120, additional_requirements_met: true)

    assert_equal "VERBAL_OFFER_MADE", result[:outcome]
  end

  test "small tariff gap no longer returns near miss non verbal outcome" do
    result = SalesforceService.make_decision("V100", 99)

    assert_equal "REJECT", result[:outcome]
    assert_equal 5, result[:tariff_gap]
  end

  test "zero tariff input is treated as numeric and rejected, not referred" do
    result = SalesforceService.make_decision("X100", 0)

    assert_equal "REJECT", result[:outcome]
    assert_equal 96, result[:tariff_gap]
  end

  test "interview route with unmet additional requirements becomes non verbal offer" do
    result = SalesforceService.make_decision("B741", 120, additional_requirements_met: false)

    assert_equal "NON_VERBAL_OFFER", result[:outcome]
  end

  test "portfolio route with unmet additional requirements becomes non verbal offer" do
    result = SalesforceService.make_decision("W400", 110, additional_requirements_met: false)

    assert_equal "NON_VERBAL_OFFER", result[:outcome]
  end

  test "check_applicant returns all current-intake applications for matched person" do
    higher_priority = Applicant.create!(
      student_id: "SRN-A-2026",
      person_uid: "person-a",
      intake_year: 2026,
      full_name: "Lookup Person",
      email: "lookup.person@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "C/F",
      prior_interest: "V100",
      ucas_id: "9090909090",
      residency: "UK"
    )

    latest = Applicant.create!(
      student_id: "SRN-A-2026",
      person_uid: "person-a",
      intake_year: 2026,
      full_name: "Lookup Person",
      email: "lookup.person@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "C/I",
      prior_interest: "C800",
      ucas_id: "9090909090",
      residency: "UK"
    )

    Applicant.create!(
      student_id: "SRN-A-2026",
      person_uid: "person-a",
      intake_year: 2025,
      full_name: "Lookup Person",
      email: "lookup.person@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "R",
      prior_interest: "X100",
      ucas_id: "9090909090",
      residency: "UK"
    )

    result = SalesforceService.check_applicant("lookup.person@example.com", intake_year: 2026)

    assert_equal :found, result[:status]
    assert_equal "person-a", result[:person_uid]
    assert_equal 2, result[:applications].size
    assert_equal higher_priority.id, result[:primary_application].id
    assert_equal "C/F", result[:current_status]
  end

  test "check_applicant maps dom vom offer flags to dom_vom_offered status and prioritises it" do
    Applicant.create!(
      student_id: "SRN-BASE",
      person_uid: "person-offer",
      intake_year: 2026,
      full_name: "Offer Holder",
      email: "offer.holder@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "U/I",
      prior_interest: "V100",
      ucas_id: "9393939393",
      residency: "UK"
    )

    offered = Applicant.create!(
      student_id: "SRN-BASE",
      person_uid: "person-offer",
      intake_year: 2026,
      full_name: "Offer Holder",
      email: "offer.holder@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "C/F",
      prior_interest: "C800",
      ucas_id: "9393939393",
      dom_offer_made: true,
      residency: "UK"
    )

    result = SalesforceService.check_applicant("SRN-BASE", intake_year: 2026)

    assert_equal :found, result[:status]
    assert_equal offered.id, result[:primary_application].id
    assert_equal "DOM_VOM_OFFERED", result[:current_status]
  end

  test "check_applicant prefers person record with populated current status for duplicate ucas id" do
    Applicant.create!(
      student_id: "SRN-LEGACY-UI",
      person_uid: "legacy-person",
      intake_year: 2026,
      full_name: "Legacy Holder",
      email: "legacy.holder@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: nil,
      prior_interest: "V100",
      ucas_id: "5555555555",
      residency: "UK"
    )

    Applicant.create!(
      student_id: "SRN-LIVE-UI",
      person_uid: "live-person",
      intake_year: 2026,
      full_name: "Live Holder",
      email: "live.holder@example.com",
      date_of_birth: Date.parse("2000-01-01"),
      current_status: "U/I",
      prior_interest: "C800",
      ucas_id: "5555555555",
      residency: "UK"
    )

    result = SalesforceService.check_applicant("5555555555", intake_year: 2026)

    assert_equal :found, result[:status]
    assert_equal "live-person", result[:person_uid]
    assert_equal "U/I", result[:current_status]
  end
end
