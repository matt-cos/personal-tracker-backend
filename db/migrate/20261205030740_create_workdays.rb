class CreateWorkdays < ActiveRecord::Migration[8.1]
  def change
    create_table :workdays do |t|
      t.date :date
      t.integer :rating
      t.text :note

      t.timestamps
    end
  end
end
