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

ActiveRecord::Schema[8.1].define(version: 2026_03_27_003939) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "games", force: :cascade do |t|
    t.datetime "completed_at"
    t.string "cookie_token", null: false
    t.datetime "created_at", null: false
    t.integer "score", default: 0, null: false
    t.datetime "started_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cookie_token"], name: "index_games_on_cookie_token"
  end

  create_table "guesses", force: :cascade do |t|
    t.boolean "answered", default: false, null: false
    t.boolean "correct", null: false
    t.datetime "created_at", null: false
    t.integer "game_id", null: false
    t.integer "headline_id", null: false
    t.boolean "is_onion", null: false
    t.integer "position", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "position"], name: "index_guesses_on_game_id_and_position", unique: true
    t.index ["game_id"], name: "index_guesses_on_game_id"
    t.index ["headline_id"], name: "index_guesses_on_headline_id"
  end

  create_table "headlines", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "published_at"
    t.string "rss_guid", null: false
    t.string "source", null: false
    t.string "source_url", null: false
    t.text "summary"
    t.integer "times_fooled", default: 0, null: false
    t.integer "times_shown", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["rss_guid"], name: "index_headlines_on_rss_guid", unique: true
    t.index ["source"], name: "index_headlines_on_source"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "guesses", "games"
  add_foreign_key "guesses", "headlines"
end
