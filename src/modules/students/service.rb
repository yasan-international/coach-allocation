module Students
  class Service
    def find(student_id)
      Student.find_by(id: student_id)
    end

    def zone_for(student)
      Zone
        .where("min_latitude <= ? AND max_latitude >= ?", student.latitude, student.latitude)
        .where("min_longitude <= ? AND max_longitude >= ?", student.longitude, student.longitude)
        .order(:id)
        .first
    end
  end
end
