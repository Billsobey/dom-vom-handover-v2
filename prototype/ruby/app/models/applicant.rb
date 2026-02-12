class Applicant < ApplicationRecord
  # Enums
  enum :residency, { UK: "UK", INTL: "INTL" }, validate: true

  # Associations
  has_many :clearing_enquiries, dependent: :restrict_with_exception
  has_many :decision_logs, dependent: :nullify

  # Validations
  validates :full_name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :ucas_id, length: { maximum: 10 }, allow_blank: true
end
