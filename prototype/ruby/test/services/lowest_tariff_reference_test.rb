require "test_helper"

class LowestTariffReferenceTest < ActiveSupport::TestCase
  test "sanitize_gcse_requirements removes internal referral instructions" do
    input = "Grade C/4 in English. If grade D/3 refer to Academic."

    assert_equal "GCSE grade 4/C in English.", LowestTariffReference.sanitize_gcse_requirements(input)
  end

  test "sanitize_entry_requirements removes clearing enquiry and referral instructions" do
    input = "Refer nonstandard qualifications including international to Admissions but make sure you update the Clearing Enquiry first."

    assert_nil LowestTariffReference.sanitize_entry_requirements(input)
  end

  test "sanitize_entry_requirements removes transfer-only admissions routing from additional requirements data" do
    input = "TRANSFER THROUGH TO ADMISSIONS"

    assert_nil LowestTariffReference.sanitize_entry_requirements(input)
  end

  test "sanitize_entry_requirements extracts concise additional requirements from mixed operational text" do
    input = <<~TEXT
      A Level: 64 points, plus Audition & Interview
      Requires Occupational Health, DBS (Police Check), plus satisfactory self-declaration completion and proof of qualification for GCSEs.
      Refer nonstandard qualifications including international to Admissions but make sure you update the Clearing Enquiry first.
    TEXT

    result = LowestTariffReference.sanitize_entry_requirements(input)

    assert_match(/Audition required\./i, result)
    assert_match(/Interview required\./i, result)
    assert_match(/DBS check required\./i, result)
    assert_match(/Occupational Health clearance required\./i, result)
    refute_match(/Clearing Enquiry/i, result)
  end

  test "sanitize_entry_requirements keeps subject requirements concise for long lists" do
    input = "A Levels: 104 points must include C in a relevant science: C at A-level in one of the following: Biology/Human Biology; Chemistry; Computing; Design and Technology; Electronics; Environmental Studies; Geography; Geology; Maths/Pure Maths/Further Maths; Life and Health Sciences; Physical Education; Physics; Psychology; Science (applied); Statistics"

    result = LowestTariffReference.sanitize_entry_requirements(input)

    assert_match(/Subject-specific A-level requirement:/, result)
    assert_operator result.length, :<=, 130
  end

  test "parse_tariff supports a level with ucas points wording" do
    input = "A Level: 72 UCAS points from a minimum of 2 A Levels."

    assert_equal 72, LowestTariffReference.parse_tariff(input)
  end

  test "parse_tariff supports standard a levels wording" do
    input = "A Levels: 104 points must include C in a relevant science."

    assert_equal 104, LowestTariffReference.parse_tariff(input)
  end

  test "sanitize_entry_requirements preserves a level subject-grade conditions in concise format" do
    input = <<~TEXT
      A Level: 72 UCAS points from a minimum of 2 A Levels to include grade D in Biology/Human Biology and a D in a 2nd related Science subject.
      BTEC- MMP in a science related subject. Refer to Admissions for all.
      International Baccalaureate: 24 points to include a Higher Level in Biology at 3, and if no 2nd related Science subject refer to Admissions.
    TEXT

    result = LowestTariffReference.sanitize_entry_requirements(input)

    assert_match(/A minimum of 2 A Levels, including:/, result)
    assert_match(/grade D in Biology\/Human Biology/, result)
    assert_match(/grade D in a second related Science subject/, result)
    refute_match(/Higher Level in Biology at 3, and\./, result)
  end

  test "sanitize_entry_requirements treats ucas points include-grade lines as a-level subject requirements" do
    input = "72 UCAS points to include Grade C in Chemistry. If Grade D refer to Admissions."

    result = LowestTariffReference.sanitize_entry_requirements(input)

    assert_match(/Subject-specific A-level requirement:/, result)
  end

  test "all_courses normalizes every unique course code in the source rows" do
    raw_rows = [
      {
        "courseInfo" => {
          "Course Code" => "X100",
          "COURSE NAME" => "Course One",
          "Course open?" => "YES",
          "Verbal offer?" => "YES",
          "Which script?" => "GREEN",
          "GCSE requirements" => "N/A",
          "Entry requirements 2025" => "A Level: 64 points"
        }
      },
      {
        "courseInfo" => {
          "Course Code" => "Y200",
          "COURSE NAME" => "Course Two",
          "Course open?" => "YES",
          "Verbal offer?" => "NO",
          "Which script?" => "Refer to admissions",
          "GCSE requirements" => "N/A",
          "Entry requirements 2025" => "TRANSFER THROUGH TO ADMISSIONS"
        }
      }
    ]

    result = LowestTariffReference.all_courses!(raw_rows: raw_rows)

    assert_equal 2, result.length
    assert_equal %w[X100 Y200], result.map { |course| course[:code] }
  end

  test "normalise applies cross-sell override for B784" do
    raw_row = {
      "courseInfo" => {
        "Course Code" => "B784",
        "COURSE NAME" => "BSc (Hons) Paramedic Science",
        "Course open?" => "NO",
        "Verbal offer?" => "NO",
        "Which script?" => "REFER",
        "GCSE requirements" => "N/A",
        "Entry requirements 2025" => "A Levels: 120 points",
        "Cross sell option 1" => "BSc (Hons) Nursing (Adult Health)",
        "Cross sell option 2" => "BSc (Hons) Nursing (Mental Health)",
        "Cross sell option 3" => "BSc (Hons) Psychology"
      }
    }

    result = LowestTariffReference.normalise(raw_row)

    assert_equal ["BSc (Hons) Medical Sciences"], result[:cross_sell_options]
  end
end
