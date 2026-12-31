# frozen_string_literal: true

class CreateShareLinksAndBackfill < ActiveRecord::Migration[8.1]
  def up
    create_table :share_links, if_not_exists: true do |t|
      t.string :token, null: false
      t.bigint :vehicle_id, null: false
      t.datetime :created_at, null: false
      t.datetime :updated_at, null: false
      t.index :token, unique: true
      t.index :vehicle_id
    end

    Vehicle.find_each do |vehicle|
      next unless vehicle.preferences.enable_sharing
      next if ShareLink.exists?(vehicle_id: vehicle.id)

      ShareLink.create!(vehicle: vehicle)
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
