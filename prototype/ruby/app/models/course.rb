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
end
