class AddDomVomMutualExclusivityCheckToApplicants < ActiveRecord::Migration[8.1]
  def up
    add_check_constraint :applicants,
                         "NOT (dom_offer_made = 1 AND vom_offer_made = 1)",
                         name: "chk_applicants_dom_vom_mutually_exclusive"
  end

  def down
    remove_check_constraint :applicants, name: "chk_applicants_dom_vom_mutually_exclusive"
  end
end
