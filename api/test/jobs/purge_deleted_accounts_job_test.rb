# frozen_string_literal: true

require 'test_helper'

class PurgeDeletedAccountsJobTest < ActiveJob::TestCase
  test 'purging a deleted account removes its attachment blobs' do
    user = users(:one)
    vehicle = user.vehicles.first
    record = vehicle.records.create!(date: Time.zone.today, notes: 'Oil change')
    file = file_fixture('receipt.pdf')
    record.attachments.attach(io: File.open(file), filename: 'receipt.pdf', content_type: 'application/pdf')
    blob = record.attachments.first.blob

    user.update!(deleted_at: 31.days.ago)
    PurgeDeletedAccountsJob.new.perform

    assert_not User.exists?(user.id)
    assert_not ActiveStorage::Blob.exists?(blob.id)
  end
end
