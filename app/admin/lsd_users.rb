ActiveAdmin.register LsdUser do
menu priority: 3
  # —— Strong parameters ——
  permit_params :login,
                :password,
                :password_confirmation,
                :login_confirm,
                :state, :activationcode, :user_activationdate,
                :remember_token, :remember_token_expires_at,
                :user_activation_notification_count,
                :user_sectioncomeback,
                :user_hearaboutus,
                :blocked_at

  controller do
    def scoped_collection
      super.includes(payments: :payment_plan)
    end
  end
  # —— Soft‐delete scopes ——  
  scope :all, default: true
  scope :archived do |users|
    users.only_deleted
  end
  
  # —— Index page ——  
  config.per_page = 25

  index do
    selectable_column
    id_column
    column "Email", :login
    column "Public Name", sortable: 'lsd_userprofiles.up_publicname' do |user|
      user.lsd_userprofile&.up_publicname
    end
    column "Subscription Plan" do |u|
      u.active_plan&.name&.capitalize || "Free Trial"
    end
    column "Status" do |user|
      status_tag user.state.titleize,
                style: "background-color: #636468; 
                color: #fff;
                padding: 6px;
                border-radius: 6px;
                font-weight: bold;"
    end
    column "Created At", :user_creationdate
    # Use preloaded decisions_count instead of calling count on association
    column "Decisions" do |user|
      user.decisions_count || 0
    end
    
    # Add custom action buttons
    column "Actions" do |user|
      span do
        if user.blocked?
          link_to "Unblock", unblock_admin_lsd_user_path(user), 
                  method: :patch, 
                  class: "button small success",
                  confirm: "Are you sure you want to unblock this user?"
        else
          link_to "Block", block_admin_lsd_user_path(user), 
                  method: :patch, 
                  class: "button small alert",
                  confirm: "Are you sure you want to block this user?"
        end
      end
    end
    
    actions defaults: false do |user|
      safe_join(
        [
          link_to("View",    admin_lsd_user_path(user)),
          (link_to("Restore", restore_admin_lsd_user_path(user), method: :put) if user.deleted?),
          (link_to("Edit",    edit_admin_lsd_user_path(user)) unless user.deleted?),
          (link_to("Archive", admin_lsd_user_path(user), method: :delete, data: { confirm: "Archive this user?" }) unless user.deleted?)
        ].compact,
        " | ".html_safe
      )
    end
  end
 
  controller do
    def scoped_collection
      LsdUser.with_profile_and_decision_counts
    end

    def destroy
      resource.destroy   # Paranoia's #destroy
      redirect_to admin_lsd_users_path, notice: "User archived."
    end

    # Make ActiveAdmin load soft-deleted records for show/edit/etc.
    def find_resource
      LsdUser.with_deleted.find(params[:id])
    end
  end

  # —— Restore action ——  
  member_action :restore, method: :put do
    resource.restore(recursive: true)
    redirect_to admin_lsd_users_path, notice: "User restored."
  end

  # —— Filters ——  
  filter :id, label: "User ID"
  filter :login, label: "Email"
  filter :state,
         label: "Status",
         as: :select,
         collection: LsdUser::STATES.map { |s| [s.titleize, s] }
  filter :payments_status, as: :select, collection: Payment.statuses.keys       
  filter :user_creationdate, as: :date_range
  # —— Show page ——  
  show do
    attributes_table do
      row :id
      row "Email" do |user|
        user.login
      end
      row "Public Name" do |user|
        user.lsd_userprofile&.up_publicname
      end

      row "Total Decisions" do |user|
        user.lsd_decisions.count
      end
      row "Status" do |user|
        status_tag(user.state, class: user.blocked? ? 'error' : 'ok')
      end
      row "Blocked At" do |user|
        user.blocked_at&.strftime("%B %d, %Y at %I:%M %p")
      end
      row "Created At" do |user|
        user.user_creationdate
      end
    end

    panel "User Actions" do
      if resource.blocked?
        button_to "Unblock User", unblock_admin_lsd_user_path(resource), 
                  method: :patch, 
                  class: "button success",
                  confirm: "Are you sure you want to unblock this user?"
      else
        button_to "Block User", block_admin_lsd_user_path(resource), 
                  method: :patch, 
                  class: "button alert",
                  confirm: "Are you sure you want to block this user?"
      end
    end
  end

    form do |f|
      if f.object.persisted?
        f.object.login_confirm ||= f.object.login
      end
      
      f.inputs "Basic Info" do
        f.input :login,         label: "Email"
        f.input :login_confirm, label: "Confirm Email"
        # leave password fields blank on edit; user only fills them if changing
        f.input :password,               hint: (f.object.new_record? ? "" : "Leave blank to keep current password")
        f.input :password_confirmation,  hint: (f.object.new_record? ? "" : "Leave blank to keep current password")
        f.input :user_hearaboutus,
              label: "Hear About Us",
              as: :select,
              collection: LsdUser::HEAR_ABOUT_US_OPTIONS,
              include_blank: false 
        end
      f.inputs "Account Status" do
        f.input :state, as: :select, collection: LsdUser::STATES.map { |s| [s.titleize, s] }, include_blank: false
      end

    f.actions
  end

  # —— Custom Actions ——
  member_action :block, method: :patch do
    begin
      resource.block!
      redirect_to admin_lsd_user_path(resource), notice: "User has been blocked successfully."
    rescue => e
      redirect_to admin_lsd_user_path(resource), alert: "Error blocking user: #{e.message}"
    end
  end

  member_action :unblock, method: :patch do
    begin
      resource.unblock!
      redirect_to admin_lsd_user_path(resource), notice: "User has been unblocked successfully."
    rescue => e
      redirect_to admin_lsd_user_path(resource), alert: "Error unblocking user: #{e.message}"
    end
  end

  # —— Batch Actions ——
  batch_action :block_users, confirm: "Are you sure you want to block selected users?" do |ids|
    blocked_count = 0
    LsdUser.find(ids).each do |user|
      if user.block!
        blocked_count += 1
      end
    end
    redirect_to collection_path, notice: "Successfully blocked #{blocked_count} users."
  end

  batch_action :unblock_users, confirm: "Are you sure you want to unblock selected users?" do |ids|
    unblocked_count = 0
    LsdUser.find(ids).each do |user|
      if user.unblock!
        unblocked_count += 1
      end
    end
    redirect_to collection_path, notice: "Successfully unblocked #{unblocked_count} users."
  end
 
end
