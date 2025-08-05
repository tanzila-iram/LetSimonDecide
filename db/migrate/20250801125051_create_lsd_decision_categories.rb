class CreateLsdDecisionCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :lsd_decision_categories do |t|
      t.string :key
      t.string :en_US
      t.string :es_MX

      t.timestamps
    end
  end
end
