# frozen_string_literal: true

require 'test_helper'

class DelegationsControllerTest < ActionDispatch::IntegrationTest
  %i[admin regional_admin regional_editor].each do |role|
    test "authorized index for #{role}" do
      login username: role
      get '/delegations'
      assert_response :success
    end
  end

  %i[regional_admin regional_editor].each do |role|
    test "not found for issue outside of region as #{role}" do
      login username: role
      get "/delegations/#{issue(:received_not_accepted_two).id}/edit"
      assert_response :not_found
    end
  end
end
