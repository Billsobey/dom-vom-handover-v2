class CreateCourses < ActiveRecord::Migration[8.1]
  def change
    create_table :courses do |t|
      t.string :code, null: false
      t.string :name
      t.boolean :open, default: true
      t.boolean :verbal_offer_allowed
      t.string :script_type
      t.string :route_type
      t.text :gcse_requirements
      t.integer :tariff_points
      t.text :entry_requirements
      t.boolean :is_foundation, default: false
      t.json :cross_sell_options, default: []
      t.boolean :deferrals_accepted, default: true
      t.boolean :academic_call_required, default: false

      t.timestamps
    end

    add_index :courses, :code, unique: true
  end
end
