class AddClearingPrefillFieldsToApplicants < ActiveRecord::Migration[8.1]
  def change
    add_column :applicants, :clearing_level, :string
    add_column :applicants, :clearing_course_code, :string
    add_column :applicants, :clearing_tariff_points, :integer
    add_column :applicants, :clearing_gcse_requirements_met, :boolean
    add_column :applicants, :clearing_other_requirements_met, :boolean
  end
end
