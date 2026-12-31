# frozen_string_literal: true

require 'test_helper'

class VehiclesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email: 'testuser@example.com')
    @session = @user.sessions.create!(
      auth_token: 'testtoken123',
      auth_token_valid_until: 1.day.from_now,
      last_seen: Time.zone.now
    )
    @vehicle = @user.vehicles.create!(name: 'Honda Civic')
    @headers = {
      accept: 'application/json; version=2',
      authorization: "Token #{@session.auth_token}"
    }
  end

  test 'import rejects a file larger than the limit' do
    file = Tempfile.new(['big', '.csv'])
    file.write("date,cost,mileage,notes\n")
    file.write("2020-01-01,10,100,#{'x' * 6.megabytes}\n")
    file.rewind

    assert_no_difference('@vehicle.records.count') do
      post vehicle_import_url(@vehicle),
           params: { vehicle: { import_file: Rack::Test::UploadedFile.new(file.path, 'text/csv') } },
           headers: @headers
    end

    assert_response :unprocessable_content
  ensure
    file.close!
  end

  test 'exports the vehicle records as csv' do
    @vehicle.records.create!(date: Date.new(2021, 5, 4), notes: 'Oil change', mileage: 42_000)

    get vehicle_export_url(@vehicle), headers: @headers

    assert_response :success
    assert_match(%r{text/csv}, response.headers['Content-Type'])
    assert_includes response.body, 'Oil change'
  end

  test 'disabling sharing keeps the link but stops returning the token' do
    @vehicle.update!(preferences: { enable_sharing: true })
    link = ShareLink.create!(vehicle: @vehicle)

    put vehicle_url(@vehicle),
        params: { vehicle: { preferences: { enable_sharing: false } } },
        headers: @headers

    assert_response :success
    assert_nil JSON.parse(@response.body)['share_token']
    assert ShareLink.exists?(link.id)
  end

  test 'returns all vehicles' do
    get vehicles_url, headers: @headers
    assert_response :success
    body = JSON.parse(@response.body)
    assert_equal 1, body.size
    assert_equal @vehicle.name, body.first['name']
  end

  test 'update a vehicle' do
    put vehicle_url(@vehicle), params: { vehicle: { name: 'Mini Cooper' } }, headers: @headers
    assert_response :success
    body = JSON.parse(@response.body)
    assert_equal 'Mini Cooper', body['name']
    @vehicle.reload
    assert_equal 'Mini Cooper', @vehicle.name
  end

  test 'delete vehicle' do
    delete vehicle_url(@vehicle), headers: @headers
    assert_response :no_content
    @user.reload
    assert_equal 0, @user.vehicles.count
  end
  test 'show a vehicle' do
    get vehicle_url(@vehicle), headers: @headers
    assert_response :success
    body = JSON.parse(@response.body)
    assert_equal @vehicle.name, body['name']
  end

  test 'share a vehicle with sharing enabled' do
    @vehicle.update!(preferences: { enable_sharing: true })
    token = ShareLink.create!(vehicle: @vehicle).token

    get "/share/#{token}", headers: @headers

    assert_response :success
    assert_equal @vehicle.id, JSON.parse(@response.body)['id']
  end

  test 'share a vehicle with sharing disabled' do
    @vehicle.update!(preferences: { enable_sharing: false })
    token = ShareLink.create!(vehicle: @vehicle).token

    get "/share/#{token}", headers: @headers

    assert_response :unauthorized
  end

  test 'share does not accept a vehicle id' do
    @vehicle.update!(preferences: { enable_sharing: true })
    ShareLink.create!(vehicle: @vehicle)

    get "/share/#{@vehicle.id}", headers: @headers

    assert_response :unauthorized
  end

  test 'enabling sharing returns a share token' do
    put vehicle_url(@vehicle),
        params: { vehicle: { preferences: { enable_sharing: true } } },
        headers: @headers

    assert_response :success
    assert_not_empty JSON.parse(@response.body)['share_token']
  end

  test 'create a vehicle' do
    assert_difference('@user.vehicles.count', 1) do
      post vehicles_url, params: { vehicle: { name: 'Toyota' } }, headers: @headers
    end
    assert_response :success
    body = JSON.parse(@response.body)
    assert_equal 'Toyota', body['name']
  end
end
