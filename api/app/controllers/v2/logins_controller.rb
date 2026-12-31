# frozen_string_literal: true

module V2
  class LoginsController < ApplicationController
    include SessionCreation

    # Compared against when the account or its password is unknown, so the
    # response time does not show which emails exist.
    UNKNOWN_ACCOUNT_DIGEST = BCrypt::Password.create(SecureRandom.hex(32)).to_s

    skip_before_action :authenticate, only: %i[create]

    def create
      email = params[:email].to_s.strip.downcase
      password = params[:password].presence

      user = User.unscoped.find_by(email: email)

      if password_authenticated?(user, password)
        session = create_session!(user)
        render json: session
        return
      end

      # Password provided but didn't match (or email doesn't exist) → 401
      if password.present?
        respond_with_error 'Invalid email or password', status: :unauthorized
        return
      end

      # No password provided — magic link flow
      # Magic links work for ALL accounts, including password accounts (recovery).
      if user.nil?
        # New user → create account and send magic link
        user = User.create!(email: email, time_zone_offset: time_zone_offset)
        PromptUserMailer.add_first_vehicle(user).deliver_later wait: 5.minutes
      end

      send_magic_link(user)
      head :accepted
    end

    private

    def password_authenticated?(user, password)
      digest = user&.password_digest.presence || UNKNOWN_ACCOUNT_DIGEST
      matched = BCrypt::Password.new(digest).is_password?(password.to_s)

      matched && user&.password_enabled? && password.present?
    end

    def send_magic_link(user)
      login_token = SecureRandom.urlsafe_base64
      user.update!(
        login_token: login_token,
        login_token_valid_until: 15.minutes.from_now
      )

      if params[:platform] == 'mobile'
        LoginMailer.login_token(user).deliver_later
      else
        LoginMailer.login_link(user, web_url: web_base_url).deliver_later
      end
    end
  end
end
