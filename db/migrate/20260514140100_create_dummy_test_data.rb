class CreateDummyTestData < ActiveRecord::Migration[6.1]
  ZONES = [
    {
      name: "south_mumbai",
      min_latitude: 18.890000,
      max_latitude: 18.970000,
      min_longitude: 72.800000,
      max_longitude: 72.850000,
      student_latitude: 18.938800,
      student_longitude: 72.835400
    },
    {
      name: "central_mumbai",
      min_latitude: 18.970001,
      max_latitude: 19.060000,
      min_longitude: 72.830000,
      max_longitude: 72.900000,
      student_latitude: 19.017600,
      student_longitude: 72.856200
    },
    {
      name: "western_suburbs_south",
      min_latitude: 19.000000,
      max_latitude: 19.110000,
      min_longitude: 72.790000,
      max_longitude: 72.850000,
      student_latitude: 19.059600,
      student_longitude: 72.829500
    },
    {
      name: "western_suburbs_north",
      min_latitude: 19.110001,
      max_latitude: 19.300000,
      min_longitude: 72.780000,
      max_longitude: 72.900000,
      student_latitude: 19.229000,
      student_longitude: 72.857000
    },
    {
      name: "eastern_suburbs",
      min_latitude: 19.050000,
      max_latitude: 19.180000,
      min_longitude: 72.900001,
      max_longitude: 73.020000,
      student_latitude: 19.086300,
      student_longitude: 72.909000
    },
    {
      name: "harbour",
      min_latitude: 18.960000,
      max_latitude: 19.080000,
      min_longitude: 72.900001,
      max_longitude: 73.050000,
      student_latitude: 19.033000,
      student_longitude: 73.029700
    },
    {
      name: "thane_navi_mumbai_edge",
      min_latitude: 19.080001,
      max_latitude: 19.260000,
      min_longitude: 72.950000,
      max_longitude: 73.120000,
      student_latitude: 19.218300,
      student_longitude: 72.978100
    }
  ].freeze

  def up
    ZONES.each do |zone_attributes|
      zone = Zone.create!(
        name: zone_attributes[:name],
        min_latitude: zone_attributes[:min_latitude],
        max_latitude: zone_attributes[:max_latitude],
        min_longitude: zone_attributes[:min_longitude],
        max_longitude: zone_attributes[:max_longitude]
      )

      Coach.create!(
        name: "#{zone.name.titleize} Coach",
        zone: zone
      )

      Student.create!(
        name: "#{zone.name.titleize} Student",
        latitude: zone_attributes[:student_latitude],
        longitude: zone_attributes[:student_longitude]
      )
    end
  end

  def down
    students = Student.where(name: ZONES.map { |zone| "#{zone[:name].titleize} Student" })
    coaches = Coach.where(name: ZONES.map { |zone| "#{zone[:name].titleize} Coach" })

    CoachAllocation.where(student_id: students.select(:id)).delete_all
    CoachAllocation.where(coach_id: coaches.select(:id)).delete_all
    students.delete_all
    coaches.delete_all
    Zone.where(name: ZONES.map { |zone| zone[:name] }).delete_all
  end
end
