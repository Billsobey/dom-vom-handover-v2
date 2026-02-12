class DecisionLog < ApplicationRecord
  belongs_to :applicant, optional: true
  belongs_to :course

  # Validations
  validates :course, presence: true
  validates :decision_outcome, presence: true
end
