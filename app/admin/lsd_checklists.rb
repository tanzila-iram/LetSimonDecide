# app/admin/lsd_checklists.rb
ActiveAdmin.register LsdChecklist do
  menu priority: 4
  menu label: "Decision Types"
  permit_params :key, :category_key,
                 translation_attributes: [:"es-MX", :"en-US"]

  localized_labels = LsdChecklist.localized_labels(I18n.locale.to_s)

   # 2) Build a translation record so the form isn’t nil
  controller do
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

    column "Decision Type" do |chk|
      chk.key.to_s
        .sub(/^opt_/, '')      # drop the “opt_” prefix
        .tr('_', ' ')          # underscores → spaces
        .titleize              # capitalize each word
    end

    column "Decision Category" do |chk|
      chk.category_key.to_s
        .sub(/^opt_/, '')
        .tr('_', ' ')
        .titleize
    end
    column :created_at
    column :updated_at

    actions
  end

  filter :key, as: :string, label: "Decision Type Key"
  filter :category_key, as: :string, label: "Category Type Key"

  show title: proc { |chk| chk.key } do
    attributes_table do
      row :id
      row("Decision Type")     { |chk| chk.key }
      row("Decision Category") { |chk| chk.category_key }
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
        column("Factor Name") do |join|
          fl = join.lsd_factorlist
          link_to fl.send(:"en-US"), admin_lsd_factorlist_path(fl)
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
      
      f.input :category_key, label: "Decision Category",
                            as: :select,
                            collection: LsdChecklist.category_options(I18n.locale.to_s),
                            prompt: "Select Decision Category"
    end
    f.actions
  end
end
