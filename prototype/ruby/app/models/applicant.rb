require "digest"

class Applicant < ApplicationRecord
  FIRM_STATUSES = %w[U/F C/F].freeze
  INSURANCE_STATUSES = %w[U/I C/I].freeze
  ALLOWED_DUAL_STATUS_COMBINATIONS = [
    %w[C/F C/I],
    %w[C/F U/I],
    %w[U/F C/I],
    %w[U/F U/I]
  ].map(&:sort).freeze

  # Enums
  enum :residency, { UK: "UK", INTL: "INTL" }, validate: true

  before_validation :ensure_person_uid
  before_validation :ensure_intake_year

  # Associations
  has_many :clearing_enquiries, dependent: :restrict_with_exception
  has_many :decision_logs, dependent: :nullify

  # Validations
  validates :full_name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :ucas_id, length: { maximum: 10 }, allow_blank: true
  validates :person_uid, presence: true
  validates :intake_year, presence: true
  validate :single_offer_state_per_person_and_intake
  validate :single_account_identifier_consistency_per_person_and_intake
  validate :valid_application_count_and_status_permutations

  scope :for_intake_year, ->(year) { where(intake_year: year) }

  def dom_vom_offered?
    dom_offer_made || vom_offer_made
  end

  private

  def single_offer_state_per_person_and_intake
    return if person_uid.blank? || intake_year.blank?

    if dom_offer_made && vom_offer_made
      errors.add(:base, "An application cannot be marked as both DOM and VOM offered.")
    end

    peer_scope = Applicant.where(person_uid: person_uid, intake_year: intake_year)
    peer_scope = peer_scope.where.not(id: id) if persisted?

    if dom_vom_offered? && peer_scope.where("dom_offer_made = 1 OR vom_offer_made = 1").exists?
      errors.add(:base, "Only one DOM/VOM offered application is allowed per person in an intake year.")
    end

    if FIRM_STATUSES.include?(current_status) && peer_scope.where(current_status: FIRM_STATUSES).exists?
      errors.add(:base, "Only one firm application status is allowed per person in an intake year.")
    end

    if INSURANCE_STATUSES.include?(current_status) && peer_scope.where(current_status: INSURANCE_STATUSES).exists?
      errors.add(:base, "Only one insurance application status is allowed per person in an intake year.")
    end
  end

  def single_account_identifier_consistency_per_person_and_intake
    rows = intake_peer_rows_including_self
    return if rows.size <= 1

    ensure_consistent_identifier!(rows, :student_id, "Student Reference Number")
    ensure_consistent_identifier!(rows, :ucas_id, "UCAS Personal ID")
  end

  def valid_application_count_and_status_permutations
    rows = intake_peer_rows_including_self
    return if rows.empty?

    if rows.size > 2
      errors.add(:base, "No more than two applications are allowed per person in an intake year.")
      return
    end

    return unless rows.size == 2

    statuses = rows.map { |row| row.current_status.to_s }.sort
    unless ALLOWED_DUAL_STATUS_COMBINATIONS.include?(statuses)
      errors.add(:base, "When two applications exist, statuses must be one of: C/F + C/I, C/F + U/I, U/F + C/I, or U/F + U/I.")
    end
  end

  def intake_peer_rows_including_self
    return [] if person_uid.blank? || intake_year.blank?

    peer_scope = Applicant.where(person_uid: person_uid, intake_year: intake_year)
    peer_scope = peer_scope.where.not(id: id) if persisted?
    [self, *peer_scope.to_a]
  end

  def ensure_consistent_identifier!(rows, field, label)
    raw_values = rows.map { |row| row.public_send(field).to_s.strip.presence }
    distinct_values = raw_values.compact.uniq

    if raw_values.any?(&:blank?)
      errors.add(:base, "All applications for a person in the same intake year must include the same #{label}.")
      return
    end

    return if distinct_values.size <= 1

    errors.add(:base, "All applications for a person in the same intake year must share one #{label}.")
  end

  def ensure_person_uid
    return if person_uid.present?

    self.person_uid =
      student_id.presence ||
      ucas_id.presence ||
      email.to_s.downcase.presence ||
      "person-#{Digest::SHA256.hexdigest([full_name, date_of_birth, residency].join("|"))[0, 12]}"
  end

  def ensure_intake_year
    self.intake_year ||= Time.current.year
  end
end
