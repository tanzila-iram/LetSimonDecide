ActiveAdmin.register LsdDecision do
  # ==== Configurations & Permitted Params ====
  config.clear_action_items!

  permit_params :lsd_users_id, :d_name, :d_language, :d_importance, :d_creationdate,
                :d_completedate, :d_public, :d_blocked, :d_selectedtools_text, :d_outcome,
                :d_actionplan, :d_bestoption

  # ==== Filters & Scopes ====
  filter :d_name
  filter :id, label: "Decision ID"
  filter :lsd_user_login_cont, as: :string, label: "User Email"

  scope :all, default: true
  scope :archived do |decisions|
    decisions.only_deleted
  end

  # ==== Controller Customizations ====
  controller do
    def scoped_collection
      super.includes(:lsd_user, 
                    :lsd_decisionalternatives, 
                    :lsd_decisionfactors,
                    :lsd_decisionscorefactors,
                    :lsd_decisionlifematches,
                    :lsd_decisionpointofviews)
          .where(d_seccioncomeback: "lsd_decisions/show/decisionsummary")
    end

    def destroy
      decision = LsdDecision.with_deleted.find(params[:id])
      decision.destroy
      redirect_to admin_lsd_decisions_path, notice: "Decision archived successfully."
    end

    def find_resource
      LsdDecision.with_deleted.find(params[:id])
    end
  end

  # ==== Index View ====
  index do
    selectable_column
    id_column
    column "User" do |decision|
      user = decision.lsd_user
      user ? link_to(user.login, admin_lsd_decisions_path(q: { lsd_users_id_eq: user.id })) : "-"
    end
    column :d_name
    column "Created at", :d_creationdate
    column "Completed at", :d_completedate

    actions defaults: false do |decision|
      item "View", admin_lsd_decision_path(decision)
      span " | "

      if decision.deleted?
        item "Restore", restore_admin_lsd_decision_path(decision), method: :put, data: { confirm: "Restore this decision?" }
      else
        item "Archive", admin_lsd_decision_path(decision), method: :delete, data: { confirm: "Are you sure you want to archive this decision?" }
      end
    end
  end

  # ==== Show View ====
  show do
    attributes_table do
      row :id
      row("User") { |decision| link_to decision.lsd_user.login, admin_lsd_user_path(decision.lsd_user) }
      row :d_name

      row("Importance") do |decision|
        decision.d_importance.to_s.sub("opt_importance_", "").tr("_", " ").capitalize
      end

      row("Simon Says") do |decision|
        alt = decision.lsd_decisionalternatives.find_by(id: decision.d_bestoption)
        alt ? alt.da_name : "No best option selected"
      end

      row("Created At") { |d| d.d_creationdate }
      row("Completed At") { |d| d.d_completedate }

      row("Selected Tools") do |decision|
        formatted_selected_tools(decision.d_selectedtools)
      end

      row("Alternatives") { |d| d.lsd_decisionalternatives.map(&:da_name).join(', ') }
      row("Factors") { |d| d.lsd_decisionfactors.map(&:df_name).join(', ') }

      panel "Tool Scores by Alternative" do
        table_for resource.summary_scores do
          column("Alternative") { |s| s[:name] }
          column("My Scores") { |s| s[:scores] || "-" }
          column("My Life Match") { |s| s[:lifematch] || "-" }
          column("My Points of View") { |s| s[:pointsofview] || "-" }
          column("Total") { |s| s[:total] }
        end
      end
    end
  end

  # ==== Member Actions ====
  member_action :restore, method: :put do
    decision = LsdDecision.with_deleted.find(params[:id])
    decision.restore
    redirect_to admin_lsd_decisions_path, notice: "Decision restored."
  end

  # ==== Action Items ====
  action_item :archive, only: :show do
    unless resource.deleted_at?
      link_to "Archive Decision", resource_path(resource),
              method: :delete,
              data: { confirm: "Are you sure you want to archive this decision?" }
    end
  end
end