# frozen_string_literal: true

require 'test_helper'

class DistrictTest < ActiveSupport::TestCase
  test 'authorized scope' do
    assert_equal District.ids.sort, District.authorized(user(:admin)).ids.sort
    assert_empty District.authorized(user(:editor))
    ids = District.authorized(user(:regional_admin)).ids
    assert_not_empty ids
    assert_equal ids.sort, District.authorized(user(:regional_editor)).ids.sort
  end
end
