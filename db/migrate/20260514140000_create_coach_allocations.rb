class CreateCoachAllocations < ActiveRecord::Migration[6.1]
  def change
    create_table :coach_allocations do |t|
      t.references :coach, null: false, foreign_key: true
      t.references :student, null: false, foreign_key: true
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false
      t.string :status, null: false, default: "pending"

      t.timestamps
    end

    add_index :coach_allocations, [:coach_id, :start_time, :end_time], name: "idx_coach_allocations_availability"
    add_index :coach_allocations, :status
  end
end
