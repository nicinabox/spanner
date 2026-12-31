# frozen_string_literal: true

require 'test_helper'

class PostmarkWebhookTest < ActionDispatch::IntegrationTest
  TOKEN = 'test-webhook-token'

  test 'hard bounce disables reminders for user' do
    user = User.first
    assert user.reminder_eligible?

    post_webhook(Type: 'HardBounce', Email: user.email, BouncedAt: Time.zone.now)

    assert_response :ok
    user.reload
    assert user.email_bounced_at.present?
    assert_not user.reminder_eligible?
  end

  test 'spam complaint disables reminders for user' do
    user = User.first

    post_webhook(Type: 'SpamComplaint', Email: user.email, BouncedAt: Time.zone.now)

    assert_response :ok
    user.reload
    assert user.email_bounced_at.present?
    assert_not user.reminder_eligible?
  end

  test 'soft bounce does not disable reminders' do
    user = User.first

    post_webhook(Type: 'SoftBounce', Email: user.email, BouncedAt: Time.zone.now)

    assert_response :ok
    user.reload
    assert user.email_bounced_at.nil?
    assert user.reminder_eligible?
  end

  test 'unknown event type is accepted and ignored' do
    user = User.first

    post_webhook(Recipient: user.email, MessageID: '123')

    assert_response :ok
    user.reload
    assert user.email_bounced_at.nil?
  end

  test 'webhook with unknown email is accepted' do
    post_webhook(Type: 'HardBounce', Email: 'nonexistent@test')

    assert_response :ok
  end

  test 'unauthenticated webhook is rejected' do
    user = User.first

    with_env('POSTMARK_WEBHOOK_TOKEN' => TOKEN) do
      post '/webhooks/postmark',
           params: { Type: 'HardBounce', Email: user.email }.to_json,
           headers: { 'Content-Type' => 'application/json' }
    end

    assert_response :unauthorized
    assert_nil user.reload.email_bounced_at
  end

  test 'webhook with the wrong token is rejected' do
    user = User.first

    with_env('POSTMARK_WEBHOOK_TOKEN' => TOKEN) do
      post '/webhooks/postmark',
           params: { Type: 'HardBounce', Email: user.email }.to_json,
           headers: { 'Content-Type' => 'application/json',
                      'Authorization' => basic_auth('wrong-token') }
    end

    assert_response :unauthorized
    assert_nil user.reload.email_bounced_at
  end

  test 'webhook is rejected when no token is configured' do
    user = User.first

    with_env('POSTMARK_WEBHOOK_TOKEN' => nil) do
      post '/webhooks/postmark',
           params: { Type: 'HardBounce', Email: user.email }.to_json,
           headers: { 'Content-Type' => 'application/json',
                      'Authorization' => basic_auth('') }
    end

    assert_response :unauthorized
    assert_nil user.reload.email_bounced_at
  end

  test 'confirming email change clears bounce flag' do
    user = User.first
    user.update!(email_bounced_at: Time.zone.now)
    assert_not user.reminder_eligible?

    user.update!(
      unconfirmed_email: 'newemail@test',
      email_confirmation_token: 'token123',
      email_confirmation_token_valid_until: 1.hour.from_now
    )

    User.confirm_email_change!('token123')

    user.reload
    assert user.email_bounced_at.nil?
    assert user.reminder_eligible?
  end

  private

  def basic_auth(token)
    ActionController::HttpAuthentication::Basic.encode_credentials('postmark', token)
  end

  def post_webhook(payload)
    with_env('POSTMARK_WEBHOOK_TOKEN' => TOKEN) do
      post '/webhooks/postmark',
           params: payload.to_json,
           headers: { 'Content-Type' => 'application/json',
                      'Authorization' => basic_auth(TOKEN) }
    end
  end
end
