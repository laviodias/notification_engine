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

ActiveRecord::Schema[8.1].define(version: 2025_12_29_175829) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "notification_events", force: :cascade do |t|
    t.uuid "aggregate_id"
    t.datetime "created_at", null: false
    t.jsonb "data"
    t.string "event_type"
    t.jsonb "metadata"
    t.bigint "sequence_number"
    t.datetime "updated_at", null: false
    t.index ["aggregate_id", "event_type"], name: "index_notification_events_on_aggregate_id_and_event_type", unique: true
    t.index ["aggregate_id"], name: "index_notification_events_on_aggregate_id"
    t.index ["event_type"], name: "index_notification_events_on_event_type"
  end
end
