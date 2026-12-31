# frozen_string_literal: true

class BackfillShareLinks < ActiveRecord::Migration[8.1]
  def up
    Vehicle.where("preferences -> 'enable_sharing' = 'true'").find_each do |vehicle|
      next if ShareLink.exists?(vehicle_id: vehicle.id)

      ShareLink.create!(vehicle: vehicle)
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
