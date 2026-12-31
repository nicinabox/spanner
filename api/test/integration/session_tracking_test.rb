# frozen_string_literal: true

require 'test_helper'

class SessionTrackingTest < ActionDispatch::IntegrationTest
  setup do
    new_session
  end

  def auth_headers
    http_options(@session.auth_token)[:headers]
  end

  test 'a request does not rewrite a recently seen session' do
    @session.update!(last_seen: 10.seconds.ago)
    seen = @session.reload.last_seen

    get vehicles_url, headers: auth_headers

    assert_response :success
    assert_in_delta seen, @session.reload.last_seen, 0.001
  end

  test 'a request refreshes a session that has been idle' do
    @session.update!(last_seen: 5.minutes.ago, auth_token_valid_until: 1.day.from_now)

    get vehicles_url, headers: auth_headers

    assert_response :success
    @session.reload
    assert @session.last_seen > 4.minutes.ago
    assert @session.auth_token_valid_until > 7.weeks.from_now
  end
end
