require "test_helper"

class ApplicantConstraintsTest < ActiveSupport::TestCase
  test "allows one firm and one insurance status in the same intake year" do
    Applicant.create!(valid_attrs(current_status: "C/F"))

    insurance = Applicant.new(valid_attrs(current_status: "U/I", prior_interest: "X101"))
    assert_predicate insurance, :valid?
  end

  test "rejects a second firm status in the same intake year" do
    Applicant.create!(valid_attrs(current_status: "U/F"))

    second_firm = Applicant.new(valid_attrs(current_status: "C/F", prior_interest: "X101"))
    assert_not second_firm.valid?
    assert_includes second_firm.errors.full_messages.join(" "), "Only one firm application status is allowed"
  end

  test "rejects a second insurance status in the same intake year" do
    Applicant.create!(valid_attrs(current_status: "C/F"))

    Applicant.create!(valid_attrs(current_status: "C/I", prior_interest: "X101"))
    second_insurance = Applicant.new(valid_attrs(current_status: "U/I", prior_interest: "X102"))
    assert_not second_insurance.valid?
    assert_includes second_insurance.errors.full_messages.join(" "), "Only one insurance application status is allowed"
  end

  test "rejects a second dom or vom offered record in the same intake year" do
    Applicant.create!(valid_attrs(current_status: "C/F", dom_offer_made: true))

    second_dom_vom = Applicant.new(valid_attrs(current_status: "U/I", prior_interest: "X101", vom_offer_made: true))
    assert_not second_dom_vom.valid?
    assert_includes second_dom_vom.errors.full_messages.join(" "), "Only one DOM/VOM offered application is allowed"
  end

  test "rejects records marked as both dom and vom offered" do
    invalid = Applicant.new(valid_attrs(current_status: "C/F", dom_offer_made: true, vom_offer_made: true))
    assert_not invalid.valid?
    assert_includes invalid.errors.full_messages.join(" "), "cannot be marked as both DOM and VOM offered"
  end

  test "rejects more than two applications in the same intake year" do
    Applicant.create!(valid_attrs(current_status: "C/F"))
    Applicant.create!(valid_attrs(current_status: "C/I", prior_interest: "X101"))

    third_application = Applicant.new(valid_attrs(current_status: "U/I", prior_interest: "X102"))
    assert_not third_application.valid?
    assert_includes third_application.errors.full_messages.join(" "), "No more than two applications are allowed"
  end

  test "rejects dual-application combinations outside allowed table" do
    Applicant.create!(valid_attrs(current_status: "C/F"))

    invalid_pair = Applicant.new(valid_attrs(current_status: "_/_", prior_interest: "X101"))
    assert_not invalid_pair.valid?
    assert_includes invalid_pair.errors.full_messages.join(" "), "statuses must be one of: C/F + C/I, C/F + U/I, U/F + C/I, or U/F + U/I"
  end

  test "rejects multi-application groups with inconsistent identifiers" do
    Applicant.create!(valid_attrs(current_status: "C/F"))

    inconsistent_identifier = Applicant.new(
      valid_attrs(current_status: "U/I", prior_interest: "X101", student_id: "constraint-person-alt")
    )
    assert_not inconsistent_identifier.valid?
    assert_includes inconsistent_identifier.errors.full_messages.join(" "), "must share one Student Reference Number"
  end

  private

  def valid_attrs(overrides = {})
    {
      person_uid: "constraint-person",
      intake_year: 2026,
      student_id: "constraint-person-srn",
      ucas_id: "7000000001",
      full_name: "Constraint Candidate",
      email: "constraint@example.com",
      date_of_birth: Date.parse("2002-01-01"),
      residency: "UK",
      source: "constraint_test",
      prior_interest: "X100"
    }.merge(overrides)
  end
end
