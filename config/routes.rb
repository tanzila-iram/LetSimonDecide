Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  get "up" => "rails/health#show", as: :rails_health_check
  resources :lsd_users do
    collection do
      get "show/user_question", action: :user_question
    end
  end

  resource :lsd_session do
    collection do
      get "/xd_receiver", action: :xd_receiver
      get "/fb_session", action: :fb_session
    end
  end

  resources :lsd_goals
  resources :lsd_lifeprofiles
  resources :lsd_userprofiles do
    collection do
      get "show/client_promocode", action: :client_promocode
    end
  end

  resources :lsd_currentsituations
  resources :lsd_personalitytypes do
    collection do
      get "new/helplist", action: :helplist
      get "new/tiebreak", action: :tiebreak
    end
  end

  resources :lsd_decisionstyles
  resources :lsd_favoriteactivities do
    collection do
      get "new/importance", action: :importance
    end
  end

  resources :lsd_decisions do
    collection do
      get "new/tools", action: :tools
      get "show/activatedecision", action: :activatedecision
      get "show/decisionprocess", action: :decisionprocess
      get "show/simonsays", action: :simonsays
      get "show/decisionsummary", action: :decisionsummary
      get "show/decisiongoto", action: :decisiongoto
      get "show/decisionsave", action: :decisionsave
      get "show/decisionoutcome", action: :decisionoutcome
      get "show/recommendsimon", action: :recommendsimon
      get "show/decisionresources", action: :decisionresources
    end
    member do
      get "/decision-making/:decision_name/:decision_id", action: :show
      patch :tool_update
      delete :destroy   # ✅ Add this line to enable DELETE requests
    end
  end
  get "decision-making/:decision_name/:id", to: "lsd_decisions#show"

  post "lsd_decisions/commentdecision", to: "lsd_decisions#commentdecision"
  resources :lsd_decisionalternatives
  resources :lsd_decisionfactors do
    collection do
      get "new/importance", action: :importance
    end
  end

  resources :lsd_decisionscorefactors
  resources :lsd_decisionmatchgoals
  resources :lsd_decisionmatchsituations
  resources :lsd_decisionmatchpersonalities
  resources :lsd_decisionmatchactivities
  resources :lsd_decisionpointofviews
  resources :lsd_decisionlifematches
  resources :lsd_decisionactionplans
  resources :lsd_emailer do
    collection do
      get "new/recommendsimon", action: :recommendsimon
      get "show/lifeprofile", action: :lifeprofile
      get "show/decisionsummary", action: :decisionsummary
      get "show/decisionactionplan", action: :decisionactionplan
      # post the form to our existing sendgemail action
      post "recommendsimon/new", action: :recommendsimon
      post "lifeprofile/new", action: :lifeprofile
      post "decisionactionplan/new", action: :decisionactionplan
      post "sendquestionnaire/new", action: :sendquestionnaire
      post "decisionsummary/new", action: :decisionsummary
      post "sendgemail/new", to: "lsd_emailer#sendgemail"
    end
  end

  resources :pages do
    collection do
      get :contactus
      post :contactusemail, action: :contactusemail
      post :reportabuse, action: :reportabuse
      get :helpothers, to: "pages#helpothers"
      post :suggestdecision, action: :suggestdecision
      get :checklists, to: "pages#checklists"
    end
  end

  # the plans‐selection page:
  get "/plans", to: "payment_plans#index", as: :payment_plans
  resources :payments, only: [] do
    collection do
      post :create_checkout
      get  :success
      get  :cancel
    end
  end

  post '/webhooks/stripe', to: 'webhooks#stripe'

  get "/activate/:activation_code", to: "lsd_users#activate", as: :activate, activation_code: nil
  get "lsd_users/show/forgotpassword", to: "lsd_users#forgotpassword"
  get "lsd_users/show/activatemessage", to: "lsd_users#activatemessage"
  get "lsd_users/show/blocked_message", to: "lsd_users#blocked_message"

  # Static pages
  root "pages#index"
  get "/decision-help/checklists", to: "pages#checklists"
  get "/online-simon-community/decisions", to: "pages#helpothers"
  get "/decision-tools/testimonials", to: "pages#othersimonities"
  get "/community-decisions/simonites-say", to: "pages#simonspoll"
  get "/college-career-money-decision/resources", to: "pages#resources"
  get "/decision-making-team/contact", to: "pages#contactus"
  get "/decision-making-experts/team", to: "pages#about"
  get "/decision-help-advice/simon", to: "pages#promise"
  get "/decision-making/privacy", to: "pages#privacy"
  get "/decision-making-tools/terms", to: "pages#terms"
  get "/decision-making-tools/rules", to: "pages#simonrules"
  get "/decision-tools/features", to: "pages#features"
  get "/decision-media-coverage/press", to: "pages#press"
  get "/blog", to: "pages#blog"
  post "/community-decisions/simonites-say", to: "lsd_simoncomments#create"
  get "/change_locale/:locale", to: "application#change_locale", as: :change_locale
  # Catch-all route
  get ":controller(/:action(/:id))"
  get ":controller(/:action(/:id.:format))"
  match "*path", to: "application#error_404", via: :all,
    constraints: ->(request) { !request.path_parameters[:path].start_with?("rails/") }
end
