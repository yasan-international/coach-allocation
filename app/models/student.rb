class Student < ApplicationRecord
  has_many :coach_allocations, dependent: :destroy

  validates :name, presence: true
  validates :latitude, :longitude, presence: true
end
