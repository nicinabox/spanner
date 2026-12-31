# frozen_string_literal: true

class AddIndexesToAuthTokens < ActiveRecord::Migration[8.1]
  def change
    add_index :sessions, :auth_token
    add_index :users, :login_token
  end
end
