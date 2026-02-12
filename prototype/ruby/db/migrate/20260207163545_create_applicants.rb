class CreateApplicants < ActiveRecord::Migration[8.1]
  def change
    create_table :applicants do |t|
      t.string :full_name
      t.string :email
      t.string :phone
      t.date :date_of_birth
      t.string :ucas_id, limit: 10
      t.string :student_id
      t.string :residency
      t.string :current_status
      t.string :prior_interest
      t.text :alert_reason
      t.string :source

      t.timestamps
    end

    add_index :applicants, :ucas_id
    add_index :applicants, :student_id
  end
end
