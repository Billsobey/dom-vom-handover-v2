class ClearingEnquiry < ApplicationRecord
  belongs_to :applicant
  belongs_to :course

  # Validations
  validates :enquiry_id, presence: true, uniqueness: true
  validates :applicant, presence: true
  validates :course, presence: true
end
