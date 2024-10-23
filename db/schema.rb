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

ActiveRecord::Schema[7.2].define(version: 2024_10_23_110545) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "actors", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "watch_count"
    t.string "picture"
  end

  create_table "actors_contents", id: false, force: :cascade do |t|
    t.bigint "content_id", null: false
    t.bigint "actor_id", null: false
    t.index ["actor_id", "content_id"], name: "index_actors_contents_on_actor_id_and_content_id"
    t.index ["content_id", "actor_id"], name: "index_actors_contents_on_content_id_and_actor_id"
  end

  create_table "badges", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.string "icon"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "badge_type"
    t.integer "reference_id"
  end

  create_table "challenges", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.datetime "start_date"
    t.datetime "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "cinetune_sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "recommended_content_id"
    t.boolean "completed"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "chosen_content_ids", default: [], array: true
    t.index ["user_id"], name: "index_cinetune_sessions_on_user_id"
  end

  create_table "comments", force: :cascade do |t|
    t.bigint "discussion_id"
    t.bigint "user_id"
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "parent_id"
    t.index ["discussion_id"], name: "index_comments_on_discussion_id"
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "content_genres", force: :cascade do |t|
    t.bigint "content_id", null: false
    t.bigint "genre_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_id"], name: "index_content_genres_on_content_id"
    t.index ["genre_id"], name: "index_content_genres_on_genre_id"
  end

  create_table "contents", force: :cascade do |t|
    t.integer "tmdb_id"
    t.string "title"
    t.text "description"
    t.integer "release_year"
    t.string "content_type"
    t.string "poster_path"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "director"
    t.text "actors"
    t.decimal "tmdb_rating"
    t.string "backdrop_path"
    t.integer "director_id"
    t.string "director_name"
    t.string "director_pic"
    t.string "video_url"
    t.index ["tmdb_id"], name: "index_contents_on_tmdb_id", unique: true
  end

  create_table "directors", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "watch_count"
    t.string "picture"
  end

  create_table "directors_contents", id: false, force: :cascade do |t|
    t.bigint "content_id", null: false
    t.bigint "director_id", null: false
    t.index ["content_id", "director_id"], name: "index_directors_contents_on_content_id_and_director_id"
    t.index ["director_id", "content_id"], name: "index_directors_contents_on_director_id_and_content_id"
  end

  create_table "discussion_users", force: :cascade do |t|
    t.bigint "discussion_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discussion_id"], name: "index_discussion_users_on_discussion_id"
    t.index ["user_id"], name: "index_discussion_users_on_user_id"
  end

  create_table "discussions", force: :cascade do |t|
    t.bigint "content_id"
    t.bigint "user_id"
    t.string "title"
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_id"], name: "index_discussions_on_content_id"
    t.index ["user_id"], name: "index_discussions_on_user_id"
  end

  create_table "followings", force: :cascade do |t|
    t.bigint "follower_id"
    t.bigint "followed_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["followed_id"], name: "index_followings_on_followed_id"
    t.index ["follower_id"], name: "index_followings_on_follower_id"
  end

  create_table "genres", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "watch_count"
    t.integer "tmdb_id"
    t.index ["name"], name: "index_genres_on_name", unique: true
  end

  create_table "leaderboards", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "score", default: 0, null: false
    t.integer "rank", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_leaderboards_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "watch_party_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "body"
    t.index ["user_id"], name: "index_messages_on_user_id"
    t.index ["watch_party_id"], name: "index_messages_on_watch_party_id"
  end

  create_table "questions", force: :cascade do |t|
    t.text "user_question"
    t.text "ai_answer"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_questions_on_user_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "content_id"
    t.integer "rating"
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_id"], name: "index_reviews_on_content_id"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "user_badges", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "badge_id"
    t.datetime "earned_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["badge_id"], name: "index_user_badges_on_badge_id"
    t.index ["user_id"], name: "index_user_badges_on_user_id"
  end

  create_table "user_challenges", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "challenge_id"
    t.integer "progress"
    t.boolean "completed"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["challenge_id"], name: "index_user_challenges_on_challenge_id"
    t.index ["user_id"], name: "index_user_challenges_on_user_id"
  end

  create_table "user_watch_parties", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "user_watch_party_participants", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "watch_party_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_user_watch_party_participants_on_user_id"
    t.index ["watch_party_id"], name: "index_user_watch_party_participants_on_watch_party_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.string "name"
    t.string "avatar"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "watch_parties", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.float "current_video_time", default: 0.0
    t.boolean "is_playing", default: false
    t.string "name"
    t.text "description"
    t.bigint "content_id"
    t.datetime "date"
    t.bigint "user_id"
    t.string "video_url"
  end

  create_table "watched_contents", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "content_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_id"], name: "index_watched_contents_on_content_id"
    t.index ["user_id"], name: "index_watched_contents_on_user_id"
  end

  create_table "watchlist_items", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "content_id"
    t.string "status"
    t.integer "rating"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_id"], name: "index_watchlist_items_on_content_id"
    t.index ["user_id"], name: "index_watchlist_items_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "actors_contents", "actors"
  add_foreign_key "actors_contents", "contents"
  add_foreign_key "cinetune_sessions", "users"
  add_foreign_key "comments", "discussions"
  add_foreign_key "comments", "users"
  add_foreign_key "content_genres", "contents"
  add_foreign_key "content_genres", "genres"
  add_foreign_key "directors_contents", "contents"
  add_foreign_key "directors_contents", "directors"
  add_foreign_key "discussion_users", "discussions"
  add_foreign_key "discussion_users", "users"
  add_foreign_key "discussions", "contents"
  add_foreign_key "discussions", "users"
  add_foreign_key "followings", "users", column: "followed_id"
  add_foreign_key "followings", "users", column: "follower_id"
  add_foreign_key "leaderboards", "users"
  add_foreign_key "messages", "users"
  add_foreign_key "messages", "watch_parties"
  add_foreign_key "questions", "users"
  add_foreign_key "reviews", "contents"
  add_foreign_key "reviews", "users"
  add_foreign_key "user_badges", "badges"
  add_foreign_key "user_badges", "users"
  add_foreign_key "user_challenges", "challenges"
  add_foreign_key "user_challenges", "users"
  add_foreign_key "user_watch_party_participants", "users"
  add_foreign_key "user_watch_party_participants", "watch_parties"
  add_foreign_key "watched_contents", "contents"
  add_foreign_key "watched_contents", "users"
  add_foreign_key "watchlist_items", "contents"
  add_foreign_key "watchlist_items", "users"
end
