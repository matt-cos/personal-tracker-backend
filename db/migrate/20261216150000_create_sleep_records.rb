class CreateSleepRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :sleep_records do |t|
      t.date :date, null: false, index: { unique: true }
      t.integer :duration_seconds, null: false

      t.timestamps
    end
  end
end
