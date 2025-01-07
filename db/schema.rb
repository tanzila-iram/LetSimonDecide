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

ActiveRecord::Schema[8.0].define(version: 2025_01_07_110307) do
  create_table "lsd_alternatives", force: :cascade do |t|
    t.integer "lsd_checklist_id", null: false
    t.string "en_us"
    t.string "es_mx"
    t.integer "status", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_checklist_id"], name: "index_lsd_alternatives_on_lsd_checklist_id"
  end

  create_table "lsd_checklists", force: :cascade do |t|
    t.string "key", null: false
    t.integer "flag", default: 0, null: false
    t.string "category_key"
    t.integer "alternatives", null: false
    t.integer "factors", null: false
    t.integer "resources", null: false
    t.string "grydz_script"
    t.integer "state", default: 1, null: false
    t.text "factorcategories", default: ""
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_key"], name: "index_lsd_checklists_on_category_key"
  end

  create_table "lsd_checklists_factorlists", id: false, force: :cascade do |t|
    t.integer "lsd_checklist_id", null: false
    t.integer "lsd_factorlist_id", null: false
    t.index ["lsd_checklist_id", "lsd_factorlist_id"], name: "index_checklists_factorlists_on_checklist_and_factor", unique: true
    t.index ["lsd_checklist_id"], name: "index_lsd_checklists_factorlists_on_lsd_checklist_id"
    t.index ["lsd_factorlist_id"], name: "index_lsd_checklists_factorlists_on_lsd_factorlist_id"
  end

  create_table "lsd_countries", force: :cascade do |t|
    t.string "key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_currentsituations", force: :cascade do |t|
    t.integer "lsd_user_id", null: false
    t.text "cs_currentsituation", null: false
    t.integer "cs_importancelevel", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_user_id"], name: "index_lsd_currentsituations_on_lsd_user_id"
  end

  create_table "lsd_decisionactionplans", force: :cascade do |t|
    t.integer "lsd_decision_id", null: false
    t.string "ap_what", null: false
    t.string "ap_who", null: false
    t.string "ap_when", null: false
    t.string "ap_status", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionactionplans_on_lsd_decision_id"
  end

  create_table "lsd_decisionalternatives", force: :cascade do |t|
    t.integer "lsd_decision_id", null: false
    t.string "da_name", null: false
    t.integer "lsd_alternative_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_alternative_id"], name: "index_lsd_decisionalternatives_on_lsd_alternative_id"
    t.index ["lsd_decision_id"], name: "index_lsd_decisionalternatives_on_lsd_decision_id"
  end

  create_table "lsd_decisioncomments", force: :cascade do |t|
    t.integer "lsd_decision_id", null: false
    t.string "dc_name", null: false
    t.string "dc_email", null: false
    t.text "dc_message", null: false
    t.string "state", default: "active"
    t.datetime "dc_creationdate", null: false
    t.datetime "dc_updatedate"
    t.integer "dc_owner_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["dc_owner_id"], name: "index_lsd_decisioncomments_on_dc_owner_id"
    t.index ["lsd_decision_id"], name: "index_lsd_decisioncomments_on_lsd_decision_id"
  end

  create_table "lsd_decisionfactors", force: :cascade do |t|
    t.integer "lsd_decision_id", null: false
    t.string "df_name", null: false
    t.integer "df_importance", null: false
    t.integer "lsd_decisionfactorlist_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionfactors_on_lsd_decision_id"
    t.index ["lsd_decisionfactorlist_id"], name: "index_lsd_decisionfactors_on_lsd_decisionfactorlist_id"
  end

  create_table "lsd_decisionlifematches", force: :cascade do |t|
    t.integer "lsd_decisionalternative_id", null: false
    t.integer "lsd_decision_id", null: false
    t.integer "dlm_goals_total"
    t.integer "dlm_situation_total"
    t.integer "dlm_personality_total"
    t.integer "dlm_activities_total"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionlifematches_on_lsd_decision_id"
    t.index ["lsd_decisionalternative_id"], name: "index_lsd_decisionlifematches_on_lsd_decisionalternative_id"
  end

  create_table "lsd_decisionlikes", force: :cascade do |t|
    t.integer "lsd_decision_id", null: false
    t.integer "lsd_user_id", null: false
    t.integer "dl_like", null: false
    t.datetime "dl_creationdate", null: false
    t.datetime "dl_updatedate"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionlikes_on_lsd_decision_id"
    t.index ["lsd_user_id"], name: "index_lsd_decisionlikes_on_lsd_user_id"
  end

  create_table "lsd_decisionmatchactivities", force: :cascade do |t|
    t.integer "lsd_decisionalternative_id", null: false
    t.integer "lsd_decision_id", null: false
    t.text "dma_activities", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionmatchactivities_on_lsd_decision_id"
    t.index ["lsd_decisionalternative_id"], name: "index_lsd_decisionmatchactivities_on_lsd_decisionalternative_id"
  end

  create_table "lsd_decisionmatchgoals", force: :cascade do |t|
    t.integer "lsd_goal_id", null: false
    t.integer "lsd_decision_id", null: false
    t.text "dmg_alternativesmatch", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionmatchgoals_on_lsd_decision_id"
    t.index ["lsd_goal_id"], name: "index_lsd_decisionmatchgoals_on_lsd_goal_id"
  end

  create_table "lsd_decisionmatchpersonalities", force: :cascade do |t|
    t.integer "lsd_decision_id", null: false
    t.integer "dmp_bestfit"
    t.integer "dmp_goodfit"
    t.text "dmp_poorfit"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionmatchpersonalities_on_lsd_decision_id"
  end

  create_table "lsd_decisionmatchsituations", force: :cascade do |t|
    t.integer "lsd_currentsituation_id", null: false
    t.integer "lsd_decision_id", null: false
    t.text "dms_alternativesmatch", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_currentsituation_id"], name: "index_lsd_decisionmatchsituations_on_lsd_currentsituation_id"
    t.index ["lsd_decision_id"], name: "index_lsd_decisionmatchsituations_on_lsd_decision_id"
  end

  create_table "lsd_decisionpointofviews", force: :cascade do |t|
    t.integer "lsd_decisionalternative_id", null: false
    t.integer "lsd_decision_id", null: false
    t.text "dpv_match"
    t.integer "dpv_total"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionpointofviews_on_lsd_decision_id"
    t.index ["lsd_decisionalternative_id"], name: "index_lsd_decisionpointofviews_on_lsd_decisionalternative_id"
  end

  create_table "lsd_decisions", force: :cascade do |t|
    t.integer "lsd_user_id", null: false
    t.integer "d_language", null: false
    t.string "d_name", null: false
    t.integer "lsd_checklist_id", null: false
    t.string "d_objective"
    t.integer "d_importance", null: false
    t.datetime "d_creationdate", null: false
    t.datetime "d_completedate"
    t.integer "d_public"
    t.datetime "d_publisheddate"
    t.integer "d_selectedtools", null: false
    t.string "d_selectedtools_text"
    t.integer "d_outcome", default: 0
    t.integer "d_bestoption", default: 0
    t.string "d_bestoption_tie"
    t.integer "d_useragree", default: 2
    t.boolean "d_actionplan", default: false
    t.integer "d_seccioncomeback"
    t.string "d_seccioncreated"
    t.string "d_newselectedtool"
    t.integer "d_factorflag", default: 0
    t.boolean "d_blocked", default: false
    t.text "d_comments"
    t.integer "d_iphone", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_checklist_id"], name: "index_lsd_decisions_on_lsd_checklist_id"
    t.index ["lsd_user_id"], name: "index_lsd_decisions_on_lsd_user_id"
  end

  create_table "lsd_decisionscorefactors", force: :cascade do |t|
    t.integer "lsd_decisionalternative_id", null: false
    t.integer "lsd_decision_id", null: false
    t.text "dsf_factorscores", null: false
    t.integer "dsf_total", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_decisionscorefactors_on_lsd_decision_id"
    t.index ["lsd_decisionalternative_id"], name: "index_lsd_decisionscorefactors_on_lsd_decisionalternative_id"
  end

  create_table "lsd_decisionstyles", force: :cascade do |t|
    t.integer "lsd_user_id", null: false
    t.string "ds_questions", null: false
    t.string "ds_answers", null: false
    t.integer "ds_style", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_user_id"], name: "index_lsd_decisionstyles_on_lsd_user_id"
  end

  create_table "lsd_factorlists", force: :cascade do |t|
    t.string "lsd_factorcategories_ids", null: false
    t.string "en_us", null: false
    t.string "es_mx", null: false
    t.integer "status", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_favoriteactivities", force: :cascade do |t|
    t.integer "lsd_user_id", null: false
    t.string "fa_name", null: false
    t.integer "fa_importance", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_user_id"], name: "index_lsd_favoriteactivities_on_lsd_user_id"
  end

  create_table "lsd_goals", force: :cascade do |t|
    t.integer "lsd_user_id", null: false
    t.text "g_goals", null: false
    t.integer "g_importance", default: 0, null: false
    t.string "g_goalprogress", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_user_id"], name: "index_lsd_goals_on_lsd_user_id"
  end

  create_table "lsd_lifeprofilehistories", force: :cascade do |t|
    t.integer "lsd_decision_id", null: false
    t.text "goals", null: false
    t.text "currentsituations", null: false
    t.text "activities", null: false
    t.text "personalitytype"
    t.integer "total_goals", default: 0, null: false
    t.integer "total_currentsituations", default: 0, null: false
    t.integer "total_activities", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_decision_id"], name: "index_lsd_lifeprofilehistories_on_lsd_decision_id"
  end

  create_table "lsd_personalitytypes", force: :cascade do |t|
    t.integer "lsd_user_id", null: false
    t.string "pt_dominanttype"
    t.string "pt_alternativetype"
    t.string "pt_tieparams"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_user_id"], name: "index_lsd_personalitytypes_on_lsd_user_id"
  end

  create_table "lsd_presses", force: :cascade do |t|
    t.string "p_title", null: false
    t.text "p_description", null: false
    t.string "p_logo"
    t.string "p_link", null: false
    t.integer "p_stars", default: 0, null: false
    t.date "p_date"
    t.integer "p_flag", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_resources", force: :cascade do |t|
    t.integer "lsd_checklist_id", null: false
    t.string "name", null: false
    t.string "resource", null: false
    t.integer "sponsor", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_checklist_id"], name: "index_lsd_resources_on_lsd_checklist_id"
  end

  create_table "lsd_scorefactortips", force: :cascade do |t|
    t.integer "lsd_checklist_id", null: false
    t.string "sft_brieftip_en_us", null: false
    t.text "sft_tip_en_us", null: false
    t.string "sft_brieftip_es_mx", null: false
    t.text "sft_tip_es_mx", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_checklist_id"], name: "index_lsd_scorefactortips_on_lsd_checklist_id"
  end

  create_table "lsd_simonclarities", force: :cascade do |t|
    t.integer "sc_week", null: false
    t.string "sc_article_name", null: false
    t.text "sc_article_txt", null: false
    t.string "lang", default: "en-US", null: false
    t.integer "default_clarity", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_simoncomments", force: :cascade do |t|
    t.integer "lsd_user_id", null: false
    t.string "sc_publicname", null: false
    t.text "sc_message", null: false
    t.string "state", default: "active", null: false
    t.datetime "sc_creationdate", null: false
    t.datetime "sc_updatedate"
    t.integer "sc_ownersimon", default: 0, null: false
    t.string "locale", default: "en-US", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lsd_user_id"], name: "index_lsd_simoncomments_on_lsd_user_id"
  end

  create_table "lsd_simonmessages", force: :cascade do |t|
    t.integer "show", default: 0, null: false
    t.text "en_us"
    t.text "es_mx"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_simonpolls", force: :cascade do |t|
    t.string "sp_name", null: false
    t.string "sp_language", default: "en-US", null: false
    t.string "sp_pollcode", null: false
    t.integer "sp_home_flag", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_simontips", force: :cascade do |t|
    t.text "st_tip", null: false
    t.string "lang", default: "en-US", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_testimonials", force: :cascade do |t|
    t.text "t_testimonial", null: false
    t.integer "t_flag", default: 0, null: false
    t.string "lang", default: "en-US", null: false
    t.string "t_author", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_userprofiles", force: :cascade do |t|
    t.string "up_publicname", null: false
    t.string "up_firstname", null: false
    t.string "up_lastname", null: false
    t.string "up_language", default: "en-US", null: false
    t.string "up_countrycode", null: false
    t.string "up_postalcode"
    t.string "up_city"
    t.string "up_gender"
    t.date "up_birthday"
    t.string "up_maritalstatus"
    t.string "up_income"
    t.string "up_education"
    t.string "up_collegeyear"
    t.string "up_occupation"
    t.string "up_question"
    t.string "up_answers"
    t.integer "up_panelparticipate", default: 0, null: false
    t.string "up_promo_code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_users", force: :cascade do |t|
    t.string "login", null: false
    t.string "user_password", null: false
    t.string "salt", null: false
    t.string "user_email", null: false
    t.string "user_picture"
    t.string "user_lang", default: "en-US", null: false
    t.string "user_role", default: "User", null: false
    t.string "user_hearaboutus"
    t.datetime "user_creationdate", null: false
    t.datetime "user_activationdate"
    t.datetime "user_updatedate"
    t.string "user_sectioncomeback"
    t.string "activationcode"
    t.string "state", default: "active", null: false
    t.string "remember_token"
    t.datetime "remember_token_expires_at"
    t.integer "user_activation_notification_count", default: 0, null: false
    t.string "facebook_user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "lsd_checklists_factorlists", "lsd_checklists"
  add_foreign_key "lsd_checklists_factorlists", "lsd_factorlists"
  add_foreign_key "lsd_currentsituations", "lsd_users"
  add_foreign_key "lsd_decisionactionplans", "lsd_decisions"
  add_foreign_key "lsd_decisionalternatives", "lsd_alternatives"
  add_foreign_key "lsd_decisionalternatives", "lsd_decisions"
  add_foreign_key "lsd_decisioncomments", "lsd_decisions"
  add_foreign_key "lsd_decisioncomments", "lsd_users", column: "dc_owner_id"
  add_foreign_key "lsd_decisionfactors", "lsd_decisions"
  add_foreign_key "lsd_decisionfactors", "lsd_factorlists", column: "lsd_decisionfactorlist_id"
  add_foreign_key "lsd_decisionlifematches", "lsd_decisionalternatives"
  add_foreign_key "lsd_decisionlifematches", "lsd_decisions"
  add_foreign_key "lsd_decisionlikes", "lsd_decisions"
  add_foreign_key "lsd_decisionlikes", "lsd_users"
  add_foreign_key "lsd_decisionmatchactivities", "lsd_decisionalternatives"
  add_foreign_key "lsd_decisionmatchactivities", "lsd_decisions"
  add_foreign_key "lsd_decisionmatchgoals", "lsd_decisions"
  add_foreign_key "lsd_decisionmatchgoals", "lsd_goals"
  add_foreign_key "lsd_decisionmatchpersonalities", "lsd_decisions"
  add_foreign_key "lsd_decisionmatchsituations", "lsd_currentsituations"
  add_foreign_key "lsd_decisionmatchsituations", "lsd_decisions"
  add_foreign_key "lsd_decisionpointofviews", "lsd_decisionalternatives"
  add_foreign_key "lsd_decisionpointofviews", "lsd_decisions"
  add_foreign_key "lsd_decisions", "lsd_checklists"
  add_foreign_key "lsd_decisions", "lsd_users"
  add_foreign_key "lsd_decisionscorefactors", "lsd_decisionalternatives"
  add_foreign_key "lsd_decisionscorefactors", "lsd_decisions"
  add_foreign_key "lsd_decisionstyles", "lsd_users"
  add_foreign_key "lsd_favoriteactivities", "lsd_users"
  add_foreign_key "lsd_goals", "lsd_users"
  add_foreign_key "lsd_lifeprofilehistories", "lsd_decisions"
  add_foreign_key "lsd_personalitytypes", "lsd_users"
  add_foreign_key "lsd_resources", "lsd_checklists"
  add_foreign_key "lsd_scorefactortips", "lsd_checklists"
  add_foreign_key "lsd_simoncomments", "lsd_users"
end
