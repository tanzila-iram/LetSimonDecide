module PagesHelper
  def decision_type_url_name(decision, check_names)
    if decision.lsd_checklist_id > 0
      check_names[decision.lsd_checklist_id]
    else
      decision.d_language == "en-US" ? "help-me-decide" : "ayudame-a-decidir"
    end
  end
end