# frozen_string_literal: true

require 'test_helper'

class FeedbacksControllerTest < ActionDispatch::IntegrationTest
  (admin_roles = %i[admin regional_admin]).each do |role|
    test "authorized index for #{role}" do
      login username: role
      get '/feedbacks'
      assert_response :success
    end
  end

  (User::ROLES - admin_roles).each do |role|
    test "not authorized index for #{role}" do
      login username: role
      get '/feedbacks'
      assert_response :forbidden
    end
  end
end
