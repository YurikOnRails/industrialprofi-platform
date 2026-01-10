class TestController < ApplicationController
  allow_unauthenticated_access
  
  def show
    render inertia: 'Test'
  end
end
