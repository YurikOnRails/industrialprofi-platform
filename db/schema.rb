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

ActiveRecord::Schema[8.1].define(version: 2026_01_13_075046) do
  create_table "action_text_rich_texts", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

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

  create_table "invites", force: :cascade do |t|
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.string "email"
    t.integer "organization_id", null: false
    t.integer "role"
    t.string "token"
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_invites_on_organization_id"
  end

  create_table "memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "organization_id", null: false
    t.integer "role"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["organization_id"], name: "index_memberships_on_organization_id"
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "inn"
    t.string "name"
    t.datetime "paid_until"
    t.integer "tier"
    t.datetime "updated_at", null: false
  end

  create_table "position_requirements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "mandatory", default: false, null: false
    t.integer "organization_id", null: false
    t.integer "position_id", null: false
    t.integer "required_level", default: 1, null: false
    t.integer "skill_id", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "idx_on_organization_id_position_name_c1f80e8dd1"
    t.index ["organization_id"], name: "index_position_requirements_on_organization_id"
    t.index ["position_id", "skill_id"], name: "index_position_requirements_on_position_and_skill", unique: true
    t.index ["position_id"], name: "index_position_requirements_on_position_id"
    t.index ["skill_id"], name: "index_position_requirements_on_skill_id"
  end

  create_table "positions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "organization_id", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_positions_on_organization_id"
  end

  create_table "roadmaps", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "slug"
    t.string "title"
    t.datetime "updated_at", null: false
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "skill_categories", force: :cascade do |t|
    t.string "color"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "frequency_months", default: 12
    t.string "icon"
    t.boolean "is_certificate", default: false, null: false
    t.string "name", null: false
    t.integer "position", default: 0
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["is_certificate"], name: "index_skill_categories_on_is_certificate"
    t.index ["position"], name: "index_skill_categories_on_position"
    t.index ["slug"], name: "index_skill_categories_on_slug", unique: true
  end

  create_table "skill_customizations", force: :cascade do |t|
    t.text "comment"
    t.datetime "created_at", null: false
    t.integer "custom_frequency"
    t.integer "organization_id", null: false
    t.integer "skill_id", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_skill_customizations_on_organization_id"
    t.index ["skill_id"], name: "index_skill_customizations_on_skill_id"
  end

  create_table "skill_dependencies", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "from_skill_id", null: false
    t.string "kind", default: "required"
    t.integer "to_skill_id", null: false
    t.datetime "updated_at", null: false
    t.index ["from_skill_id", "to_skill_id"], name: "index_skill_dependencies_on_from_skill_id_and_to_skill_id", unique: true
    t.index ["from_skill_id"], name: "index_skill_dependencies_on_from_skill_id"
    t.index ["to_skill_id"], name: "index_skill_dependencies_on_to_skill_id"
  end

  create_table "skills", force: :cascade do |t|
    t.string "category"
    t.text "content"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "difficulty", default: 1
    t.integer "estimated_hours"
    t.string "icon"
    t.string "icon_name", default: "academic-cap"
    t.string "key", null: false
    t.text "markdown_content"
    t.integer "position"
    t.json "position_data"
    t.json "resources"
    t.integer "roadmap_id"
    t.integer "skill_category_id"
    t.string "title", null: false
    t.integer "topic_id"
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_skills_on_category"
    t.index ["key"], name: "index_skills_on_key", unique: true
    t.index ["roadmap_id"], name: "index_skills_on_roadmap_id"
    t.index ["skill_category_id"], name: "index_skills_on_skill_category_id"
    t.index ["topic_id"], name: "index_skills_on_topic_id"
  end

  create_table "topics", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "position"
    t.integer "roadmap_id", null: false
    t.string "slug"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["roadmap_id"], name: "index_topics_on_roadmap_id"
  end

  create_table "user_progresses", force: :cascade do |t|
    t.date "certificate_expiry_date"
    t.string "certificate_number"
    t.integer "competency_level", default: 0, null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "notes"
    t.boolean "required_for_position", default: false, null: false
    t.integer "skill_id", null: false
    t.integer "status"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.datetime "verified_at"
    t.integer "verified_by"
    t.index ["certificate_expiry_date"], name: "index_user_progresses_on_certificate_expiry_date"
    t.index ["competency_level"], name: "index_user_progresses_on_competency_level"
    t.index ["required_for_position"], name: "index_user_progresses_on_required_for_position"
    t.index ["skill_id"], name: "index_user_progresses_on_skill_id"
    t.index ["status"], name: "index_user_progresses_on_status"
    t.index ["user_id", "skill_id"], name: "index_user_progresses_on_user_id_and_skill_id", unique: true
    t.index ["user_id"], name: "index_user_progresses_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "password_digest", null: false
    t.integer "position_id"
    t.boolean "super_admin", default: false, null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["position_id"], name: "index_users_on_position_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "invites", "organizations"
  add_foreign_key "memberships", "organizations"
  add_foreign_key "memberships", "users"
  add_foreign_key "position_requirements", "organizations"
  add_foreign_key "position_requirements", "positions"
  add_foreign_key "position_requirements", "skills"
  add_foreign_key "positions", "organizations"
  add_foreign_key "sessions", "users"
  add_foreign_key "skill_customizations", "organizations"
  add_foreign_key "skill_customizations", "skills"
  add_foreign_key "skill_dependencies", "skills", column: "from_skill_id"
  add_foreign_key "skill_dependencies", "skills", column: "to_skill_id"
  add_foreign_key "skills", "roadmaps"
  add_foreign_key "skills", "skill_categories"
  add_foreign_key "skills", "topics"
  add_foreign_key "topics", "roadmaps"
  add_foreign_key "user_progresses", "skills"
  add_foreign_key "user_progresses", "users"
  add_foreign_key "user_progresses", "users", column: "verified_by"
  add_foreign_key "users", "positions"
end
