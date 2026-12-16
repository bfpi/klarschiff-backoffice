# frozen_string_literal: true

require 'test_helper'

class EditorialNotificationsControllerTest < ActionDispatch::IntegrationTest
  (admin_roles = %i[admin regional_admin]).each do |role|
    test "authorized index as #{role}" do
      login username: role
      get '/editorial_notifications'
      assert_response :success
    end
  end

  (User::ROLES - admin_roles).each do |role|
    test "not authorized index for #{role}" do
      login username: role
      get '/editorial_notifications'
      assert_response :forbidden
    end

    test "not authorized new for #{role}" do
      login username: role
      get '/editorial_notifications/new'
      assert_response :forbidden
    end
  end
end
