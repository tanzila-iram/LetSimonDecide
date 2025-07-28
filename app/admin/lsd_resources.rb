ActiveAdmin.register LsdResource do
  belongs_to :lsd_checklist, optional: true

  # we still permit sponsor (so it can be set behind the scenes),
  # but we simply won't show it in the UI
  permit_params :lsd_checklists_id, :name, :resource, :sponsor

  controller do
    def scoped_collection
      super.includes(:lsd_checklist)
    end
  end

  # INDEX
  index title: "Checklist Resources" do
    selectable_column
    id_column

    column :resource do |r|
      url = r.resource =~ /\Ahttps?:\/\// ? r.resource : "http://#{r.resource}"
      link_to url, url, target: "_blank", rel: "noopener"
    end

    column :name

    column "Decision Type" do |d|
      if (chk = d.lsd_checklist)
        # use your humanized #locale method instead of the raw ID
        link_to chk.locale, admin_lsd_checklist_path(chk)
      else
        status_tag "Orphaned", :warning
      end
    end

    actions
  end

  # SHOW
  show do
    attributes_table title: "Resource Details" do
      row("Decision Type") do |r|
        chk = r.lsd_checklist
        link_to chk.locale, admin_lsd_checklist_path(chk)
      end

      row :name

      row :resource do |r|
        url = r.resource =~ /\Ahttps?:\/\// ? r.resource : "http://#{r.resource}"
        link_to url, url, target: "_blank", rel: "noopener"
      end

      # note: no row :sponsor here
    end
  end

  # FILTERS
  filter :name
  filter :lsd_checklists_id,
         as: :select,
         label: "Decision Type",
          collection: -> {
         LsdChecklist.list_all(I18n.locale.to_s)
                     .map { |chk| [chk.locale, chk.id] }
       }

  # FORM
  form do |f|
    f.inputs "Resource Details" do
      grouped = LsdChecklist
                    .list_all(I18n.locale.to_s)
                    .group_by(&:category_key)
                    .map do |category_key, checks|
          group_label = category_key
                          .sub(/^opt_/, "")
                          .tr("_", " ")
                          .split
                          .map(&:capitalize)
                          .join(" ") + " Decisions"

          option_pairs = checks.map { |c| [ c.locale, c.id ] }
          [ group_label, option_pairs ]
        end

        f.input :lsd_checklists_id,
                label:       "Decision Checklist",
                as:          :select,
                collection:  grouped,
                include_blank: false,
                required:    true

      f.input :name
      f.input :resource ,label: "Resource URL"
      # no sponsor field here
    end
    f.actions
  end
end
