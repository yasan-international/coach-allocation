class AddDayToCoachAllocations < ActiveRecord::Migration[6.1]
  def change
    add_column :coach_allocations, :day, :date

    reversible do |dir|
      dir.up do
        execute "UPDATE coach_allocations SET day = DATE(start_time) WHERE day IS NULL"
      end
    end

    change_column_null :coach_allocations, :day, false
    add_index :coach_allocations, [:coach_id, :day, :status], name: "idx_coach_allocations_day_status"
  end
end
