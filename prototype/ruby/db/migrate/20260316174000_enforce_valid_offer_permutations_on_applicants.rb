class EnforceValidOfferPermutationsOnApplicants < ActiveRecord::Migration[8.1]
  class MigrationApplicant < ActiveRecord::Base
    self.table_name = "applicants"
  end

  FIRM_STATUSES = %w[U/F C/F].freeze
  INSURANCE_STATUSES = %w[U/I C/I].freeze

  def up
    normalize_existing_permutations!

    add_index :applicants,
              [:person_uid, :intake_year],
              unique: true,
              where: "dom_offer_made = 1 OR vom_offer_made = 1",
              name: "index_applicants_unique_dom_vom_offer_per_person_intake"

    add_index :applicants,
              [:person_uid, :intake_year],
              unique: true,
              where: "current_status IN ('U/F', 'C/F')",
              name: "index_applicants_unique_firm_status_per_person_intake"

    add_index :applicants,
              [:person_uid, :intake_year],
              unique: true,
              where: "current_status IN ('U/I', 'C/I')",
              name: "index_applicants_unique_insurance_status_per_person_intake"
  end

  def down
    remove_index :applicants, name: "index_applicants_unique_insurance_status_per_person_intake"
    remove_index :applicants, name: "index_applicants_unique_firm_status_per_person_intake"
    remove_index :applicants, name: "index_applicants_unique_dom_vom_offer_per_person_intake"
  end

  private

  def normalize_existing_permutations!
    grouped_keys = MigrationApplicant.distinct.pluck(:person_uid, :intake_year)

    grouped_keys.each do |person_uid, intake_year|
      scope = MigrationApplicant.where(person_uid: person_uid, intake_year: intake_year)
      normalize_dom_vom_flags!(scope)
      normalize_status_bucket!(scope, FIRM_STATUSES)
      normalize_status_bucket!(scope, INSURANCE_STATUSES)
    end
  end

  def normalize_dom_vom_flags!(scope)
    offered_rows = scope.where("dom_offer_made = 1 OR vom_offer_made = 1")
                        .order(updated_at: :desc, id: :desc)
                        .to_a
    return if offered_rows.empty?

    keeper = offered_rows.shift
    keeper.update_columns(vom_offer_made: false) if keeper.dom_offer_made && keeper.vom_offer_made

    offered_rows.each do |row|
      row.update_columns(dom_offer_made: false, vom_offer_made: false)
    end
  end

  def normalize_status_bucket!(scope, statuses)
    rows = scope.where(current_status: statuses).order(updated_at: :desc, id: :desc).to_a
    return if rows.size <= 1

    rows.drop(1).each do |row|
      row.update_columns(current_status: "_/_")
    end
  end
end
