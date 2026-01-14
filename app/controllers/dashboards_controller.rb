# frozen_string_literal: true

class DashboardsController < ApplicationController
  layout "dashboard"
  def show
    @presenter = DashboardPresenter.new(Current.user)
  end
end
