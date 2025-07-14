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
                  :user_hearaboutus
  
    # —— Index page ——  
    config.per_page = 25

    index do
      selectable_column
      id_column
      column "Email", :login
      column "Public Name", sortable: 'lsd_userprofiles.up_publicname' do |user|
        user.lsd_userprofile&.up_publicname
      end
      column "Status",:state
      column "Created At",:user_creationdate
      column "Decisions" do |user|
        user.lsd_decisions.count
      end
      actions
    end
    
    
  
    # —— Filters ——  
    filter :id, label: "User ID"
    filter :login, label: "Email"
    filter :state, label:"Status", as: :select, collection: %w[active pending suspended]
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
          user.state
        end
        row "Created At" do |user|
          user.user_creationdate
        end
      end
    end
    
  
    # —— Form for new/edit ——  
    form do |f|
      f.inputs "Basic Info" do
        f.input :login, label: "Email"
        f.input :login_confirm, label: "Confirm Email"
        f.input :password
        f.input :password_confirmation
        f.input :user_hearaboutus,label: "Hear About Us", as: :select, 
        collection: [
          ['Tradeshow', 'opt_hear_about_us_tradeshow'],
          ['Article',   'opt_hear_about_us_article'],
          ['Friend',    'opt_hear_about_us_friend'],
          ['Search',    'opt_hear_about_us_searchengine'],
          ['Web Ad',    'opt_hear_about_us_webadvertising'],
          ['Print Ad',  'opt_hear_about_us_printadvertising'],
          ['Phone',     'opt_hear_about_us_telephone'],
          ['Email',     'opt_hear_about_us_email'],
          ['Facebook',  'opt_hear_about_facebook'],
          ['Other',     'opt_hear_about_us_other']
        ],
        include_blank: false,
        prompt: 'Select how you heard about us'

      end
  
      f.inputs "Account Status" do
        f.input :state, as: :select, collection: %w[active pending suspended], include_blank: false
      end
  
      f.actions
    end
  end
  