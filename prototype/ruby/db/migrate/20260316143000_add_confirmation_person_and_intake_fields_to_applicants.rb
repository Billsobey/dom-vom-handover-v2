class AddConfirmationPersonAndIntakeFieldsToApplicants < ActiveRecord::Migration[8.1]
  class MigrationApplicant < ActiveRecord::Base
    self.table_name = "applicants"
  end

  def up
    add_column :applicants, :person_uid, :string
    add_column :applicants, :intake_year, :integer
    add_column :applicants, :dom_offer_made, :boolean, default: false, null: false
    add_column :applicants, :vom_offer_made, :boolean, default: false, null: false

    MigrationApplicant.reset_column_information

    MigrationApplicant.find_each do |applicant|
      person_uid =
        applicant.student_id.presence ||
        applicant.ucas_id.presence ||
        applicant.email.to_s.downcase.presence ||
        "legacy-#{applicant.id}"

      applicant.update_columns(
        person_uid: person_uid,
        intake_year: applicant.intake_year || 2026
      )
    end

    change_column_null :applicants, :person_uid, false
    change_column_null :applicants, :intake_year, false

    add_index :applicants, :person_uid
    add_index :applicants, [:person_uid, :intake_year]
    add_index :applicants, :intake_year
  end

  def down
    remove_index :applicants, :intake_year
    remove_index :applicants, [:person_uid, :intake_year]
    remove_index :applicants, :person_uid

    remove_column :applicants, :vom_offer_made
    remove_column :applicants, :dom_offer_made
    remove_column :applicants, :intake_year
    remove_column :applicants, :person_uid
  end
end
