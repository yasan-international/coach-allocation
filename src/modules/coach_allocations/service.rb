module CoachAllocations
  class Service
    Result = Struct.new(:successful, :payload, :errors, keyword_init: true) do
      def success?
        successful
      end
    end

    def create(attributes)
      student = Students::Service.new.find(attributes[:student_id])
      return failure(["Student not found"]) unless student

      day = parse_day(attributes[:day])
      start_time = parse_time(attributes[:start_time])
      end_time = parse_time(attributes[:end_time])
      return failure(["day is required"]) unless day
      return failure(["start_time and end_time are required"]) unless start_time && end_time
      return failure(["end_time must be after start_time"]) unless end_time > start_time
      return failure(["start_time and end_time must be on the requested day"]) unless same_day?(day, start_time, end_time)

      zone = Students::Service.new.zone_for(student)
      return failure(["Student coordinates do not match any zone"]) unless zone

      coach = Coaches::Service.new.available_in_zone(zone, day, start_time, end_time)
      return failure(["No coach available for the student's zone and requested time"]) unless coach

      allocation = CoachAllocation.create!(
        coach: coach,
        student: student,
        day: day,
        start_time: start_time,
        end_time: end_time,
        status: "pending"
      )

      success(allocation_payload(allocation))
    end

    def weekly_available_slots(attributes)
      student = Students::Service.new.find(attributes[:student_id])
      return failure(["Student not found"]) unless student

      zone = Students::Service.new.zone_for(student)
      return failure(["Student coordinates do not match any zone"]) unless zone

      week_start = parse_day(attributes[:week_start]) || Date.current.beginning_of_week
      coaches = Coach.includes(:zone).where(zone_id: zone.id).order(:id)
      days = (week_start..week_start + 6.days).to_a

      success(
        student: {
          id: student.id,
          name: student.name
        },
        zone: {
          id: zone.id,
          name: zone.name
        },
        week_start: week_start,
        week_end: week_start + 6.days,
        coaches: coaches.map { |coach| weekly_slots_for_coach(coach, days) }
      )
    end

    private

    SLOT_LENGTH = 90.minutes
    WORK_DAY_START = "10:00"
    WORK_DAY_END = "19:00"

    def parse_day(value)
      Date.parse(value.to_s)
    rescue ArgumentError
      nil
    end

    def parse_time(value)
      Time.zone.parse(value.to_s)
    rescue ArgumentError
      nil
    end

    def same_day?(day, start_time, end_time)
      start_time.to_date == day && end_time.to_date == day
    end

    def weekly_slots_for_coach(coach, days)
      {
        id: coach.id,
        name: coach.name,
        zone: {
          id: coach.zone.id,
          name: coach.zone.name
        },
        days: days.map { |day| available_slots_for_day(coach, day) }
      }
    end

    def available_slots_for_day(coach, day)
      window_start = Time.zone.parse("#{day} #{WORK_DAY_START}")
      window_end = Time.zone.parse("#{day} #{WORK_DAY_END}")
      active_allocations = CoachAllocation
        .where(coach_id: coach.id, day: day, status: "active")
        .where("start_time < ? AND end_time > ?", window_end, window_start)
        .order(:start_time)

      {
        day: day,
        slots: build_slots(window_start, window_end, active_allocations)
      }
    end

    def build_slots(window_start, window_end, active_allocations)
      free_ranges = active_allocations.reduce([[window_start, window_end]]) do |ranges, allocation|
        ranges.flat_map { |range_start, range_end| subtract_range(range_start, range_end, allocation.start_time, allocation.end_time) }
      end

      free_ranges.flat_map { |range_start, range_end| slots_from_range(range_start, range_end) }
    end

    def subtract_range(range_start, range_end, busy_start, busy_end)
      busy_start = [busy_start, range_start].max
      busy_end = [busy_end, range_end].min

      return [[range_start, range_end]] unless busy_start < range_end && busy_end > range_start

      [[range_start, busy_start], [busy_end, range_end]].select { |start_time, end_time| end_time - start_time >= SLOT_LENGTH }
    end

    def slots_from_range(range_start, range_end)
      slots = []
      slot_start = range_start

      while slot_start + SLOT_LENGTH <= range_end
        slot_end = slot_start + SLOT_LENGTH
        slots << {
          start_time: format_time(slot_start),
          end_time: format_time(slot_end)
        }
        slot_start = slot_end
      end

      slots
    end

    def format_time(time)
      time.strftime("%H:%M")
    end

    def allocation_payload(allocation)
      {
        id: allocation.id,
        status: allocation.status,
        day: allocation.day,
        start_time: allocation.start_time,
        end_time: allocation.end_time,
        coach: {
          id: allocation.coach.id,
          name: allocation.coach.name,
          zone: {
            id: allocation.coach.zone.id,
            name: allocation.coach.zone.name
          }
        },
        student: {
          id: allocation.student.id,
          name: allocation.student.name
        }
      }
    end

    def success(payload)
      Result.new(successful: true, payload: payload, errors: [])
    end

    def failure(errors)
      Result.new(successful: false, payload: nil, errors: errors)
    end
  end
end
