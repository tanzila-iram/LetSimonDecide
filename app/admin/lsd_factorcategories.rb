ActiveAdmin.register LsdFactorCategory do
  menu false

  permit_params :key, :"en-US", :"es-MX", :lsd_checklists_ids

   index title: "All Factor Categories" do
    selectable_column
    id_column
    column "Category Name", :"en-US"

    column "Decision Checklist IDs" do |fc|
      # 1) Break the stored string into individual IDs
      ids = fc.lsd_checklists_ids.to_s
               .split(/\s+/)    # split on any whitespace
               .map(&:strip)
               .reject(&:blank?)

      # 2) Lookup those checklists in one go
      checks = LsdChecklist.where(id: ids)

      # 3) Build an array of clickable links
      links = checks.map do |chk|
        link_to "##{chk.id}", admin_lsd_checklist_path(chk)
      end

      # 4) Join with commas (and mark safe)
      safe_join(links, ', ')
    end

    actions
  end

  filter :key
  filter :"en-US", label: "Name (EN)"
  filter :"es-MX", label: "Name (ES)"

  show title: proc { |fc| fc.key } do
    attributes_table do
      row :id
      row :key
      row("Factor Category Name")      { |fc| fc.send(:"en-US") }
      row("Checklist IDs") { |fc| fc.lsd_checklists_ids }
    end
  end

  form do |f|
    f.inputs "Factor Category Details" do
      f.input :key, label: "Category Key"
      f.input :"en-US", label: "Factor CategoryName"
      f.input :lsd_checklists_ids,
              label: "Checklist IDs (comma-separated)",
              hint:  "e.g. '10,39,52'"
    end
    f.actions
  end
end
