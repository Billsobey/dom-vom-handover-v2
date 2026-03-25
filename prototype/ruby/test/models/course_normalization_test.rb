require "test_helper"

class CourseNormalizationTest < ActiveSupport::TestCase
  test "normalize_other_entry_requirements removes qualification framework lines and non-actionable text" do
    input = <<~TEXT
      BTEC: MPP
      International qualifications are considered individually.
      Subject-specific requirement: grade C in a relevant subject.
    TEXT

    result = Course.normalize_other_entry_requirements(input)

    assert_equal ["Subject-specific requirement: grade C in a relevant subject."], result
  end

  test "normalize_other_entry_requirements keeps concise actionable health checks" do
    input = <<~TEXT
      DBS check required.
      Occupational Health clearance required.
      Professional suitability declarations required.
      A Levels: 72 points
    TEXT

    result = Course.normalize_other_entry_requirements(input)

    assert_equal [
      "DBS check required.",
      "Occupational Health clearance required.",
      "Professional suitability declarations required."
    ], result
  end

  test "parsed_gcse_requirements splits into concise bullet lines" do
    course = Course.new(
      gcse_requirements: "GCSE 5 GCSEs at C/4 to include Mathematics/ English/ Science. Functional Skills Level 2 Numeracy will be considered in place of GCSE Mathematics."
    )

    assert_equal [
      "5 GCSEs at C/4 to include Mathematics/ English/ Science.",
      "Functional Skills Level 2 Numeracy will be considered in place of GCSE Mathematics."
    ], course.parsed_gcse_requirements
  end

  test "normalize_other_entry_requirements keeps a level include-grade clauses as actionable requirements" do
    input = "A minimum of 2 A Levels, including: grade D in Biology/Human Biology, grade D in a second related Science subject."

    result = Course.normalize_other_entry_requirements(input)

    assert_equal [input], result
  end

  test "normalize_other_entry_requirements keeps subject-specific a-level lines with letter grades" do
    input = "Subject-specific A-level requirement: C in Biology and a C in a second relevant science subject."

    result = Course.normalize_other_entry_requirements(input)

    assert_equal [input], result
  end
end
