ActiveAdmin.register LsdFactorlist do
  menu label: "Factor Lists"

  # allow the real database columns (incl. hyphenated ones via alias_attribute)
  permit_params :"en-US", :"es-MX", factorcategory_ids: [],
                checklist_ids: []

  # Add scopes for eager loading
  controller do
    def scoped_collection
      super.includes(:checklists)
    end
  end

  # Index page with optimized queries
  index title: "All Factor Lists" do
    selectable_column
    id_column

    column "Factors", :"en-US"

    # Optimized Factor Categories column
    column "Factor Categories" do |fl|
      # Pre-load all category names in a single query
      @category_names ||= LsdFactorCategory.pluck(:id, :"en-US").to_h
      
      # Parse CSV of IDs and map to names
      names = fl.lsd_factorcategories_ids.to_s
                .split(',')
                .map(&:strip)
                .map(&:to_i)
                .uniq
                .filter_map { |id| @category_names[id] }

      safe_join(names, tag(:br))
    end

    # Optimized Decision Types column (already using includes)
    column "Decision Types" do |fl|
      safe_join(
        fl.checklists
          .sort_by { |c| [c.category_key, c.key] }
          .map { |c| link_to c.locale, admin_lsd_checklist_path(c) },
        tag(:br)
      )
    end

    actions
  end

  # Filters
  filter :"en-US", label: "Factor"
  filter :checklists, label: "Decision Type", as: :select, 
         collection: -> {
         # use list_all so you get locale + proper order
         LsdChecklist.list_all(I18n.locale.to_s)
                     .map { |chk| [chk.locale, chk.id] }
       },
       label:      "Decision Type"

  # Show page with optimized queries
  show title: proc { |fl| fl.send(:"en-US") } do
    attributes_table do
      row :id
      row("Factor") { |fl| fl.send(:"en-US") }

      row("Factor Categories") do |fl|
        # Single query to get all category names
        ids = fl.lsd_factorcategories_ids.to_s
                .split(',')
                .map(&:strip)
                .map(&:to_i)
                .uniq

        names = LsdFactorCategory.where(id: ids).pluck(:"en-US")
        safe_join(names, tag(:br))
      end

      row("Decision Types") do |fl|
        # Use includes in controller for this to work efficiently
        safe_join(
          fl.checklists.map { |c|
            link_to c.locale, admin_lsd_checklist_path(c)
          },
          tag(:br)
        )
      end
    end
  end

  # Form
  form do |f|
    f.semantic_errors
    f.inputs "Factor List Details" do
      f.input :"en-US", label: "Add Factor in English", required: true
      f.input :"es-MX", label: "Add Factor in Spanish", required: true
      
      # ────────────────────────────────────────────────────
      # 1) Factor Categories
      f.li do
        content_tag(:fieldset) do
          content_tag(:legend, "Factor Categories", 
                      style: "background-color: #6c757d; 
                              color: white; 
                              padding: 8px 16px; 
                              border-radius: 4px; 
                              font-weight: bold; 
                              border: none; 
                              font-size: 14px;") +
          content_tag(:div,
                      style: "display: grid;
                              grid-template-columns: repeat(6, 1fr);
                              gap: 0px;
                              margin-top: 8px;") do

            selected = f.object.factorcategory_ids

           LsdFactorCategory.all
            .sort_by { |cat| cat.send(:"en-US").to_s.downcase }
            .map do |cat|
              content_tag(:label,
                          style: "display: flex;
                                  align-items: center;
                                  gap: 4px;
                                  white-space: nowrap;") do
                check_box_tag(
                  "lsd_factorlist[factorcategory_ids][]",
                  cat.id,
                  selected.include?(cat.id)
                ) +
                cat.send(:"en-US")
              end
            end.join.html_safe

          end
        end
      end

      # ────────────────────────────────────────────────────
      # 2) Separator Line
      f.li do
        content_tag(:div, "", 
                    style: "height: 1px; 
                            background-color: #ccc; 
                            margin: 20px 0; 
                            border: none;")
      end

      # ────────────────────────────────────────────────────
      # 3) Decision Types
      f.li do
        content_tag(:fieldset) do
          content_tag(:legend, "Attach to Decision Types", 
                      style: "background-color: #6c757d; 
                              color: white; 
                              padding: 8px 16px; 
                              border-radius: 4px; 
                              font-weight: bold; 
                              border: none; 
                              font-size: 14px;") +
          content_tag(:div,
                      style: "display: grid;
                              grid-template-columns: repeat(5, 1fr);
                              gap: 0px;
                              margin-top: 8px;") do

            selected = f.object.checklist_ids

            LsdChecklist.list_all(I18n.locale.to_s).map do |chk|
              content_tag(:label,
                          style: "display: flex;
                                  align-items: center;
                                  gap: 4px;
                                  white-space: nowrap;") do
                check_box_tag(
                  "lsd_factorlist[checklist_ids][]",
                  chk.id,
                  selected.include?(chk.id)
                ) + chk.locale
              end
            end.join.html_safe
          end
        end
      end
    end
    f.actions
  end

  # Additional controller methods for further optimization
  controller do
    def scoped_collection
      super.includes(:checklists)
    end

    def show
      @lsd_factorlist = resource.class.includes(:checklists).find(params[:id])
    end

    # Optional: Add caching for frequently accessed data
    def index
      @category_names = Rails.cache.fetch("lsd_factor_categories_names", expires_in: 1.hour) do
        LsdFactorCategory.pluck(:id, :"en-US").to_h
      end
      super
    end
  end
end
