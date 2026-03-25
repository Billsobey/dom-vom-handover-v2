# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_16_182000) do
  create_table "applicants", force: :cascade do |t|
    t.text "alert_reason"
    t.string "clearing_course_code"
    t.boolean "clearing_gcse_requirements_met"
    t.string "clearing_level"
    t.boolean "clearing_other_requirements_met"
    t.integer "clearing_tariff_points"
    t.datetime "created_at", null: false
    t.string "current_status"
    t.date "date_of_birth"
    t.boolean "dom_offer_made", default: false, null: false
    t.string "email"
    t.string "full_name"
    t.integer "intake_year", null: false
    t.string "person_uid", null: false
    t.string "phone"
    t.string "prior_interest"
    t.string "residency"
    t.string "source"
    t.string "student_id"
    t.string "ucas_id", limit: 10
    t.datetime "updated_at", null: false
    t.boolean "vom_offer_made", default: false, null: false
    t.index ["intake_year"], name: "index_applicants_on_intake_year"
    t.index ["person_uid", "intake_year"], name: "index_applicants_on_person_uid_and_intake_year"
    t.index ["person_uid", "intake_year"], name: "index_applicants_unique_dom_vom_offer_per_person_intake", unique: true, where: "dom_offer_made = 1 OR vom_offer_made = 1"
    t.index ["person_uid", "intake_year"], name: "index_applicants_unique_firm_status_per_person_intake", unique: true, where: "current_status IN ('U/F', 'C/F')"
    t.index ["person_uid", "intake_year"], name: "index_applicants_unique_insurance_status_per_person_intake", unique: true, where: "current_status IN ('U/I', 'C/I')"
    t.index ["person_uid"], name: "index_applicants_on_person_uid"
    t.index ["student_id"], name: "index_applicants_on_student_id"
    t.index ["ucas_id"], name: "index_applicants_on_ucas_id"
    t.check_constraint "NOT (dom_offer_made = 1 AND vom_offer_made = 1)", name: "chk_applicants_dom_vom_mutually_exclusive"
  end

  create_table "clearing_enquiries", force: :cascade do |t|
    t.integer "applicant_id", null: false
    t.integer "course_id", null: false
    t.datetime "created_at", null: false
    t.boolean "email_sent", default: false
    t.string "enquiry_id", null: false
    t.string "outcome"
    t.integer "tariff_input"
    t.datetime "updated_at", null: false
    t.index ["applicant_id"], name: "index_clearing_enquiries_on_applicant_id"
    t.index ["course_id"], name: "index_clearing_enquiries_on_course_id"
    t.index ["enquiry_id"], name: "index_clearing_enquiries_on_enquiry_id", unique: true
  end

  create_table "courses", force: :cascade do |t|
    t.boolean "academic_call_required", default: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.json "cross_sell_options", default: []
    t.boolean "deferrals_accepted", default: true
    t.text "entry_requirements"
    t.text "gcse_requirements"
    t.boolean "is_foundation", default: false
    t.string "name"
    t.boolean "open", default: true
    t.string "route_type"
    t.string "script_type"
    t.integer "tariff_points"
    t.datetime "updated_at", null: false
    t.boolean "verbal_offer_allowed"
    t.index ["code"], name: "index_courses_on_code", unique: true
  end

  create_table "decision_logs", force: :cascade do |t|
    t.integer "applicant_id"
    t.integer "course_id", null: false
    t.datetime "created_at", null: false
    t.string "decision_outcome"
    t.text "reason"
    t.integer "tariff_input"
    t.datetime "updated_at", null: false
    t.index ["applicant_id"], name: "index_decision_logs_on_applicant_id"
    t.index ["course_id"], name: "index_decision_logs_on_course_id"
  end

  add_foreign_key "clearing_enquiries", "applicants"
  add_foreign_key "clearing_enquiries", "courses"
  add_foreign_key "decision_logs", "applicants"
  add_foreign_key "decision_logs", "courses"
end
