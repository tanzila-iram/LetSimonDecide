namespace :lsd do
  desc "Assign decision_category_id to checklists (no CSV)"
  task assign_decision_categories: :environment do
    # Mapping: checklist key => category en_US name
    assignments = {
      "Decide on a car" => "Purchase Decisions",
      "opt_choosing_business_partner" => "Work Business Decisions",
      "opt_choosing_college" => "Education Decisions",
      "opt_choosing_job_candidate" => "Work Business Decisions",
      "opt_choosing_job_offer" => "Work Business Decisions",
      "opt_choosing_mayor" => "Education Decisions",
      "opt_choosing_a_political_candidate" => "Life Family Friends Decisions",
      "opt_choosing_political_party" => "Life Family Friends Decisions",
      "opt_choosing_presidential_candidate" => "Life Family Friends Decisions",
      "opt_choosing_private_school" => "Education Decisions",
      "opt_choosing_school_for_your_children" => "Education Decisions",
      "opt_choosing_significant_other" => "Relationships Family Decisions",
      "opt_choosing_sport_ti_play" => "Leisure Decisions",
      "opt_choosing_vacation" => "Leisure Decisions",
      "opt_choosing_investment" => "Financial Decisions",
      "opt_choosing_health_insurance" => "Health Decisions",
      "opt_choosing_housing" => "Purchase Decisions",
      "opt_choosing_buy_hold_sell" => "Financial Decisions",
      "opt_choosing_where_live" => "Life Family Friends Decisions",
      "opt_choosing_whether_get_married" => "Relationships Family Decisions",
      "opt_choosing_whether_stay_us_return_home" => "Life Family Friends Decisions",
      "opt_should_i_buy_health_insurance" => "Health Decisions",
      "opt_should_i_get_divorce" => "Relationships Family Decisions",
      "opt_should_i_quit_my_job" => "Work Business Decisions",
      "opt_should_i_stay_or_should_go" => "Life Family Friends Decisions",
      "opt_should_i_undergo_surgery" => "Health Decisions",
      "opt_should_i_invest_in_the_stock_market" => "Financial Decisions",
      "opt_should_i_buy_sell_keep_my_house" => "Purchase Decisions",
      "opt_should_i_downsize" => "Financial Decisions",
      "opt_should_i_pay_off_my_debt" => "Financial Decisions",
      "opt_should_i_take_out_a_loan" => "Financial Decisions",
      "opt_should_i_go_back_to_school" => "Education Decisions",
      "opt_should_i_lend_money_to_family_friends" => "Financial Decisions",
      "opt_should_i_change_my_career_path" => "Work Business Decisions",
      "opt_should_i_go_to_college" => "Education Decisions",
      "opt_choosing_shipping_company" => "Work Business Decisions",
      "opt_should_i_get_tattoo" => "Life Family Friends Decisions",
      "opt_choosing_phone_carrier" => "Purchase Decisions",
      "opt_should_i_refinance_my_home" => "Financial Decisions",
      "opt_what_should_eliminate_from_my_budget" => "Financial Decisions",
      "opt_should_i_rent_out_my_home" => "Financial Decisions",
      "opt_choosing_world_religion" => "Life Family Friends Decisions",
      "opt_choosing_what_to_do_tonight" => "Leisure Decisions",
      "opt_choosing_an_internship" => "Work Business Decisions",
      "opt_should_i_have_an_affair" => "Relationships Family Decisions",
      "opt_choosing_restaurant" => "Leisure Decisions",
      "opt_should_i_wear_boxers_or_briefs" => "Life Family Friends Decisions",
      "opt_choosing_baby_name_girl" => "Relationships Family Decisions",
      "opt_choosing_baby_name_boy" => "Relationships Family Decisions",
      "opt_should_i_study_abroad" => "Student Decisions",
      "opt_choosing_to_join_a_fraternity_sorority" => "Student Decisions",
      "opt_choosing_to_live_on_campus_or_off_campus" => "Student Decisions",
      "opt_should_i_have_baby" => "Relationships Family Decisions",
      "opt_choosing_a_sorority_fraternity" => "Student Decisions",
      "opt_should_i_go_to_therapy" => "Health Decisions",
      "opt_should_i_go_to_a_public_or_private_college" => "Student Decisions",
      "opt_should_i_get_a_part_time_job" => "Student Decisions",
      "opt_choosing_a_roommate" => "Student Decisions",
      "opt_should_i_buy_an_iphone_or_blackberry" => "Purchase Decisions",
      "opt_choosing_a_study_abroad_program" => "Student Decisions",
      "opt_choosing_a_meal_plan" => "Student Decisions",
      "opt_choosing_a_pet" => "Purchase Decisions",
      "opt_should_i_quit_smoking" => "Health Decisions",
      "opt_should_i_get_plastic_surgery" => "Health Decisions",
      "opt_choosing_a_tennis_racquet" => "Purchase Decisions",
      "opt_choosing_running_shoes" => "Purchase Decisions",
      "opt_choosing_golf_clubs" => "Purchase Decisions",
      "opt_choosing_a_baseball_glove" => "Purchase Decisions",
      "opt_choosing_a_bicycle" => "Purchase Decisions",
      "opt_choosing_a_doctor" => "Health Decisions",
      "opt_choosing_a_gym" => "Health Decisions",
      "opt_should_i_relocate_with_my_company" => "Work Business Decisions",
      "opt_choosing_how_to_care_for_my_parents" => "Relationships Family Decisions",
      "opt_choosing_a_computer" => "Purchase Decisions",
      "opt_should_i_move_in_with_my_significant_other" => "Relationships Family Decisions",
      "opt_should_i_retire" => "Work Business Decisions",
      "opt_choosing_a_dog_breed" => "Purchase Decisions",
      "opt_choosing_a_graduate_school" => "Education Decisions",
      "opt_should_i_try_a_long_distance_relationship" => "Relationships Family Decisions",
      "opt_choosing_what_to_wear_tonight" => "Leisure Decisions",
      "opt_should_i_homeschool" => "Education Decisions",
      "opt_should_i_ask_him_or_her_out" => "Relationships Family Decisions",
      "opt_should_i_try_online_dating" => "Relationships Family Decisions",
      "opt_should_i_tell_him_or_her_how_i_feel" => "Relationships Family Decisions",
      "opt_should_i_dump_him_or_her" => "Relationships Family Decisions",
      "opt_choosing_where_to_go_on_a_date" => "Leisure Decisions",
      "opt_should_i_get_back_together_with_my_ex" => "Relationships Family Decisions",
      "opt_what_should_i_be_for_halloween" => "Leisure Decisions",
      "opt_should_i_go_to_graduate_school" => "Education Decisions",
      "opt_should_i_buy_a_laptop_or_desktop_computer" => "Purchase Decisions",
      "opt_choosing_how_to_lose_weight" => "Health Decisions",
      "opt_should_i_date_in_the_office" => "Work Business Decisions",
      "opt_what_should_i_do_for_thanksgiving" => "Leisure Decisions",
      "opt_choosing_an_extracurricular_activity" => "Student Decisions",
      "opt_what_should_i_do_for_my_birthday" => "Leisure Decisions",
      "opt_choosing_a_holiday_gift" => "Leisure Decisions",
      "opt_choosing_what_to_do_for_winter_break" => "Leisure Decisions",
      "opt_should_i_transfer_to_another_college" => "Education Decisions",
      "opt_should_i_get_a_flu_shot" => "Health Decisions",
      "opt_what_should_i_do_for_New_Years" => "Leisure Decisions",
      "opt_what_should_i_do_for_spring_break" => "Leisure Decisions",
      "opt_should_i_come_out_of_the_closet" => "Life Family Friends Decisions",
      "Digital marketing" => "Work Business Decisions",
      "Gym Coaching" => "Health Decisions",
      "Let AI Decisde" => "Work Business Decisions",
      "Decide on cell phone" => "Purchase Decisions",
      "E commerce" => "Work Business Decisions",
      "Decide on yoga" => "Health Decisions",
      "opt_should_i_retire" => "Work Business Decisions"
    }



    updated, missing = 0, 0

    assignments.each do |checklist_key, category_en_us|
      checklist = LsdChecklist.find_by(key: checklist_key)
      category  = LsdDecisionCategory.find_by(en_US: category_en_us)
      if checklist && category
        checklist.update_column(:decision_category_id, category.id)
        updated += 1
        puts "Updated: #{checklist.key} => #{category.en_US}"
      else
        missing += 1
        puts "Missing: #{checklist_key} or category: #{category_en_us}"
      end
    end

    puts "Task finished. Updated: #{updated}, Missing: #{missing}"
  end
end
