Rails.application.routes.draw do
  require Rails.root.join("src/modules/coach_allocations/controller")
  require Rails.root.join("src/modules/coaches/controller")

  coach_allocations_controller = CoachAllocations::Controller
  coaches_controller = Coaches::Controller

  get "/health", to: "health#show"

  # Example: GET /coach_allocations/weekly_available_slots?student_id=1&week_start=2026-05-15
  get "/coach_allocations/weekly_available_slots", to: coach_allocations_controller.action(:weekly_available_slots)

  # Example JSON: { "coach_allocation": { "student_id": 1, "day": "2026-05-15", "start_time": "2026-05-15T10:00:00+05:30", "end_time": "2026-05-15T11:30:00+05:30" } }
  post "/coach_allocations", to: coach_allocations_controller.action(:create)

  # Example JSON: { "coach_allocation": { "id": 1 } }
  patch "/coaches/:coach_id/coach_allocations/accept", to: coaches_controller.action(:accept_allocation)
end
