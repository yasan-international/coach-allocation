module Coaches
  class Service
    Result = Struct.new(:successful, :payload, :errors, keyword_init: true) do
      def success?
        successful
      end
    end

    def find(coach_id)
      Coach.find_by(id: coach_id)
    end

    def available_in_zone(zone, day, start_time, end_time)
      Coach.where(zone_id: zone.id).order(:id).detect do |coach|
        CoachAllocation
          .where(coach_id: coach.id, day: day, status: "active")
          .where("start_time < ? AND end_time > ?", end_time, start_time)
          .none?
      end
    end

    def accept_allocation(coach_id:, allocation_id:)
      allocation = CoachAllocation.find_by(id: allocation_id, coach_id: coach_id)
      return failure(["Coach allocation not found"]) unless allocation
      return failure(["Coach allocation is not pending"]) unless allocation.status == "pending"

      allocation.update!(status: "active")

      success(
        id: allocation.id,
        coach_id: allocation.coach_id,
        student_id: allocation.student_id,
        status: allocation.status,
        day: allocation.day,
        start_time: allocation.start_time,
        end_time: allocation.end_time
      )
    end

    private

    def success(payload)
      Result.new(successful: true, payload: payload, errors: [])
    end

    def failure(errors)
      Result.new(successful: false, payload: nil, errors: errors)
    end
  end
end
