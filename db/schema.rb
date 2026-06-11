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
  create_table "dependencies", force: :cascade do |t|
    t.integer "blocked_id", null: false
    t.integer "blocker_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["blocked_id"], name: "index_dependencies_on_blocked_id"
    t.index ["blocker_id", "blocked_id"], name: "index_dependencies_on_blocker_id_and_blocked_id", unique: true
    t.index ["blocker_id"], name: "index_dependencies_on_blocker_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "status", default: "todo", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "dependencies", "tasks", column: "blocked_id"
  add_foreign_key "dependencies", "tasks", column: "blocker_id"
end
