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

ActiveRecord::Schema.define(version: 2026_05_14_140200) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "coach_allocations", force: :cascade do |t|
    t.bigint "coach_id", null: false
    t.bigint "student_id", null: false
    t.datetime "start_time", null: false
    t.datetime "end_time", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.date "day", null: false
    t.index ["coach_id", "day", "status"], name: "idx_coach_allocations_day_status"
    t.index ["coach_id", "start_time", "end_time"], name: "idx_coach_allocations_availability"
    t.index ["coach_id"], name: "index_coach_allocations_on_coach_id"
    t.index ["status"], name: "index_coach_allocations_on_status"
    t.index ["student_id"], name: "index_coach_allocations_on_student_id"
  end

  create_table "coaches", force: :cascade do |t|
    t.string "name", null: false
    t.bigint "zone_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["zone_id"], name: "index_coaches_on_zone_id"
  end

  create_table "students", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "latitude", precision: 10, scale: 6, null: false
    t.decimal "longitude", precision: 10, scale: 6, null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "zones", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "min_latitude", precision: 10, scale: 6, null: false
    t.decimal "max_latitude", precision: 10, scale: 6, null: false
    t.decimal "min_longitude", precision: 10, scale: 6, null: false
    t.decimal "max_longitude", precision: 10, scale: 6, null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["name"], name: "index_zones_on_name", unique: true
  end

  add_foreign_key "coach_allocations", "coaches"
  add_foreign_key "coach_allocations", "students"
  add_foreign_key "coaches", "zones"
end
