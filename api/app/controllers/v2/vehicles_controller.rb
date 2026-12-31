# frozen_string_literal: true

require 'importer'
require 'exporter'

module V2
  class VehiclesController < ApplicationController
    MAX_IMPORT_BYTES = 5.megabytes

    skip_before_action :authenticate, only: [:share]

    def index
      render json: vehicles.includes(:share_link).order(:position)
    end

    def show
      render json: vehicles.find(params[:id])
    end

    def share
      vehicle = ShareLink.find_by(token: params[:token])&.vehicle

      return render json: vehicle if vehicle&.preferences&.enable_sharing

      render_unauthorized
    end

    def create
      vehicle = vehicles.build(vehicle_params)
      vehicle.save!

      begin
        PromptForFirstRecordJob.set(wait: 24.hours).perform_later(vehicle.id)
      rescue NotImplementedError
        Rails.logger.warn { "[VehiclesController#create] Skipping scheduled job: #{ActiveJob::Base.queue_adapter_name} does not support enqueue_at" }
      end

      render json: vehicle
    end

    def update
      vehicle = vehicles.find(params[:id])
      vehicle.update!(vehicle_params)
      vehicle.create_share_link! if vehicle.preferences.enable_sharing && vehicle.share_link.nil?
      render json: vehicle
    end

    def destroy
      vehicles.destroy(params[:id])
      head :no_content
    end

    def import
      vehicle = vehicles.find(params[:vehicle_id])
      import_file = params[:vehicle][:import_file]

      if import_file.size > MAX_IMPORT_BYTES
        respond_with_error("import_file exceeds #{MAX_IMPORT_BYTES / 1.megabyte}MB", status: :unprocessable_content)
        return
      end

      contents = import_file.read

      if params[:vehicle][:fuelly] == 'true'
        Importer.fuelly(vehicle, contents)
      else
        Importer.records(vehicle, contents)
      end

      head :ok
    end

    def export
      vehicle = vehicles.find(params[:vehicle_id])
      csv = StringIO.new
      Exporter.records(vehicle, csv)

      send_data csv.string, filename: "#{vehicle.name}.csv", type: 'text/csv'
    end

    private

    def vehicles
      current_user.vehicles
    end

    def vehicle_params
      params
        .expect(
          vehicle: [:name, :vin, :notes, :position, :enable_cost, :distance_unit,
                    :retired, :import_file, :fuelly, :color,
                    { preferences: %i[
                      enable_sharing
                      enable_cost
                      send_reminder_emails
                      send_prompt_for_records
                      show_mileage_adjustment_records
                    ] }]
        )
    end
  end
end
