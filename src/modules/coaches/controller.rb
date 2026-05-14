module Coaches
  class Controller < ApplicationController
    def accept_allocation
      result = service.accept_allocation(
        coach_id: params[:coach_id],
        allocation_id: coach_allocation_params[:id]
      )

      if result.success?
        render json: result.payload
      else
        render json: { errors: result.errors }, status: :unprocessable_entity
      end
    end

    private

    def service
      @service ||= Service.new
    end

    def coach_allocation_params
      params.require(:coach_allocation).permit(:id)
    end
  end
end
