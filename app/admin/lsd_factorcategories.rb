ActiveAdmin.register LsdFactorCategory do
  permit_params :key, :"en-US", :"es-MX", :lsd_checklists_ids

  controller do
    def scoped_collection
      super.includes(:checklists)
    end
  end

  index title: "All Factor Categories" do
    selectable_column
    id_column
    column "Factor Category", :"en-US"
    
    # Optimize the decision map building - do it once per request, not per row
    column "Associated Decision Checklists" do |fc|
      @decision_map ||= LsdFactorlist.checklist_map_for_category_ids(collection.pluck(:id))

      @checklist_lookup ||= begin
        all_checklist_ids = collection.flat_map(&:parsed_lsd_checklists_ids)
        all_checklist_ids += @decision_map.values.flatten
        LsdChecklist.where(id: all_checklist_ids.uniq).index_by(&:id)
      end

      direct_ids = fc.parsed_lsd_checklists_ids
      indirect_ids = @decision_map[fc.id] || []
      all_ids = (direct_ids + indirect_ids).uniq

      links = all_ids.map do |chk_id|
        chk = @checklist_lookup[chk_id]
        chk && link_to(chk.locale, admin_lsd_checklist_path(chk))
      end.compact

      safe_join(links, tag(:br))
    end
    
    actions
  end

  filter :id, label: "ID"
  filter :"en-US", label: "Factor Category"

  show title: proc { |fc| fc.key } do
    attributes_table do
      row :id
      row("Factor Category") { |fc| fc.key }
      
      row "Associated Decision Checklists" do |fc|
        # Optimize for show page too
        ids = fc.lsd_checklists_ids
                .to_s
                .split(",")
                .map(&:strip)
                .reject(&:blank?)
                .map(&:to_i)
                .reject(&:zero?)
        
        checklists = LsdChecklist.where(id: ids)
        
        links = checklists.map do |chk|
          link_to chk.key.presence || "Checklist ##{chk.id}", admin_lsd_checklist_path(chk)
        end
        
        safe_join(links, ", ")
      end
    end
  end

  form do |f|
    f.inputs "Factor Category Details" do
      f.input :key,
              label: "Factor Category",
              input_html: {
                value: f.object.key.to_s
                         .sub(/^txt_subtitle_/, "")
                         .tr("_", " ")
                         .split.map(&:capitalize).join(" ")
              }

        grouped_collection = LsdChecklist.grouped_for_select

      f.input :lsd_checklists_ids,
              as: :select,
              label: "Associated Decision Checklists",
              collection: grouped_collection,
              prompt: "Select Decision"
    end
    
    f.actions
  end
end