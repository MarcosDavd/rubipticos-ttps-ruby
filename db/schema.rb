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

ActiveRecord::Schema[8.1].define(version: 2026_12_02_193409) do
  create_table "cryptic_types", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.integer "points", default: 100, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_cryptic_types_on_code", unique: true
    t.check_constraint "points BETWEEN 10 AND 1000", name: "cryptic_types_points_range"
  end

  create_table "cryptics", force: :cascade do |t|
    t.string "source_id", null: false
    t.text "clue", null: false
    t.string "enumeration", null: false
    t.string "answer", null: false
    t.json "definitions", default: [], null: false
    t.json "indicators", default: [], null: false
    t.json "material", default: [], null: false
    t.integer "cryptic_type_id", null: false
    t.integer "difficulty_id", null: false
    t.text "hint"
    t.text "explanation"
    t.string "author"
    t.boolean "active", default: true, null: false
    t.boolean "daily_eligible", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cryptic_type_id"], name: "index_cryptics_on_cryptic_type_id"
    t.index ["difficulty_id", "active"], name: "index_cryptics_on_difficulty_id_and_active"
    t.index ["source_id"], name: "index_cryptics_on_source_id", unique: true
  end

  create_table "daily_cryptics", force: :cascade do |t|
    t.date "day", null: false
    t.integer "cryptic_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cryptic_id"], name: "index_daily_cryptics_on_cryptic_id"
    t.index ["day"], name: "index_daily_cryptics_on_day", unique: true
  end

  create_table "difficulties", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.decimal "multiplier", precision: 3, scale: 2, null: false
    t.integer "reference_seconds", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_difficulties_on_code", unique: true
    t.check_constraint "multiplier > 0 AND multiplier <= 5", name: "difficulties_multiplier_range"
    t.check_constraint "reference_seconds > 0", name: "difficulties_reference_seconds_positive"
  end

  create_table "games", force: :cascade do |t|
    t.integer "player_id", null: false
    t.integer "cryptic_id", null: false
    t.string "status", null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.integer "attempts_count", default: 0, null: false
    t.integer "hints_used", default: 0, null: false
    t.integer "duration_seconds"
    t.integer "points", default: 0, null: false
    t.boolean "daily", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cryptic_id"], name: "index_games_on_cryptic_id"
    t.index ["player_id", "cryptic_id"], name: "index_games_on_player_id_and_cryptic_id", unique: true
    t.check_constraint "attempts_count BETWEEN 0 AND 5", name: "games_attempts_range"
    t.check_constraint "duration_seconds IS NULL OR duration_seconds >= 0", name: "games_duration_positive"
    t.check_constraint "hints_used BETWEEN 0 AND 4", name: "games_hints_range"
    t.check_constraint "points >= 0", name: "games_points_positive"
  end

  create_table "players", force: :cascade do |t|
    t.string "name", limit: 20, null: false
    t.string "token", null: false
    t.boolean "blocked", default: false, null: false
    t.integer "current_streak", default: 0, null: false
    t.integer "best_streak", default: 0, null: false
    t.date "last_played_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower(name)", name: "index_players_on_lower_name", unique: true
    t.index ["token"], name: "index_players_on_token", unique: true
    t.check_constraint "current_streak >= 0 AND best_streak >= current_streak", name: "players_streaks_valid"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.string "source_url", null: false
    t.text "welcome_text"
    t.datetime "leaderboard_reset_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "synchronizations", force: :cascade do |t|
    t.integer "user_id"
    t.string "version"
    t.string "status", null: false
    t.integer "created_count", default: 0, null: false
    t.integer "updated_count", default: 0, null: false
    t.integer "deactivated_count", default: 0, null: false
    t.integer "rejected_count", default: 0, null: false
    t.json "rejections", default: [], null: false
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_synchronizations_on_user_id"
    t.check_constraint "status IN ('success', 'unchanged', 'failed')", name: "synchronizations_status_valid"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "role", default: "score_editor", null: false
    t.boolean "active", default: true, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "cryptics", "cryptic_types"
  add_foreign_key "cryptics", "difficulties"
  add_foreign_key "daily_cryptics", "cryptics"
  add_foreign_key "games", "cryptics"
  add_foreign_key "games", "players"
  add_foreign_key "sessions", "users"
  add_foreign_key "synchronizations", "users"
end
