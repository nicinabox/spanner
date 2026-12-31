# frozen_string_literal: true

class DropQueueClassicJobs < ActiveRecord::Migration[8.1]
  def up
    drop_table :queue_classic_jobs, force: :cascade
    execute 'DROP FUNCTION IF EXISTS queue_classic_notify()'
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
