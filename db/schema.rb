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

ActiveRecord::Schema[8.1].define(version: 2026_12_05_041630) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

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

  create_table "feed_categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_feed_categories_on_lower_name", unique: true
  end

  create_table "feed_imports", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "error_message"
    t.jsonb "imported_rows", default: [], null: false
    t.string "source_filename", null: false
    t.datetime "started_at"
    t.string "status", default: "pending", null: false
    t.jsonb "unimported_rows", default: [], null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["status"], name: "index_feed_imports_on_status"
    t.index ["user_id", "created_at"], name: "index_feed_imports_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_feed_imports_on_user_id"
  end

  create_table "feeds", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "feed_category_id", null: false
    t.string "feed_url", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["feed_category_id"], name: "index_feeds_on_feed_category_id"
    t.index ["feed_url"], name: "index_feeds_on_feed_url", unique: true
    t.index ["user_id"], name: "index_feeds_on_user_id"
  end

  create_table "inboxes", force: :cascade do |t|
    t.boolean "archived", default: false, null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}
    t.string "name"
    t.jsonb "payload", default: {}
    t.boolean "processed", default: false, null: false
    t.string "source"
    t.string "summary"
    t.bigint "tag_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.bigint "workflow_id"
    t.index ["tag_id"], name: "index_inboxes_on_tag_id"
    t.index ["user_id"], name: "index_inboxes_on_user_id"
    t.index ["workflow_id"], name: "index_inboxes_on_workflow_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "color"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin", default: false, null: false
    t.string "api_token_digest"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["api_token_digest"], name: "index_users_on_api_token_digest", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "workflows", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "include_attachments", default: false, null: false
    t.string "name", null: false
    t.text "prompt"
    t.text "summary_prompt"
    t.bigint "tag_id"
    t.datetime "updated_at", null: false
    t.text "vision_prompt"
    t.index ["tag_id"], name: "index_workflows_on_tag_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "feed_imports", "users"
  add_foreign_key "feeds", "feed_categories"
  add_foreign_key "feeds", "users"
  add_foreign_key "inboxes", "tags"
  add_foreign_key "inboxes", "users"
  add_foreign_key "inboxes", "workflows"
  add_foreign_key "workflows", "tags"
end
