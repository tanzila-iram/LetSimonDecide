ActiveAdmin.register LsdChecklistsFactorlist do
  menu false
  belongs_to :lsd_checklist, optional: true
  permit_params :lsd_checklists_id, :lsd_factorlist_id

  # — teach AA how to find a row by “123_456” —
  controller do
    def find_resource
      checklist_id, factor_id = params[:id].to_s.split("_")
      resource_class.find_by!(
        lsd_checklists_id:  checklist_id,
        lsd_factorlist_id:  factor_id
      )
    end

    # — override destroy so it sends you back to the checklist show —
    def destroy
      join = find_resource
      parent = join.lsd_checklist

      join.destroy
      redirect_to admin_lsd_checklist_path(parent),
                  notice: "Factor was successfully removed from checklist."
    end
  end

  form do |f|
    f.inputs do
      if params[:lsd_checklist_id]
        f.input :lsd_checklists_id,
                as:        :hidden,
                input_html: { value: params[:lsd_checklist_id] }
      else
        f.input :lsd_checklists_id, label: "Checklist"
      end

      f.input :lsd_factorlist_id,
              label:      "Factor",
              as:         :select,
              collection: LsdFactorlist.all.map { |fl|
                             [ fl.send(:"en-US"), fl.id ]
                           }
    end
    f.actions
  end
end
