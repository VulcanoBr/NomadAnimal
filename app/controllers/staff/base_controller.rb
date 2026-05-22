# app/controllers/staff/base_controller.rb
module Staff
  class BaseController < ApplicationController
    before_action { authorize :staff_access, :access? }
    layout "staff" # Layout específico para funcionários
  end
end