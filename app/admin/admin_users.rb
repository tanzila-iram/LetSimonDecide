# app/admin/admin_users.rb
ActiveAdmin.register AdminUser do
  menu priority: 2
  # whitelist the fields you actually want to edit in the UI
  permit_params :email, :password, :password_confirmation

  filter :email
  filter :id
  filter :created_at
  config.per_page = 20

  actions :all, except: [:destroy]
  index do
    selectable_column
    id_column
    column :email
    column :created_at
    column :updated_at
    actions
  end

  show do
    attributes_table do
      row :id
      row :email
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.inputs do
      f.input :email
      f.input :password
      f.input :password_confirmation
    end
    f.actions
  end
end
