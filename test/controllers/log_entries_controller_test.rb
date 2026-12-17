# frozen_string_literal: true

require 'test_helper'

class LogEntriesControllerTest < ActionDispatch::IntegrationTest
  (admin_roles = %i[admin regional_admin]).each do |role|
    test "authorized index as #{role}" do
      login username: role
      get '/log_entries'
      assert_response :success
    end
  end

  (User::ROLES - admin_roles).each do |role|
    test "not authorized index for #{role}" do
      login username: role
      get '/log_entries'
      assert_response :forbidden
    end
  end
end
