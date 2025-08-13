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

ActiveRecord::Schema[8.0].define(version: 2025_08_04_121132) do
  create_table "active_admin_comments", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "namespace"
    t.text "body"
    t.string "resource_type"
    t.bigint "resource_id"
    t.string "author_type"
    t.bigint "author_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource"
  end

  create_table "admin_users", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
  end

  create_table "lsd_alternatives", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_checklists_id", default: 0, null: false, unsigned: true
    t.string "en-US", null: false
    t.string "es-MX"
    t.integer "status", limit: 1, default: 1, null: false, comment: "1: enabled 0:disabled"
    t.index ["lsd_checklists_id"], name: "lsd_checklists_id"
  end

  create_table "lsd_checklists", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.string "key", limit: 100, null: false, comment: "factor translation variable"
    t.integer "flag", limit: 1, default: 0, null: false, comment: "determine if the factor is new"
    t.integer "alternatives", limit: 1, default: 0, null: false, comment: "0: do not have alternaves. 1: has alternatives", unsigned: true
    t.integer "factors", limit: 1, null: false, comment: "0: do not have factors. 1: has factors", unsigned: true
    t.integer "resources", limit: 1, default: 0, null: false, comment: "0: do not have internet resources. 1: has internet resources", unsigned: true
    t.string "grydz_script", limit: 15, default: "foo", null: false, comment: "Grydz Connection"
    t.integer "state", limit: 1, default: 1, null: false, comment: "active->1, unactive->0", unsigned: true
    t.text "factorcategories", null: false, comment: "categories id between blanks"
    t.bigint "decision_category_id"
    t.string "category_key"
    t.index ["decision_category_id"], name: "index_lsd_checklists_on_decision_category_id"
  end

  create_table "lsd_checklists_factorlists", primary_key: ["lsd_checklists_id", "lsd_factorlist_id"], charset: "latin1", force: :cascade do |t|
    t.bigint "lsd_checklists_id", null: false, unsigned: true
    t.bigint "lsd_factorlist_id", null: false, unsigned: true
    t.index ["lsd_factorlist_id"], name: "cf_factorlist_fk"
  end

  create_table "lsd_checklisttranslations", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.string "key", limit: 100, null: false, comment: "key value"
    t.string "es-MX", default: "en-US", null: false
    t.string "en-US", null: false, comment: "translated text"
    t.text "desc_es-MX", null: false, collation: "utf8mb3_unicode_ci"
    t.text "desc_en-US", null: false, collation: "utf8mb3_unicode_ci"
    t.string "wiki_es-MX", limit: 100, default: "foo", null: false, comment: "wiki search text for alternatives and factors"
    t.string "wiki_en-US", limit: 100, default: "foo", null: false, comment: "wiki search text for alternatives and factors"
    t.string "google_es-MX", limit: 100, default: "foo", null: false, comment: "google search text for alternatives and factors"
    t.string "google_en-US", limit: 100, default: "foo", null: false, comment: "google search text for alternatives and factors"
  end

  create_table "lsd_clientpromocodes", charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.string "client", limit: 100, null: false
    t.string "promocode", limit: 20, null: false
    t.index ["promocode"], name: "code", unique: true
  end

  create_table "lsd_countries", id: { type: :integer, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.string "key", limit: 100, null: false, comment: "txt/lbl/opt/hlp/chk (text/label/option/help/checkbox) + value (replacing space with _)"
  end

  create_table "lsd_countrytranslations", id: { type: :integer, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.string "key", limit: 100, null: false, comment: "txt/lbl/opt/hlp/chk (text/label/option/help/checkbox) + value (replacing space with _)"
    t.column "lang", "enum('en-US','es-CO')", default: "en-US", null: false, comment: "en: English / en: Spanish"
    t.string "value", limit: 200, null: false, comment: "translated text"
  end

  create_table "lsd_currentsituations", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_users_id", null: false, unsigned: true
    t.text "cs_currentsituation", size: :tiny, null: false, comment: "serialized information: include situation and importance level"
    t.integer "cs_importancelevel", limit: 1, null: false
    t.index ["lsd_users_id"], name: "user_id"
  end

  create_table "lsd_decision_categories", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "key"
    t.string "en_US"
    t.string "es_MX"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lsd_decisionactionplans", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.text "ap_what", size: :long, null: false, collation: "latin1_swedish_ci"
    t.text "ap_who", size: :long, null: false, collation: "latin1_swedish_ci"
    t.text "ap_when", size: :long, null: false, collation: "latin1_swedish_ci"
    t.text "ap_status", size: :long
    t.index ["lsd_decisions_id"], name: "lsd_decisions_id"
  end

  create_table "lsd_decisionalternatives", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.string "da_name", limit: 100, null: false
    t.bigint "lsd_alternatives_id", default: 0, null: false
    t.index ["lsd_decisions_id"], name: "decision"
  end

  create_table "lsd_decisioncomments", id: { type: :bigint, unsigned: true }, charset: "latin1", force: :cascade do |t|
    t.bigint "lsd_decisions_id", default: 0, null: false
    t.string "dc_name", null: false, collation: "utf8mb3_general_ci"
    t.string "dc_email", limit: 100, null: false, collation: "utf8mb3_general_ci"
    t.text "dc_message", null: false, collation: "utf8mb3_general_ci"
    t.string "state", default: "active", null: false, collation: "utf8mb3_general_ci", comment: "pending->active->suspended"
    t.timestamp "dc_creationdate", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "dc_updatedate", precision: nil
    t.integer "dc_owner", limit: 1, default: 0, null: false, comment: "1->owner, 0->no_owner"
    t.index ["lsd_decisions_id"], name: "lsd_decisions_id"
  end

  create_table "lsd_decisionfactorlist", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.string "key", limit: 100, null: false, comment: "factor translation variable"
    t.string "lsd_decisontranslations_key", limit: 100, default: "", null: false, comment: "key value for factor traslation"
  end

  create_table "lsd_decisionfactors", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.string "df_name", limit: 100, null: false
    t.integer "df_importance", default: 0, null: false, unsigned: true
    t.bigint "lsd_decisionfactorlist_id", default: 0, null: false, comment: "if factor isnot from a predefined list the value is 0", unsigned: true
    t.index ["lsd_decisions_id"], name: "df_decision"
  end

  create_table "lsd_decisionlifematches", primary_key: "lsd_decisionalternative_id", id: { type: :bigint, unsigned: true, default: nil }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.integer "dlm_goals_total", default: 0, null: false, unsigned: true
    t.integer "dlm_situation_total", default: 0, null: false, unsigned: true
    t.integer "dlm_personality_total", default: 0, null: false, unsigned: true
    t.integer "dlm_activities_total", default: 0, null: false, unsigned: true
    t.index ["lsd_decisions_id"], name: "dlm_decision"
  end

  create_table "lsd_decisionlikes", id: { type: :bigint, unsigned: true }, charset: "latin1", force: :cascade do |t|
    t.bigint "lsd_decisions_id", default: 0, null: false, unsigned: true
    t.bigint "lsd_users_id", default: 0, null: false, unsigned: true
    t.integer "dl_like", limit: 1, default: 0, null: false, comment: "0->no_click 1->like 2->unlike 3->don't know", unsigned: true
    t.timestamp "dl_creationdate", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "dl_updatedate", precision: nil
    t.index ["lsd_decisions_id"], name: "lsd_decisions_id"
    t.index ["lsd_users_id"], name: "lsd_users_id"
  end

  create_table "lsd_decisionmatchactivities", primary_key: ["lsd_decisionalternatives_id", "lsd_decisions_id"], charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisionalternatives_id", null: false, unsigned: true
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.text "dma_activities", size: :tiny, null: false, comment: "serialized information. alternativeIDs. Only has the selected alternatives id. If no one selected value=0"
    t.index ["lsd_decisionalternatives_id"], name: "alternative", unique: true
    t.index ["lsd_decisions_id"], name: "decision"
  end

  create_table "lsd_decisionmatchgoals", primary_key: ["lsd_goals_id", "lsd_decisions_id"], charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_goals_id", null: false, unsigned: true
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.text "dmg_alternativesmatch", size: :tiny, null: false, comment: "serialized information. alternativeIDs. Only has the selected alternatives. If no one selected value=0"
    t.index ["lsd_decisions_id"], name: "dmg_decision"
  end

  create_table "lsd_decisionmatchpersonalities", primary_key: "lsd_decisions_id", id: { type: :bigint, unsigned: true, default: nil }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "dmp_bestfit", default: 0, null: false, comment: "has the alternative id best fit matched ", unsigned: true
    t.bigint "dmp_goodfit", default: 0, null: false, comment: "has the alternative id good fit matched ", unsigned: true
    t.text "dmp_poorfit", size: :tiny, null: false, comment: "has the no selected alternatives id"
  end

  create_table "lsd_decisionmatchsituations", primary_key: ["lsd_currentsituations_id", "lsd_decisions_id"], charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_currentsituations_id", null: false, unsigned: true
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.text "dms_alternativesmatch", size: :tiny, null: false, comment: "serialized information. alternativeIDs. Only has the selected alternatives. If no one selected value=0"
    t.index ["lsd_decisions_id"], name: "dms_decision"
  end

  create_table "lsd_decisionpointofviews", primary_key: "lsd_decisionalternatives_id", id: { type: :bigint, unsigned: true, default: nil }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.text "dpv_match", size: :tiny, null: false, comment: "serialized information: facts:feelings:pessimistic:optimistic"
    t.integer "dpv_total", limit: 1, null: false
    t.index ["lsd_decisions_id"], name: "dpv_decision"
  end

  create_table "lsd_decisions", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_users_id", null: false, unsigned: true
    t.column "d_language", "enum('en-US','es-MX')", default: "en-US", null: false
    t.string "d_name", limit: 100, null: false, comment: "id lsd_checklists_id==0 then othertype name, else name =\"opt_*\""
    t.bigint "lsd_checklist_id", default: 0, null: false, comment: "d_type has the id decision type checklist.", unsigned: true
    t.string "d_objective", limit: 150, default: "", null: false
    t.column "d_importance", "enum('opt_importance_somewhat_important','opt_importance_important','opt_importance_very_important')", null: false
    t.timestamp "d_creationdate", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "d_completedate", precision: nil
    t.integer "d_public", limit: 1, default: 2, null: false, comment: "0: privado / 1: publico"
    t.datetime "d_publisheddate", precision: nil
    t.column "d_selectedtools", "set('chk_selectedtools_all','chk_selectedtools_myscores','chk_selectedtools_mylifematch','chk_selectedtools_mypointsofview')"
    t.string "d_selectedtools_text", limit: 100, default: "", null: false
    t.integer "d_outcome", limit: 1, default: 0, null: false, comment: "Actualmente valores entre 1 y 5"
    t.bigint "d_bestoption", default: 0, null: false, comment: "alternative suggested by Simon"
    t.string "d_bestoption_tie", limit: 100, default: "foo", null: false, comment: "if there is a tie-> id:id:id"
    t.integer "d_useragree", limit: 1, default: 2, null: false, comment: "0: no agree  1: agree"
    t.boolean "d_actionplan", default: false, null: false, comment: "user has an action plan. 0: no  1:yes"
    t.column "d_seccioncomeback", "enum('lsd_decisions','lsd_decisions/new/tools','lsd_decisionalternatives','lsd_decisionfactors','lsd_decisionfactors/new/importance','lsd_decisionscorefactors','lsd_decisions/show/decisionprocess','lsd_decisionmatchgoals','lsd_decisionmatchsituations','lsd_decisionmatchpersonalities','lsd_decisionmatchactivities','lsd_decisionpointofviews','lsd_decisions/show/decisionprocesscomplete','lsd_decisions/show/decisionsummary')", default: "lsd_decisions", null: false
    t.string "d_seccioncreated", limit: 50, default: "1;0;0;0;0;0;0;0;0;0;0;0;0", null: false, comment: "0-decicion profile;1-tools; 2-alternatives; 3-factors; 4-decision check; 5-myscores; 6-match goals; 7-match situation; 8-match personality; 9-match activities;10-points of view; 11-simon says; 12-summary;13-share and save"
    t.string "d_newselectedtool", limit: 5, default: "0;0;0", null: false, comment: "scores;lifematch;pointsofview"
    t.integer "d_factorflag", limit: 1, default: 0, null: false, comment: "determines if it is necesary to do scores and if the summary is blocked wile the scores is not completed", unsigned: true
    t.boolean "d_blocked", default: false, null: false, comment: "1: for only view the decisoin process. Allows the option to duplicate decision basic information. 0: allos to edit the decision information."
    t.text "d_comments"
    t.integer "d_iphone", default: 0, comment: "i: identify decisions by iphone"
    t.datetime "deleted_at"
    t.index ["lsd_users_id"], name: "lsd_users_id"
  end

  create_table "lsd_decisionscorefactors", primary_key: "lsd_decisionalternatives_id", id: { type: :bigint, unsigned: true, default: nil }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.text "dsf_factorscores", size: :tiny, null: false, comment: "serialized information. factorID:score"
    t.integer "dsf_total", null: false, comment: "total score per alternative"
    t.index ["lsd_decisions_id"], name: "dsf_decision"
  end

  create_table "lsd_decisionstyles", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_users_id", null: false, unsigned: true
    t.string "ds_questions", null: false
    t.string "ds_answers", null: false
    t.column "ds_style", "enum('opt_decisionstyle_analytical','opt_decisionstyle_balanced','opt_decisionstyle_intuitive')", null: false, comment: "Select only one value"
    t.index ["lsd_users_id"], name: "ds_user_index"
  end

  create_table "lsd_factorcategories", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.string "key", limit: 200, null: false, collation: "latin1_swedish_ci"
    t.text "lsd_checklists_ids", collation: "latin1_swedish_ci", comment: "checklist list of ids"
    t.string "en-US", null: false, collation: "latin1_swedish_ci"
    t.string "es-MX", null: false, collation: "latin1_swedish_ci"
  end

  create_table "lsd_factorlists", id: { type: :bigint, unsigned: true }, charset: "latin1", force: :cascade do |t|
    t.string "lsd_factorcategories_ids", null: false, collation: "utf8mb3_general_ci", comment: "category list of id's"
    t.string "en-US", limit: 100, null: false, collation: "utf8mb3_general_ci"
    t.string "es-MX", collation: "utf8mb3_general_ci"
    t.integer "status", limit: 1, default: 1, null: false, comment: "1:enabled 0:disabled"
  end

  create_table "lsd_favoriteactivities", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_users_id", null: false, unsigned: true
    t.string "fa_name", null: false, comment: "serialized information: include activity and importance level"
    t.integer "fa_importance", default: 1, null: false
    t.index ["lsd_users_id"], name: "lsd_users_id"
  end

  create_table "lsd_goals", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_users_id", null: false, unsigned: true
    t.text "g_goals", size: :tiny, null: false, comment: "serialized information: inlcude goal and importance level"
    t.integer "g_importance", limit: 1, default: 1, null: false
    t.column "g_goalprogress", "enum('opt_goal_progress_far','opt_goal_progress_justbegun','opt_goal_progress_half','opt_goal_progress_almostdone','opt_goal_progress_done')", null: false
    t.index ["lsd_users_id"], name: "users_id"
  end

  create_table "lsd_lifeprofilehistories", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_decisions_id", null: false, unsigned: true
    t.text "goals", null: false, collation: "latin1_swedish_ci"
    t.text "currentsituations", null: false, collation: "latin1_swedish_ci"
    t.text "activities", null: false, collation: "latin1_swedish_ci"
    t.text "personalitytype", null: false, collation: "latin1_swedish_ci"
    t.integer "total_goals", default: 0, null: false
    t.integer "total_currentsituations", default: 0, null: false
    t.integer "total_activities", default: 0, null: false
    t.index ["lsd_decisions_id"], name: "lph_decision", unique: true
  end

  create_table "lsd_personalitytypes", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_users_id", null: false, unsigned: true
    t.column "pt_dominanttype", "enum('chk_monkey','chk_squirrel','chk_elephant','chk_lion','chk_bear','chk_giraffe')", comment: "Dominant personality type"
    t.column "pt_alternativetype", "enum('chk_monkey','chk_squirrel','chk_elephant','chk_lion','chk_bear','chk_giraffe')", comment: "Alternative personality type"
    t.string "pt_tieparams", limit: 100, default: "foo", null: false
    t.index ["lsd_users_id"], name: "lsd_users_id"
  end

  create_table "lsd_presses", id: :integer, default: nil, charset: "utf8mb3", comment: "table with what press is saying", force: :cascade do |t|
    t.string "p_title", limit: 50, null: false
    t.text "p_description", null: false
    t.string "p_logo", limit: 50, null: false
    t.string "p_link", limit: 100, null: false
    t.integer "p_stars", null: false
    t.date "p_date", null: false
    t.integer "p_flag", limit: 1, default: 0, null: false, comment: "1:home 0:no home"
  end

  create_table "lsd_resourcecommissions", id: { type: :bigint, unsigned: true }, charset: "latin1", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.bigint "lsd_checklists_id", null: false, unsigned: true
    t.text "resource", null: false
    t.string "name", default: "foo", null: false
    t.string "link", null: false
    t.timestamp "creationdate", null: false
    t.date "updatedate"
  end

  create_table "lsd_resources", charset: "latin1", force: :cascade do |t|
    t.bigint "lsd_checklists_id", null: false
    t.string "name", default: "foo", null: false, collation: "utf8mb3_general_ci"
    t.string "resource", null: false, comment: "URI del recurso asociado"
    t.integer "sponsor", limit: 2, default: 0, null: false
    t.index ["lsd_checklists_id"], name: "checklist"
  end

  create_table "lsd_resourcesfunies", charset: "latin1", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.string "resource", null: false, comment: "URI del recurso asociado"
    t.integer "sponsor", limit: 2, default: 0, null: false
    t.string "name", default: "foo", null: false
  end

  create_table "lsd_scorefactortips", charset: "utf8mb3", force: :cascade do |t|
    t.bigint "lsd_checklist_id", null: false
    t.string "sft_brieftip_en-US", null: false, collation: "latin1_swedish_ci"
    t.text "sft_tip_en-US", null: false, collation: "latin1_swedish_ci"
    t.string "sft_brieftip_es-MX", null: false, collation: "latin1_swedish_ci"
    t.text "sft_tip_es-MX", null: false, collation: "latin1_swedish_ci"
    t.index ["lsd_checklist_id"], name: "checklist"
  end

  create_table "lsd_simonclarities", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "sc_week", null: false
    t.string "sc_article_name", limit: 150, null: false
    t.text "sc_article_txt", null: false
    t.column "lang", "enum('en-US','es-MX')", null: false
    t.integer "default_clarity", limit: 1, default: 0, null: false, comment: "define if the message is a default one"
  end

  create_table "lsd_simoncomments", id: { type: :bigint, unsigned: true }, charset: "latin1", comment: "InnoDB free: 26624 kB; (`lsd_decisions_id`) REFER `LSD_devel", force: :cascade do |t|
    t.bigint "lsd_users_id", null: false, unsigned: true
    t.string "sc_publicname", null: false, collation: "utf8mb3_general_ci"
    t.text "sc_message", null: false, collation: "utf8mb3_general_ci"
    t.string "state", default: "active", null: false, collation: "utf8mb3_general_ci", comment: "pending->active->suspended"
    t.timestamp "sc_creationdate", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "sc_updatedate", precision: nil
    t.integer "sc_ownersimon", limit: 2, default: 0, null: false, comment: "1->owner,0->no_owner"
    t.string "locale", limit: 10, default: "en-US", null: false, collation: "utf8mb3_general_ci"
  end

  create_table "lsd_simonmessages", id: { type: :integer, limit: 1, unsigned: true }, charset: "latin1", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "show", limit: 1, default: 0, null: false, unsigned: true
    t.text "en-US", collation: "utf8mb3_general_ci"
    t.text "es-MX", collation: "utf8mb3_general_ci"
  end

  create_table "lsd_simonpolls", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.string "sp_name", limit: 150, null: false
    t.column "sp_language", "enum('es-MX','en-US')", null: false
    t.string "sp_pollcode", limit: 200, null: false
    t.integer "sp_home_flag", limit: 1, default: 0, null: false, unsigned: true
  end

  create_table "lsd_simontips", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.text "st_tip", null: false, collation: "latin1_swedish_ci"
    t.column "lang", "enum('en-US','es-MX')", default: "en-US", null: false, collation: "latin1_swedish_ci"
  end

  create_table "lsd_testimonials", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", comment: "testimonials", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.text "t_testimonial", null: false
    t.integer "t_flag", limit: 1, default: 0, null: false, comment: "1:home, 0:general"
    t.column "lang", "enum('en-US','es-MX')", null: false
    t.string "t_author", limit: 60
  end

  create_table "lsd_userprofiles", id: { type: :bigint, unsigned: true, default: nil }, charset: "utf8mb3", force: :cascade do |t|
    t.string "up_publicname"
    t.string "up_firstname", limit: 50
    t.string "up_lastname", limit: 50
    t.column "up_language", "enum('en-US','es-MX')", default: "en-US", null: false
    t.string "up_countrycode", limit: 50, default: "opt_country_united_states", null: false, comment: "user country code"
    t.string "up_postalcode", limit: 10, comment: "user postal code... if up_city is null this field must have a value"
    t.string "up_city", limit: 100, comment: "user city. if up_postalcode is null this field must have a value"
    t.string "up_gender", limit: 17, default: "No-specified", comment: "user gender (Female/Male,No-specified)"
    t.date "up_birthday", default: "1900-01-01", null: false, comment: "user birthday (year, month, day)"
    t.string "up_maritalstatus", limit: 50, comment: "user marital status"
    t.string "up_income", limit: 50, comment: "user income range"
    t.string "up_education", limit: 100, comment: "user education level"
    t.string "up_collegeyear", limit: 100
    t.string "up_occupation", limit: 100, comment: "user actual occupation"
    t.string "up_question", limit: 100, comment: "user selected question for remembering the password"
    t.string "up_answers", comment: "answer for the selected question"
    t.integer "up_panelparticipate", limit: 1, default: 2, null: false
    t.string "up_promo_code", limit: 10
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_lsd_userprofiles_on_deleted_at"
  end

  create_table "lsd_users", id: { type: :bigint, unsigned: true }, charset: "utf8mb3", force: :cascade do |t|
    t.string "login", limit: 100, null: false
    t.string "user_password", limit: 100, null: false
    t.string "salt", limit: 100, null: false
    t.string "user_email", limit: 100
    t.string "user_picture", limit: 6, default: "", comment: "user picture file extension. Picture is equal to id.ext"
    t.column "user_lang", "enum('en-US','es-MX')", default: "en-US", null: false, comment: "predefined user language"
    t.column "user_role", "enum('General','Partner','Admin')", default: "General", null: false, comment: "user role"
    t.column "user_hearaboutus", "enum('opt_hear_about_us_email','opt_hear_about_us_friend','opt_hear_about_us_other','opt_hear_about_us_webadvertising','opt_hear_about_us_tradeshow','opt_hear_about_us_article','opt_hear_about_us_searchengine','opt_hear_about_us_printadvertising','opt_hear_about_us_iphone','opt_hear_about_us_telephone','opt_hear_about_facebook')", null: false
    t.timestamp "user_creationdate", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "user_activationdate", precision: nil
    t.datetime "user_updatedate", precision: nil
    t.column "user_sectioncomeback", "enum('lsd_lifeprofiles','lsd_goals','lsd_currentsituations','lsd_personalitytypes','lsd_favoriteactivities','lsd_decisionstyles')", default: "lsd_lifeprofiles", null: false
    t.string "activationcode"
    t.string "state", default: "active", null: false, comment: "pending->active->suspended"
    t.string "remember_token", limit: 250
    t.datetime "remember_token_expires_at", precision: nil
    t.integer "user_activation_notification_count", default: 0, null: false, comment: "cuenta el numero de emails de activacion que envia", unsigned: true
    t.string "facebook_user_id", limit: 100
    t.datetime "blocked_at"
    t.datetime "deleted_at"
    t.string "stripe_customer_id"
    t.index ["blocked_at"], name: "index_lsd_users_on_blocked_at"
    t.index ["deleted_at"], name: "index_lsd_users_on_deleted_at"
    t.index ["login"], name: "user_login", unique: true
    t.index ["state", "blocked_at"], name: "index_lsd_users_on_state_and_blocked_at"
  end

  create_table "payment_plans", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "interval", null: false
    t.integer "price_cents", null: false
    t.string "currency", limit: 3, null: false
    t.string "stripe_price_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["stripe_price_id"], name: "index_payment_plans_on_stripe_price_id", unique: true
  end

  create_table "payments", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "lsd_user_id", null: false, unsigned: true
    t.integer "amount"
    t.string "currency"
    t.string "status"
    t.string "stripe_checkout_session_id", null: false
    t.string "stripe_payment_intent_id"
    t.json "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "payment_plan_id", null: false
    t.index ["lsd_user_id"], name: "fk_payments_lsd_users"
    t.index ["payment_plan_id"], name: "index_payments_on_payment_plan_id"
    t.index ["stripe_checkout_session_id"], name: "index_payments_on_stripe_checkout_session_id", unique: true
  end

  add_foreign_key "lsd_checklists_factorlists", "lsd_checklists", column: "lsd_checklists_id", name: "cf_checklist_fk", on_delete: :cascade
  add_foreign_key "lsd_checklists_factorlists", "lsd_factorlists", name: "cf_factorlist_fk", on_delete: :cascade
  add_foreign_key "lsd_currentsituations", "lsd_users", column: "lsd_users_id", name: "lsd_currentsituations_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_decisionactionplans", "lsd_decisions", column: "lsd_decisions_id", name: "lsd_decisionactionplans_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_decisionalternatives", "lsd_decisions", column: "lsd_decisions_id", name: "da_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionfactors", "lsd_decisions", column: "lsd_decisions_id", name: "df_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionlifematches", "lsd_decisionalternatives", name: "dlm_alternative", on_delete: :cascade
  add_foreign_key "lsd_decisionlifematches", "lsd_decisions", column: "lsd_decisions_id", name: "dlm_decision", on_delete: :cascade
  add_foreign_key "lsd_decisionlikes", "lsd_decisions", column: "lsd_decisions_id", name: "lsd_decisionlikes_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_decisionmatchactivities", "lsd_decisionalternatives", column: "lsd_decisionalternatives_id", name: "dma_alternative_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionmatchactivities", "lsd_decisions", column: "lsd_decisions_id", name: "dma_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionmatchgoals", "lsd_decisions", column: "lsd_decisions_id", name: "dmg_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionmatchpersonalities", "lsd_decisions", column: "lsd_decisions_id", name: "dmp_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionmatchsituations", "lsd_decisions", column: "lsd_decisions_id", name: "dms_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionpointofviews", "lsd_decisionalternatives", column: "lsd_decisionalternatives_id", name: "dpv_alternative", on_delete: :cascade
  add_foreign_key "lsd_decisionpointofviews", "lsd_decisions", column: "lsd_decisions_id", name: "dpv_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisions", "lsd_users", column: "lsd_users_id", name: "lsd_decisions_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_decisionscorefactors", "lsd_decisionalternatives", column: "lsd_decisionalternatives_id", name: "dsf_alternative", on_delete: :cascade
  add_foreign_key "lsd_decisionscorefactors", "lsd_decisions", column: "lsd_decisions_id", name: "dsf_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_decisionstyles", "lsd_users", column: "lsd_users_id", name: "lsd_decisionstyles_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_favoriteactivities", "lsd_users", column: "lsd_users_id", name: "lsd_favoriteactivities_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_goals", "lsd_users", column: "lsd_users_id", name: "lsd_goals_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_lifeprofilehistories", "lsd_decisions", column: "lsd_decisions_id", name: "lph_decision_fk", on_delete: :cascade
  add_foreign_key "lsd_personalitytypes", "lsd_users", column: "lsd_users_id", name: "lsd_personalitytypes_ibfk_1", on_delete: :cascade
  add_foreign_key "lsd_userprofiles", "lsd_users", column: "id", name: "id_fk", on_delete: :cascade
  add_foreign_key "payments", "lsd_users", name: "fk_payments_lsd_users"
  add_foreign_key "payments", "payment_plans"
end
