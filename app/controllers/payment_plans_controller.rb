class PaymentPlansController < ApplicationController
  skip_before_action :require_payment!   # so users can see it without having paid

  def index
    @plans = PaymentPlan.all
  end
end
