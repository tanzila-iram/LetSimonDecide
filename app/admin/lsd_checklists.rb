# app/admin/lsd_checklists.rb
ActiveAdmin.register LsdChecklist do
  menu priority: 4
  menu label: "Decision Types"
  permit_params :key, :decision_category_id,
                 translation_attributes: [:"es-MX", :"en-US"]

  localized_labels = LsdChecklist.localized_labels(I18n.locale.to_s)

   # 2) Build a translation record so the form isn’t nil
  controller do
    def scoped_collection
      super.includes(:decision_category, :translation)
    end

    def new
      @resource = LsdChecklist.new
      @resource.build_translation if @resource.respond_to?(:build_translation)
      super
    end

    def edit
      resource.build_translation if resource.respond_to?(:build_translation) && !resource.translation
      super
    end
  end
  
  index title: "All Decision Types" do
    selectable_column
    id_column

     # 1) Preload both translation maps
    types = LsdChecklist
              .list_all(I18n.locale.to_s)
              .map { |c| [c.id, c.locale] }
              .to_h

    categories = LsdChecklist
                   .category_options(I18n.locale.to_s)
                   .map { |label, key| [key, label] }
                   .to_h

    # 2) For each row, just pull its own value
    column "Decision Type" do |chk|
      types[chk.id].presence ||
        chk.key.sub(/^opt_/, '').tr('_',' ').titleize
    end

    column "Decision Category" do |chk|
      chk.decision_category&.localized_name(I18n.locale)
    end

    column :created_at
    column :updated_at

    end
    # ← NEW: show the state as a status tag
    column "Status" do |chk|
      status_tag(chk.state == 1 ? "Active" : "Inactive")
    end
    
    actions
  end

  filter :id, label: "ID"
  filter :key, as: :string, label: "Decision Type Key"
  filter :decision_category,
  as: :select,
  collection: proc { LsdDecisionCategory.all.map { |cat| [cat.localized_name(I18n.locale), cat.id] } },
  label: "Decision Category"
  filter :state,
         as: :select,
         label: "Status",
         collection: LsdChecklist::STATE_OPTIONS,
              include_blank: false

    show title: proc { |chk|
      # use the localized name (fallback to key)
      LsdChecklist.localized_labels(I18n.locale.to_s)[chk.id] || chk.key
    } do
      # build lookup hashes once
      types      = LsdChecklist.localized_labels(I18n.locale.to_s)
      categories = LsdChecklist
                    .category_options(I18n.locale.to_s)
                    .map { |label, key| [key, label] }
                    .to_h

    attributes_table do
      row :id
      row("Decision Type")     { |chk| chk.key }
      row("Decision Category") { |chk| chk.decision_category&.localized_name(I18n.locale) }
      row("Status") do |chk|
        chk.state == 1 ? "Active" : "Inactive"
      end

    end

    panel "Alternatives" do
      table_for lsd_checklist.lsd_alternatives do
        column :id
        column("Alternative") { |alt| alt.en_us }
        column("Actions") do |alt|
          safe_join([
            link_to("View", admin_lsd_alternative_path(alt)),
            link_to("Edit", edit_admin_lsd_alternative_path(alt)),
            link_to("Delete", admin_lsd_alternative_path(alt),
                    method: :delete, data: { confirm: "Are you sure?" })
          ], " | ")
        end
      end
      div do
        link_to "New Alternative",
          new_admin_lsd_alternative_path(
            lsd_alternative: { lsd_checklists_id: lsd_checklist.id }
          ),
          class: "button"
      end
    end

    panel "Factors" do
      table_for lsd_checklist
                  .lsd_checklists_factorlists
                  .includes(:lsd_factorlist) do |join_records|
        # 2) show the actual LsdFactorlist ID
        column("Factor ID") do |join|
          join.lsd_factorlist.id
        end

        # 3) show & link the factor’s name
        column("Factors") do |join|
          fl = join.lsd_factorlist
          link_to fl.send(:"en-US"), admin_lsd_factorlist_path(fl)
        end
        # 3) Factor Categories (now with the block arg `j`)
        column("Factor Categories") do |j|
          fl = j.lsd_factorlist

          # cache English names once
          @category_names ||= LsdFactorCategory.pluck(:id, :"en-US").to_h

          ids = fl.lsd_factorcategories_ids.to_s
                  .split(',')
                  .map(&:strip)
                  .map(&:to_i)
                  .uniq

          names = ids.map { |id| @category_names[id] }.compact
          safe_join(names, tag(:br))
        end

        # 4) actions on the join (remove) and on the factor itself
        column("Actions") do |join|
          fl = join.lsd_factorlist
          safe_join([
            link_to("View Factor", admin_lsd_factorlist_path(fl)),
            link_to("Edit Factor", edit_admin_lsd_factorlist_path(fl)),
            # removes the join record, not the factor
            link_to("Remove from Checklist",
                    admin_lsd_checklists_factorlist_path(join),
                    method: :delete,
                    data: { confirm: "Are you sure you want to un-attach this factor?" })
          ], " | ")
        end
      end

      div do
        # instead of new_admin_lsd_checklists_factorlist, open new factor form
        # passing the current checklist into checklist_ids so it’s pre-checked:
        link_to "Add New Factor",
                new_admin_lsd_factorlist_path(
                  lsd_factorlist: { checklist_ids: [ lsd_checklist.id ] }
                ),
                class: "button"
      end
    end

    panel "Resources" do
      table_for lsd_checklist.lsd_resources.order(:name) do
        column :id
        column :name
        column :resource do |r|
          url = r.resource =~ %r{\Ahttps?://} ? r.resource : "http://#{r.resource}"
          link_to url, url, target: "_blank", rel: "noopener"
        end
        column "Actions" do |r|
          safe_join([
            link_to("View",  admin_lsd_resource_path(r)),
            link_to("Edit",  edit_admin_lsd_resource_path(r)),
            link_to("Delete",
                    admin_lsd_resource_path(r),
                    method: :delete,
                    data:   { confirm: "Really delete this resource?" })
          ], " | ")
        end
      end

      div do
        link_to "New Resource",
                new_admin_lsd_resource_path(
                  lsd_resource: { lsd_checklists_id: lsd_checklist.id }
                ),
                class: "button"
      end
    end

  end

  form title: proc { |chk| chk.new_record? ? "New Decision Checklist" : "Edit Decision Checklist" } do |f|
    f.inputs "Checklist Details" do
      f.input :key, 
              label: "Decision Type (English)",
              input_html: { 
                id: "lsd_checklist_key",
              }
      
      f.semantic_fields_for :translation do |t|
        t.input :"en-US", 
                as: :hidden, 
                input_html: { id: "translation_en_us" }
        t.input :"es-MX",
          label: "Decision Type (Spanish)",
          input_html: {
            value: f.object.new_record? ? "" : t.object.try(:"es-MX")
          }
      end
      
      div style: 'display: flex; align-items: center; flex-wrap: wrap; margin-bottom: 20px; margin-left: 365px;
         margin-top: 10px;' do
        f.input :decision_category_id,
          label: false,
          as: :select,
          collection: LsdDecisionCategory.all.map { |cat| [cat.localized_name(I18n.locale), cat.id] },
          prompt: "Select Decision Category",
          wrapper_html: { style: ' min-width: 200px;' }
        
          span "OR", style: 'margin: 0 15px; font-weight: 501;'
        div style: 'margin-bottom: 0;' do
          link_to "➕ Add New Decision Category", 
                  new_admin_lsd_decision_category_path, 
                  class: "button"
        end
      end
      
      # ← NEW: let admins toggle Active/Inactive
      f.input :state,
              label: "Status",
              as: :select,
              collection: LsdChecklist::STATE_OPTIONS,
              include_blank: false                      
    end
    f.actions
  end
end
