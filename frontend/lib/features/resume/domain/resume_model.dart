class ResumeData {
  String id;
  String userId;
  String templateId;
  String name;
  PersonalDetails personalDetails;
  String summary;
  List<String> skills;
  List<ExperienceItem> experience;
  List<EducationItem> education;
  List<ProjectItem> projects;

  ResumeData({
    this.id = '',
    required this.userId,
    this.templateId = 'modern',
    this.name = 'My Resume',
    required this.personalDetails,
    this.summary = '',
    this.skills = const [],
    this.experience = const [],
    this.education = const [],
    this.projects = const [],
  });

  factory ResumeData.empty(String userId) {
    return ResumeData(userId: userId, personalDetails: PersonalDetails.empty());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'template_id': templateId,
      'name': name,
      'personal_details': personalDetails.toJson(),
      'summary': summary,
      'skills': skills,
      'experience': experience.map((e) => e.toJson()).toList(),
      'education': education.map((e) => e.toJson()).toList(),
      'projects': projects.map((e) => e.toJson()).toList(),
    };
  }

  factory ResumeData.fromJson(Map<String, dynamic> json) {
    return ResumeData(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      templateId: json['template_id'] ?? 'modern',
      name: json['name'] ?? 'My Resume',
      personalDetails: PersonalDetails.fromJson(json['personal_details'] ?? {}),
      summary: json['summary'] ?? '',
      skills: List<String>.from(json['skills'] ?? []),
      experience: (json['experience'] as List? ?? [])
          .map((e) => ExperienceItem.fromJson(e))
          .toList(),
      education: (json['education'] as List? ?? [])
          .map((e) => EducationItem.fromJson(e))
          .toList(),
      projects: (json['projects'] as List? ?? [])
          .map((e) => ProjectItem.fromJson(e))
          .toList(),
    );
  }
}

class PersonalDetails {
  String fullName;
  String email;
  String phone;
  String? linkedinUrl;
  String? portfolioUrl;
  String? address;

  PersonalDetails({
    required this.fullName,
    required this.email,
    required this.phone,
    this.linkedinUrl,
    this.portfolioUrl,
    this.address,
  });

  factory PersonalDetails.empty() {
    return PersonalDetails(fullName: '', email: '', phone: '');
  }

  Map<String, dynamic> toJson() => {
    'full_name': fullName,
    'email': email,
    'phone': phone,
    'linkedin_url': linkedinUrl,
    'portfolio_url': portfolioUrl,
    'address': address,
  };

  factory PersonalDetails.fromJson(Map<String, dynamic> json) {
    return PersonalDetails(
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      linkedinUrl: json['linkedin_url'],
      portfolioUrl: json['portfolio_url'],
      address: json['address'],
    );
  }
}

class ExperienceItem {
  String jobTitle;
  String company;
  String startDate;
  String endDate;
  String description;
  bool isCurrent;

  ExperienceItem({
    required this.jobTitle,
    required this.company,
    required this.startDate,
    required this.endDate,
    required this.description,
    this.isCurrent = false,
  });

  Map<String, dynamic> toJson() => {
    'job_title': jobTitle,
    'company': company,
    'start_date': startDate,
    'end_date': endDate,
    'description': description,
    'is_current': isCurrent,
  };

  factory ExperienceItem.fromJson(Map<String, dynamic> json) {
    return ExperienceItem(
      jobTitle: json['job_title'] ?? '',
      company: json['company'] ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      description: json['description'] ?? '',
      isCurrent: json['is_current'] ?? false,
    );
  }
}

class EducationItem {
  String degree;
  String school;
  String startDate;
  String endDate;
  String? grade;

  EducationItem({
    required this.degree,
    required this.school,
    required this.startDate,
    required this.endDate,
    this.grade,
  });

  Map<String, dynamic> toJson() => {
    'degree': degree,
    'school': school,
    'start_date': startDate,
    'end_date': endDate,
    'grade': grade,
  };

  factory EducationItem.fromJson(Map<String, dynamic> json) {
    return EducationItem(
      degree: json['degree'] ?? '',
      school: json['school'] ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      grade: json['grade'],
    );
  }
}

class ProjectItem {
  String title;
  String description;
  String? link;
  List<String> textnologies;

  ProjectItem({
    required this.title,
    required this.description,
    this.link,
    this.textnologies = const [],
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'link': link,
    'technologies': textnologies,
  };

  factory ProjectItem.fromJson(Map<String, dynamic> json) {
    return ProjectItem(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      link: json['link'],
      textnologies: List<String>.from(json['technologies'] ?? []),
    );
  }
}
