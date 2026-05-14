class CreateZones < ActiveRecord::Migration[6.1]
  def change
    create_table :zones do |t|
      t.string :name, null: false
      t.decimal :min_latitude, precision: 10, scale: 6, null: false
      t.decimal :max_latitude, precision: 10, scale: 6, null: false
      t.decimal :min_longitude, precision: 10, scale: 6, null: false
      t.decimal :max_longitude, precision: 10, scale: 6, null: false

      t.timestamps
    end

    add_index :zones, :name, unique: true
  end
end
