ActiveAdmin.register LsdDecisionCategory do
  menu priority: 4, label: "Decision Categories"

  #–– which fields can be set via the form
  permit_params :en_US, :es_MX

  #–– filters in the sidebar
  filter :id
  filter :en_US,  label: "Decision Category (English)"
  filter :es_MX,  label: "Decision Category (Spanish)"

  #–– list view
  index do
    selectable_column
    id_column
    column("English") { |c| c.en_US }
    column("Spanish") { |c| c.es_MX }
    actions
  end

  #–– show view
  show do
    attributes_table title: "Decision Category" do
      row :id
      row("English") { |c| c.en_US }
      row("Spanish") { |c| c.es_MX }
     
    end
   
  end

  #–– form for new/edit
  form do |f|
    f.inputs "Decision Category Details" do
      f.input :en_US, label: "Decision Category (English)"
      f.input :es_MX, label: "Decision Category (Spanish)"
    end
    f.actions
  end
end
