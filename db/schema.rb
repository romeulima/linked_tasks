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

ActiveRecord::Schema[8.1].define(version: 2026_06_11_140000) do
  create_table "connections", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "person_a_id", null: false
    t.integer "person_b_id", null: false
    t.datetime "updated_at", null: false
    t.index ["person_a_id", "person_b_id"], name: "index_connections_on_person_a_id_and_person_b_id", unique: true
    t.index ["person_a_id"], name: "index_connections_on_person_a_id"
    t.index ["person_b_id"], name: "index_connections_on_person_b_id"
  end

  create_table "people", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "x", default: 0, null: false
    t.integer "y", default: 0, null: false
  end

  add_foreign_key "connections", "people", column: "person_a_id"
  add_foreign_key "connections", "people", column: "person_b_id"
end
