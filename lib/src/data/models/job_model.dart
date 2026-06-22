class JobModel {
  final String id;
  final String title;
  final String company;
  final String location;
  final String type; // 'Full-time', 'Part-time', 'Remote', 'Volunteer'
  final String salary;
  final String description;
  final String requirements;
  final String contactEmail;
  final String postedBy;
  final String postedByName;
  final int applicantsCount;
  final bool isActive;
  final DateTime createdAt;

  JobModel({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.salary,
    required this.description,
    required this.requirements,
    required this.contactEmail,
    required this.postedBy,
    required this.postedByName,
    this.applicantsCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  factory JobModel.fromMap(Map<String, dynamic> map) {
    return JobModel(
      id: map['id'],
      title: map['title'],
      company: map['company'],
      location: map['location'],
      type: map['type'],
      salary: map['salary'],
      description: map['description'],
      requirements: map['requirements'],
      contactEmail: map['contact_email'],
      postedBy: map['posted_by'],
      postedByName: map['posted_by_name'],
      applicantsCount: map['applicants_count'] ?? 0,
      isActive: map['is_active'] == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'location': location,
      'type': type,
      'salary': salary,
      'description': description,
      'requirements': requirements,
      'contact_email': contactEmail,
      'posted_by': postedBy,
      'posted_by_name': postedByName,
      'applicants_count': applicantsCount,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class JobApplicationModel {
  final String id;
  final String jobId;
  final String applicantName;
  final String applicantEmail;
  final String applicantMessage;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime createdAt;

  JobApplicationModel({
    required this.id,
    required this.jobId,
    required this.applicantName,
    required this.applicantEmail,
    required this.applicantMessage,
    this.status = 'pending',
    required this.createdAt,
  });

  factory JobApplicationModel.fromMap(Map<String, dynamic> map) {
    return JobApplicationModel(
      id: map['id'],
      jobId: map['job_id'],
      applicantName: map['applicant_name'],
      applicantEmail: map['applicant_email'],
      applicantMessage: map['applicant_message'],
      status: map['status'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'job_id': jobId,
      'applicant_name': applicantName,
      'applicant_email': applicantEmail,
      'applicant_message': applicantMessage,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
