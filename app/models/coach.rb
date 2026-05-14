class Coach < ApplicationRecord
  belongs_to :zone

  has_many :coach_allocations, dependent: :destroy

  validates :name, presence: true
end
