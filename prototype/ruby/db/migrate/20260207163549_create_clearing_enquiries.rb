class CreateClearingEnquiries < ActiveRecord::Migration[8.1]
  def change
    create_table :clearing_enquiries do |t|
      t.string :enquiry_id, null: false
      t.references :applicant, null: false, foreign_key: true
      t.references :course, null: false, foreign_key: true
      t.string :outcome
      t.integer :tariff_input
      t.boolean :email_sent, default: false

      t.timestamps
    end

    add_index :clearing_enquiries, :enquiry_id, unique: true
  end
end
