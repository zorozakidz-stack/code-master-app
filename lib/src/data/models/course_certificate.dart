class CourseCertificate {
  final String id;
  final String courseId;
  final String courseName;
  final String userName;
  final String completionDate;
  final String certificateId;

  const CourseCertificate({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.userName,
    required this.completionDate,
    required this.certificateId,
  });

  factory CourseCertificate.fromMap(Map<String, dynamic> map) {
    return CourseCertificate(
      id: map['id'] ?? '',
      courseId: map['course_id'] ?? '',
      courseName: map['course_name'] ?? '',
      userName: map['user_name'] ?? '',
      completionDate: map['completion_date'] ?? '',
      certificateId: map['certificate_id'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'course_name': courseName,
      'user_name': userName,
      'completion_date': completionDate,
      'certificate_id': certificateId,
    };
  }
}
