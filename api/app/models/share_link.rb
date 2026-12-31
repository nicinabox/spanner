# frozen_string_literal: true

class ShareLink < ApplicationRecord
  belongs_to :vehicle

  has_secure_token
end
