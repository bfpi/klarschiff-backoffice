# frozen_string_literal: true

require 'test_helper'

class DelegationsControllerTest < ActionDispatch::IntegrationTest
  User::ROLES.each do |role|
    test "authorized index for #{role}" do
      login username: role
      get '/delegations'
      assert_response :success
    end
  end

  (User::ROLES - [:admin]).each do |role|
    test "not found for trying edit issue outside of region as #{role}" do
      login username: role
      get "/delegations/#{issue(:received_not_accepted_two).id}/edit"
      assert_response :not_found
    end
  end

  test 'admin can edit issue outside of region' do
    login username: :admin
    get "/delegations/#{issue(:received_not_accepted_two).id}/edit"
    assert_response :success
  end
end
