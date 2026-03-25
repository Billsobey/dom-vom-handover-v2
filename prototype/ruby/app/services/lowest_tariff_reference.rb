# frozen_string_literal: true

require "json"

module LowestTariffReference
  SAMPLE_COURSE_CODES = %w[
    V100
    C800
    C818
    B741
    N104
    G407
    B190
    B900
    W100
    N420
    L301
    I101
    B761
    B784
  ].freeze

  # Verified against plymouth.ac.uk course naming (March 2026).
  COURSE_NAME_OVERRIDES = {
    "V100" => "BA (Hons) History",
    "C800" => "BSc (Hons) Psychology",
    "C818" => "BSc (Hons) Psychology with Integrated Foundation Year",
    "B741" => "BSc (Hons) Nursing (Adult Health)",
    "N104" => "BA (Hons) Business",
    "G407" => "BSc (Hons) Computer Science",
    "B190" => "BSc (Hons) Medical Sciences",
    "B900" => "BSc (Hons) Biomedical Science",
    "W100" => "BA (Hons) Fine Art",
    "N420" => "BA (Hons) Accounting and Finance",
    "L301" => "BSc (Hons) Sociology with Foundation",
    "I101" => "BSc (Hons) Computer Science with Foundation Year",
    "B761" => "BSc (Hons) Nursing (Mental Health)",
    "B784" => "BSc (Hons) Paramedic Science"
  }.freeze

  CROSS_SELL_OVERRIDES = {
    # Keep B784 away from actively tested B741 while preserving the no-vacancies route.
    "B784" => ["BSc (Hons) Medical Sciences"]
  }.freeze

  GCSE_STRIP_PATTERNS = [
    /If\s+grade\s+D\/3\s+refer\s+to\s+Academic\.?/i,
    /If\s+already\s+achieved\s+GCSE\s+Maths\s+grade\s+D\s+or\s+E.*?refer\s+to\s+Admissions\.?/i,
    /\(unless\s+the\s+academic\s+has\s+stated\s+otherwise\s+due\s+to\s+particular\s+subject\s+grades\)/i
  ].freeze

  GCSE_NORMALISATIONS = {
    /Grade\s*C\/4/i => "grade 4/C",
    /Grade\s*D\/3/i => "grade 3/D",
    /\bMaths\b/i => "Mathematics",
    /English\s+Lang\s+or\s+Lit/i => "English Language or English Literature"
  }.freeze

  ENTRY_REPLACEMENTS = {
    /TRANSFER\s+THROUGH\s+TO\s+ADMISSIONS/i => "Applications for this course are reviewed directly by Admissions.",
    /TRANSFER\s+THROUGH\s+TO\s+ADMISSIONS\s+AS\s+A\s+FINAL\s+YEAR\s+TOP\s+UP\s+COURSE/i => "Applications for this final-year top-up route are reviewed directly by Admissions.",
    /REFER\s+ALL\s+THROUGH\s+TO\s+ADMISSIONS\s+AS\s+A\s+POSTGRADUATE\s+HEALTH\s+COURSE/i => "This route is reviewed directly by Admissions as a postgraduate health course.",
    /If\s+International\s+Certificate\s+please\s+refer\s+to\s+Admissions\.?/i => "International qualifications are considered individually.",
    /if\s+achieved\s+the\s+certificate\s+refer\s+to\s+Admissions\.?/i => "International qualifications are considered individually.",
    /Refer\s+nonstandard\s+qualifications\s+including\s+international\s+to\s+Admissions.*$/i => "Non-standard and international qualifications are considered individually.",
    /but\s+make\s+sure\s+you\s+update\s+the\s+Clearing\s+Enquiry\s+first\.?/i => "",
    /but\s+update\s+the\s+Clearing\s+Enquiry\s+first\s+with\s+the\s+qualifications\.?/i => "",
    /in\s+this\s+case,\s*refer\s+to\s+Admissions\.?/i => "",
    /Refer\s+to\s+Admissions\s+for\s+all\.?/i => "",
    /Refer\s+all\s+to\s+admissions\.?/i => ""
  }.freeze

  ADDITIONAL_REQUIREMENT_RULES = [
    [/portfolio/i, "Portfolio required."],
    [/audition/i, "Audition required."],
    [/\binterview\b/i, "Interview required."],
    [/\bdbs\b|\bpolice\s*check\b|disclosure\s+and\s+barring/i, "DBS check required."],
    [/occupational\s+health/i, "Occupational Health clearance required."],
    [/self[\s-]?declaration|disqualification\s+dec|overseas/i, "Professional suitability declarations required."],
    [/proof\s+of\s+qualification\s+for\s+gcse/i, "Evidence of GCSE qualifications required."]
  ].freeze

  MAX_ADDITIONAL_REQUIREMENTS = 4
  MAX_REQUIREMENT_LENGTH = 120

  module_function

  def source_paths
    [
      Rails.root.join("..", "..", "docs", "reference-imports", "Lowest_Tariff_Link.json").expand_path,
      Rails.root.join("..", "docs", "reference-imports", "Lowest_Tariff_Link.json").expand_path,
      Rails.root.join("..", "Projects", "dom-vom-handover", "docs", "reference-imports", "Lowest_Tariff_Link.json").expand_path,
      Rails.root.join("..", "Projects", "Digital Offer Making", "prototypes", "app", "src", "data", "Lowest_Tariff_Link.json").expand_path
    ]
  end

  def source_path
    source_paths.find { |path| File.exist?(path) } || source_paths.first
  end

  def load_raw_rows(path: source_path)
    JSON.parse(File.read(path))
  end

  def sample_courses!(raw_rows: load_raw_rows, codes: SAMPLE_COURSE_CODES)
    grouped_rows = raw_rows.group_by { |row| row.dig("courseInfo", "Course Code").to_s.upcase }
    missing_codes = codes.reject { |code| grouped_rows.key?(code) }
    raise "Missing reference rows for seed courses: #{missing_codes.join(', ')}" if missing_codes.any?

    codes.map do |code|
      normalise(select_preferred_row(grouped_rows.fetch(code)))
    end
  end

  def all_courses!(raw_rows: load_raw_rows)
    grouped_rows = raw_rows.group_by { |row| row.dig("courseInfo", "Course Code").to_s.upcase }

    grouped_rows.keys.sort.filter_map do |code|
      row = select_preferred_row(grouped_rows.fetch(code))
      normalise(row)
    end
  end

  def normalise(raw)
    info = raw.fetch("courseInfo")
    name = info["COURSE NAME"].to_s
    code = info["Course Code"].to_s.upcase

    cross_sell_options = [
      info["Cross sell option 1"],
      info["Cross sell option 2"],
      info["Cross sell option 3"]
    ].map { |value| value.to_s.strip }
     .reject { |value| value.blank? || value.upcase == "NA" }

    cross_sell_options = CROSS_SELL_OVERRIDES.fetch(code, cross_sell_options)

    script_type = normalise_script_type(info["Which script?"])
    route_type =
      case script_type
      when "GREEN" then "VERBAL_OFFER"
      when "BLUE" then "PORTFOLIO"
      when "RED" then "INTERVIEW"
      else "REFER"
      end

    {
      code: code,
      name: COURSE_NAME_OVERRIDES.fetch(code, name),
      open: info["Course open?"].to_s.strip.upcase == "YES",
      verbal_offer_allowed: info["Verbal offer?"].to_s.strip.upcase == "YES",
      script_type: script_type,
      route_type: route_type,
      gcse_requirements: sanitize_gcse_requirements(info["GCSE requirements"]),
      tariff_points: parse_tariff(info["Entry requirements 2025"]),
      entry_requirements: sanitize_entry_requirements(info["Entry requirements 2025"]),
      is_foundation: foundation_course?(name),
      cross_sell_options: cross_sell_options,
      deferrals_accepted: info["Deferrals for 2026 accepted?"].to_s.strip.upcase == "YES",
      academic_call_required: info["Academic to speak to all students that meet"].to_s.upcase.include?("YES")
    }
  rescue KeyError
    nil
  end

  def parse_tariff(entry_requirements)
    return nil if entry_requirements.blank?

    # Accept both "A Levels: 104 points" and "A Level: 72 UCAS points"
    match = entry_requirements.match(/A[\s-]?Levels?:\s*(\d+)\s*(?:UCAS\s+)?points?/i)
    return match[1].to_i if match

    nil
  end

  def sanitize_gcse_requirements(raw)
    text = normalize_whitespace(raw)
    return nil if text.blank? || text.upcase == "N/A"

    GCSE_STRIP_PATTERNS.each { |pattern| text = text.gsub(pattern, "") }
    GCSE_NORMALISATIONS.each { |pattern, replacement| text = text.gsub(pattern, replacement) }

    cleaned = tidy_text(text)
    return nil if cleaned.blank?

    cleaned = "GCSE #{cleaned.sub(/\AGrade/i, 'grade')}" unless cleaned.match?(/\AGCSE\b/i)
    cleaned = cleaned.gsub(/\s+/, " ").strip
    cleaned.end_with?(".") ? cleaned : "#{cleaned}."
  end

  def sanitize_entry_requirements(raw)
    text = normalize_whitespace(raw)
    return nil if text.blank? || text.upcase == "N/A"

    ENTRY_REPLACEMENTS.each { |pattern, replacement| text = text.gsub(pattern, replacement) }
    text = strip_internal_referral_text(text)

    additional_requirements = extract_additional_requirements(text)
    return nil if additional_requirements.empty?

    tidy_text(additional_requirements.join("\n"))
  end

  def normalise_script_type(raw_script_type)
    token = raw_script_type.to_s.strip.upcase
    return "GREEN" if token.start_with?("GREEN")
    return "BLUE" if token.start_with?("BLUE")
    return "RED" if token.start_with?("RED")

    "REFER"
  end

  def foundation_course?(course_name)
    return false if course_name.blank?

    course_name.match?(/foundation\s*year/i) || course_name.match?(/with\s*(integrated\s+)?foundation/i)
  end

  def select_preferred_row(rows)
    rows.find { |row| row.dig("courseInfo", "COURSE NAME").to_s.upcase.include?("PLYMOUTH CAMPUS") } || rows.first
  end

  def normalize_whitespace(raw)
    raw.to_s
       .gsub(/\r\n?/, "\n")
       .gsub(/[ \t]+/, " ")
       .gsub(/\n{3,}/, "\n\n")
       .strip
  end

  def tidy_text(text)
    cleaned_lines = text.to_s.split("\n").map do |line|
      line.gsub(/\s+([,.;:])/, '\1').strip
    end.reject(&:blank?)

    return nil if cleaned_lines.empty?

    cleaned = cleaned_lines.join("\n")
    cleaned.gsub!(/ \./, ".")
    cleaned.gsub!(/\.\./, ".")
    cleaned = dedupe_sentences(cleaned).strip
    cleaned.presence
  end

  def dedupe_sentences(text)
    sentences = text.split(/(?<=[.!?])\s+/)
    return text if sentences.length < 2

    seen = {}
    unique = sentences.each_with_object([]) do |sentence, acc|
      key = sentence.downcase.strip
      next if key.blank? || seen[key]

      seen[key] = true
      acc << sentence
    end

    unique.join(" ")
  end

  def strip_internal_referral_text(text)
    cleaned = text.to_s.dup

    # Remove operational "refer to Admissions/update enquiry" guidance that is internal-only.
    cleaned.gsub!(/\bIf\b[^.\n]*\brefer\s+to\s+Admissions\.?/i, "")
    cleaned.gsub!(/\bRefer\b[^.\n]*\bAdmissions\.?/i, "")
    cleaned.gsub!(/\bupdate\s+the\s+Clearing\s+Enquiry[^.\n]*\.?/i, "")

    cleaned
  end

  def extract_additional_requirements(text)
    requirements = []
    normalized_text = normalize_whitespace(text)

    ADDITIONAL_REQUIREMENT_RULES.each do |pattern, statement|
      requirements << statement if normalized_text.match?(pattern)
    end

    normalized_text.each_line do |line|
      requirement = extract_subject_requirement_from_line(line)
      requirements << requirement if requirement.present?
    end

    if (practice_hours = normalized_text.match(/\b(\d{3,4})\s*practice\s*hours\b/i))
      requirements << "Minimum #{practice_hours[1]} practice hours in a clinical setting required."
    end

    if (degree_req = normalized_text.match(/\bBachelor\s+degree\s+at\s+(2:[12])\s+in\s+any\s+subject\b/i))
      requirements << "Degree route accepted with a minimum #{degree_req[1]} honours classification in any subject."
    end

    if normalized_text.match?(/do\s+not\s+accept\s+btecs?.*a\s*level\s+maths/i)
      requirements << "BTEC-only entry is not accepted; A-level Mathematics is required."
    end

    requirements.map! { |item| tidy_text(item.to_s) }
    requirements.compact!
    requirements.reject!(&:blank?)
    dedupe_list(requirements)
      .map { |item| concise_requirement_sentence(item) }
      .reject(&:blank?)
      .first(MAX_ADDITIONAL_REQUIREMENTS)
  end

  def extract_subject_requirement_from_line(line)
    text = line.to_s.strip
    return nil if text.blank?
    return nil if text.match?(/\bInternational\s+Baccalaureate\b/i)

    a_level_requirement = extract_a_level_subject_requirements(text)
    return a_level_requirement if a_level_requirement.present?

    return extract_plus_clause(text) if text.match?(/,\s*plus\s+/i)
    return nil unless text.match?(/\b(include|including|must include)\b/i)

    subject_clause = text.split(/\b(?:to\s+include|including|must\s+include)\b/i, 2).last.to_s
    return nil if subject_clause.blank?

    subject_clause = subject_clause.sub(/\b(if|refer)\b.*$/i, "")
    subject_clause = subject_clause.gsub(/\([^)]*\)/, "")
    subject_clause = subject_clause.delete("()")
    subject_clause = subject_clause.gsub(/\b2nd\b/i, "second")
    subject_clause = subject_clause.gsub(/\bA[\s-]?Levels?\b/i, "A-level")
    subject_clause = subject_clause.gsub(/\bBTECs?\b/i, "BTEC")
    subject_clause = subject_clause.gsub(/\s+/, " ").strip
    subject_clause = subject_clause.sub(/\A[:\-]\s*/, "")
    subject_clause = subject_clause.gsub(/\A(a|an)\s+/i, "")
    subject_clause = subject_clause.sub(/,\s*and\s*\z/i, "")
    subject_clause = subject_clause.sub(/\band\s*\z/i, "")
    subject_clause = subject_clause.gsub(/[.,;:\s]+\z/, "")
    return nil if subject_clause.blank?

    if subject_clause.match?(/\b(grade|subject|biology|chemistry|physics|mathematics|maths|science|english|social science)\b/i)
      concise_clause = concise_subject_clause(subject_clause)
      explicit_a_level = text.match?(/\bA\s*-?\s*Levels?\b|\bA\s*-?\s*Level\b/i)
      implicit_a_level_points = text.match?(/\bUCAS\s+points?\b/i) &&
                                !text.match?(/\b(BTEC|International\s+Baccalaureate|IB|T\s*-?\s*Levels?)\b/i)
      label = (explicit_a_level || implicit_a_level_points) ? "Subject-specific A-level requirement" : "Subject-specific requirement"
      "#{label}: #{concise_clause}."
    end
  end

  def extract_a_level_subject_requirements(text)
    normalized = text.to_s.gsub(/\b2nd\b/i, "second").gsub(/\s+/, " ").strip
    match = normalized.match(
      /minimum\s+of\s+(\d+)\s+A\s*Levels?.*?to\s+include\s+grade\s+([A-E0-9])\s+in\s+((?:a|an)\s+[^.,;]+?|[^.,;]+?)\s+and\s+(?:a\s+)?([A-E0-9])\s+in\s+((?:a|an)\s+[^.,;]+?|[^.,;]+?)(?:[.,;]|$)/i
    )
    return nil unless match

    level_count = match[1]
    first_grade = match[2].upcase
    first_subject = normalize_requirement_phrase(match[3])
    second_grade = match[4].upcase
    second_subject = normalize_requirement_phrase(match[5])

    "A minimum of #{level_count} A Levels, including: grade #{first_grade} in #{first_subject}, grade #{second_grade} in #{second_subject}."
  end

  def extract_plus_clause(text)
    clause = text.split(/,\s*plus\s+/i, 2).last.to_s
    return nil if clause.blank?

    clause = clause.sub(/\b(if|refer)\b.*$/i, "")
    clause = clause.gsub(/\s+/, " ").strip
    clause = clause.gsub(/[.,;:\s]+\z/, "")
    return nil if clause.blank?

    "Additional requirement: #{clause}."
  end

  def dedupe_list(items)
    seen = {}
    items.each_with_object([]) do |item, acc|
      key = item.downcase.strip
      next if key.blank? || seen[key]

      seen[key] = true
      acc << item
    end
  end

  def concise_subject_clause(clause)
    text = clause.to_s.strip
    return text if text.length <= MAX_REQUIREMENT_LENGTH && text.count(",") < 6

    grade = text[/grade\s+[A-E0-9]/i]
    if text.match?(/relevant\s+subject|science|second\s+subject/i)
      concise = [grade, "in relevant subject(s)"].compact.join(" ").strip
      return concise.presence || "in relevant subject(s)"
    end

    prefix = text.split(":", 2).first.to_s.strip
    return prefix if prefix.present? && prefix.length <= MAX_REQUIREMENT_LENGTH

    text[0...MAX_REQUIREMENT_LENGTH].sub(/\s+\S*\z/, "").strip
  end

  def normalize_requirement_phrase(text)
    phrase = text.to_s.strip
    phrase = phrase.gsub(/\b2nd\b/i, "second")
    phrase = phrase.gsub(/\s+/, " ")
    phrase = phrase.gsub(/[.,;:\s]+\z/, "")
    phrase
  end

  def concise_requirement_sentence(text)
    sentence = text.to_s.gsub(/\s+/, " ").strip
    sentence = sentence.sub(/[.,;:\s]+\z/, "")
    return nil if sentence.blank?

    return "#{sentence}." if sentence.length <= MAX_REQUIREMENT_LENGTH

    trimmed = sentence[0...MAX_REQUIREMENT_LENGTH].sub(/\s+\S*\z/, "").strip
    "#{trimmed}."
  end
end
