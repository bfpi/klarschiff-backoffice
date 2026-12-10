# frozen_string_literal: true

ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
require 'rails/test_help'
require 'minitest/autorun'
require 'minitest/mock'

module ActiveSupport
  class TestCase
    TEST_ROLES = %i[admin regional_admin editor regional_editor].freeze

    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...

    def api_key_invalid
      'abcdefghijklmnopqrstuvwxyz'
    end

    def api_key_frontend
      Client.keys.first
    end

    def api_key_ppc
      Client.keys.last
    end

    def login(username: :one, password: 'Bfpi', dms_session_ids: {})
      assert user(username)
      Dms.stub :login, dms_session_ids do
        post logins_url, params: { login: { login: username, password: } }
      end
      assert_response :redirect
      assert_equal username.to_s, session[:user_login]
    end

    def capture_log(&)
      io = StringIO.new
      Rails.stub(:logger, ActiveSupport::Logger.new(io), &)
      io.string
    end

    def login_as_ldap_user(username: :one, password: 'Bfpi')
      login(username:, password:)
      user(username).update!(ldap: 'cn=test,ou=klarschiff,ou=HRO,o=EDITOR')
    end

    def assert_privacy_acceptence_validation(doc)
      assert_error_messages doc, '422', 'Gültigkeitsprüfung ist fehlgeschlagen'
      msg = doc.xpath('//description').children[0].content
      assert_match 'Datenschutzbestimmung muss akzeptiert werden', msg
    end

    def assert_error_messages(doc, code, description)
      error_message = doc.xpath('/error_messages/error_message')
      assert_equal code, error_message.css('code/text()').first.to_s
      assert_match description, error_message.css('description/text()').first.to_s
    end

    def assert_valid(object)
      puts "\nUnexpected error(s) on #{object.class}: #{object.errors.full_messages.inspect}" unless object.valid?
      assert_predicate object, :valid?
    end

    def with_parent_instance_settings(url: nil, &block)
      old = Settings::Instance.parent_instance_url
      Settings::Instance.redefine_singleton_method(:parent_instance_url) { url }
      yield if block
      Settings::Instance.redefine_singleton_method(:parent_instance_url) { old }
    end

    def with_privacy_settings(active: false, &block)
      old = Settings::Instance.validate_privacy_policy
      Settings::Instance.redefine_singleton_method(:validate_privacy_policy) { active }
      yield if block
      Settings::Instance.redefine_singleton_method(:validate_privacy_policy) { old }
    end

    def with_gui_access_for_external_participants(value: true, &block)
      old = Settings::Instance.auth_code_gui_access_for_external_participants
      Settings::Instance.redefine_singleton_method(:auth_code_gui_access_for_external_participants) { value }
      yield if block
      Settings::Instance.redefine_singleton_method(:auth_code_gui_access_for_external_participants) { old }
    end

    def configure_password_settings(length: nil, included_characters: [], history: 0)
      PasswordValidator.min_length = length if length
      Settings::Password.redefine_singleton_method(:password_history) { history }
      %i[number lowercase capital special_character].each do |c|
        Settings::Password.redefine_singleton_method(:"include_#{c}") { c.in?(included_characters) }
      end
      PasswordValidator.required_characters = included_characters.map { |c| I18n.t("password.#{c}") }.join(', ')
    end

    def with_manage_categories_settings(manage_categories: nil, &block)
      old = Settings::Instance.manage_categories
      Settings::Instance.redefine_singleton_method(:manage_categories) { manage_categories }
      yield if block
      Settings::Instance.redefine_singleton_method(:manage_categories) { old }
    end

    def with_skip_email_confirmation(value: false, &block)
      old = Settings::Instance.skip_email_confirmation
      Settings::Instance.redefine_singleton_method(:skip_email_confirmation) { value }
      yield if block
      Settings::Instance.redefine_singleton_method(:skip_email_confirmation) { old }
    end

    def with_multiple_responsibilities(value: false, &block)
      old = Settings::Instance.multiple_responsibilities
      Settings::Instance.redefine_singleton_method(:multiple_responsibilities) { value }
      yield if block
      Settings::Instance.redefine_singleton_method(:multiple_responsibilities) { old }
    end

    def with_log_issue_mailer_forward_settings(log_issue_mailer_forward: nil, &block)
      old = Settings::Instance.log_issue_mailer_forward
      Settings::Instance.redefine_singleton_method(:log_issue_mailer_forward) { log_issue_mailer_forward }
      yield if block
      Settings::Instance.redefine_singleton_method(:log_issue_mailer_forward) { old }
    end

    def with_supported_file_types(value: nil, &block)
      old = Settings::Instance.supported_file_types
      Settings::Instance.redefine_singleton_method(:supported_file_types) { value }
      yield if block
      Settings::Instance.redefine_singleton_method(:supported_file_types) { old }
    end

    def with_dms_settings(enabled: true)
      d3 = Dms.config[:d3]
      old = d3[:enabled]
      d3[:enabled] = enabled
      yield
    ensure
      d3[:enabled] = old
    end
  end
end
