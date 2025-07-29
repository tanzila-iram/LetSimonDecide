ActiveAdmin.register LsdAlternative do
  
  controller do
    def scoped_collection
      super.includes(:lsd_checklist)
    end
  end
    permit_params :en_us, :es_mx, :status, :lsd_checklists_id

    index do
      selectable_column
      id_column

      column "Alternatives", :en_us
       column "Decision Type" do |alt|
      if (chk = alt.lsd_checklist)
        # use your humanized #locale method instead of the raw ID
        link_to chk.locale, admin_lsd_checklist_path(chk)
      else
        status_tag "Orphaned", :warning
      end
    end

      actions
    end

     # ————— Filters —————
     filter :id,             as: :numeric, label: "Alternative ID"
     filter :en_us,          as: :string,  label: "Alternative"
     filter :lsd_checklist,
       as:         :select,
       collection: -> {
         # use list_all so you get locale + proper order
         LsdChecklist.list_all(I18n.locale.to_s)
                     .map { |chk| [chk.locale, chk.id] }
       },
       label:      "Decision Type"

    form do |f|
      f.inputs do
        # Build grouped choices from your list_all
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

        f.input :en_us,   label: "Add Alternative in English", required: true
        f.input :es_mx,   label: "Add Alternative in Spanish", required: true
      end
      f.actions
    end
    # ————— Show Page —————
    show title: proc { |alt| alt.en_us } do
      attributes_table do
        row("Checklist ID") do |alt|
          link_to "##{alt.lsd_checklist.id}", admin_lsd_checklist_path(alt.lsd_checklist)
        end
        row("Alternative")           { |alt| alt.en_us }
        row("Decision Type Key")         { |alt| alt.lsd_checklist.key }
        row("Decision Category key") { |alt| alt.lsd_checklist.category_key }
      end
    end
  end
