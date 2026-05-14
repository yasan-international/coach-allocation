class Zone < ApplicationRecord
  has_many :coaches, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :min_latitude, :max_latitude, :min_longitude, :max_longitude, presence: true
  validate :valid_coordinate_ranges

  def includes_coordinates?(latitude, longitude)
    latitude.between?(min_latitude, max_latitude) &&
      longitude.between?(min_longitude, max_longitude)
  end

  private

  def valid_coordinate_ranges
    return if min_latitude.blank? || max_latitude.blank? || min_longitude.blank? || max_longitude.blank?

    errors.add(:max_latitude, "must be greater than min_latitude") unless max_latitude > min_latitude
    errors.add(:max_longitude, "must be greater than min_longitude") unless max_longitude > min_longitude
  end
end
