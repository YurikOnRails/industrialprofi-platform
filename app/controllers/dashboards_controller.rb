# frozen_string_literal: true

class DashboardsController < ApplicationController
  def show
    @presenter = DashboardPresenter.new(Current.user)
  end
end


