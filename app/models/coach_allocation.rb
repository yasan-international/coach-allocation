class CoachAllocation < ApplicationRecord
  belongs_to :coach
  belongs_to :student

  validates :day, :start_time, :end_time, :status, presence: true
  validates :status, inclusion: { in: %w[pending active] }
  validate :end_time_after_start_time

  private

  def end_time_after_start_time
    return if start_time.blank? || end_time.blank? || end_time > start_time

    errors.add(:end_time, "must be after start_time")
  end
end
