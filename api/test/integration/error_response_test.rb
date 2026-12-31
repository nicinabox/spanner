# frozen_string_literal: true

require 'test_helper'

class ErrorResponseTest < ActionDispatch::IntegrationTest
  setup do
    new_session
  end

  test 'unexpected errors return a generic message' do
    raising = ->(*) { raise 'SECRET internal detail' }

    Session.stub(:where, raising) do
      get vehicles_url, headers: http_options(@session.auth_token)[:headers]
    end

    assert_response :internal_server_error
    assert_not_includes response.body, 'SECRET internal detail'
    assert_includes response.body, 'Internal server error'
  end
end
