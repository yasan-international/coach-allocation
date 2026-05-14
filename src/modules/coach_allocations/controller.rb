module CoachAllocations
  class Controller < ApplicationController
    def create
      result = service.create(allocation_params)
      render_result(result, success_status: :created)
    end

    def weekly_available_slots
      result = service.weekly_available_slots(weekly_slots_params)
      render_result(result)
    end

    private

    def service
      @service ||= Service.new
    end

    def allocation_params
      params.require(:coach_allocation).permit(
        :student_id,
        :day,
        :start_time,
        :end_time
      )
    end

    def weekly_slots_params
      params.permit(:student_id, :week_start)
    end

    def render_result(result, success_status: :ok)
      if result.success?
        render json: result.payload, status: success_status
      else
        render json: { errors: result.errors }, status: :unprocessable_entity
      end
    end
  end
end
