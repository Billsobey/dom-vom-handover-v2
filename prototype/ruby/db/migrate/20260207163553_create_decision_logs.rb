class CreateDecisionLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :decision_logs do |t|
      t.references :applicant, null: true, foreign_key: true
      t.references :course, null: false, foreign_key: true
      t.integer :tariff_input
      t.string :decision_outcome
      t.text :reason

      t.timestamps
    end
  end
end
