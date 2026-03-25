class Course < ApplicationRecord
  # Enums
  enum :script_type, { GREEN: "GREEN", RED: "RED", BLUE: "BLUE", REFER: "REFER" }, validate: true, prefix: :script
  enum :route_type, { VERBAL_OFFER: "VERBAL_OFFER", INTERVIEW: "INTERVIEW", PORTFOLIO: "PORTFOLIO", REFER: "REFER" }, validate: true, prefix: :route

  # Associations
  has_many :clearing_enquiries, dependent: :restrict_with_exception
  has_many :decision_logs, dependent: :restrict_with_exception

  # Validations
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true

  def normalized_other_entry_requirements
    self.class.normalize_other_entry_requirements(entry_requirements)
  end

  def parsed_other_entry_requirements
    lines = normalized_other_entry_requirements
    return { intro: nil, items: [] } if lines.empty?

    if lines.length == 1 && lines.first.include?(":")
      intro, remainder = lines.first.split(":", 2).map(&:strip)
      options = remainder.to_s.split(/\s*,\s*/).map(&:strip).reject(&:blank?)
      return { intro: "#{intro}:", items: options } if options.length > 1
    end

    {
      intro: nil,
      items: lines.map { |line| line.sub(/\A[-*•]\s*/, "") }
    }
  end

  def parsed_gcse_requirements
    return [] if gcse_requirements.blank?

    gcse_requirements.to_s
                     .gsub(/\r\n?/, "\n")
                     .split("\n")
                     .flat_map { |line| line.split(/(?<=[.!?])\s+/) }
                     .map { |line| line.to_s.strip }
                     .reject(&:blank?)
                     .map { |line| line.sub(/\AGCSE\s+/i, "") }
  end

  def confirmable_requirements_present?
    gcse_requirements.present? || normalized_other_entry_requirements.present?
  end

  def self.normalize_other_entry_requirements(raw)
    return [] if raw.blank?

    segments = raw.to_s
                  .gsub(/\r\n?/, "\n")
                  .split("\n")
                  .flat_map { |line| line.split(/;\s*/) }
                  .map(&:strip)
                  .reject(&:blank?)

    segments = segments.first.split(/(?<=[.!?])\s+/).map(&:strip).reject(&:blank?) if segments.length == 1

    segments.reject do |segment|
      has_tariff_language = segment.match?(/\b(ucas|tariff|typical offer|points?|a[\s-]?levels?|btec|international bacc(?:alaureate)?|ib\b|t[\s-]?levels?)\b/i)
      has_subject_grade_requirement =
        segment.match?(/\b(subject-specific requirement|subject-specific a-level requirement|include|including|must include|grade\s+[A-E0-9])\b/i) ||
        segment.match?(/\b(?:grade\s+)?[A-E0-9]\s+in\b/i)

      (has_tariff_language && !has_subject_grade_requirement) ||
        segment.match?(/\b(non-standard|international)\s+qualifications?.*considered\s+individually\b/i) ||
        segment.match?(/\breviewed\s+directly\s+by\s+admissions\b/i)
    end
  end
end
