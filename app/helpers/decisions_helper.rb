module DecisionsHelper
  def best_alternative(decision)
    return "<span class='text-muted'>No decision available</span>".html_safe if decision.nil?
    
    alternatives = LsdDecisionalternative.where(lsd_decisions_id: decision.id)
                                        .pluck(:id, :da_name)
                                        .to_h

    if decision.d_bestoption > 0
      alternatives[decision.d_bestoption] || 
      alternatives[decision.d_bestoption.to_s] ||
      "<span class='text-warning'>Unknown alternative (ID: #{decision.d_bestoption})</span>".html_safe
    else
      "<span class='bold'>#{t('section.My_Decisions.txt_upps_tie')}</span>".html_safe
    end
  end
end