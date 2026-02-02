import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum SectionType {
  header,
  summary,
  experience,
  education,
  projects,
  skills,
  certificates,
  languages,
  volunteering,
  custom,
}

class ResumeProject {
  String id;
  String userId;
  String title;
  GlobalDesign design;
  List<ResumeSection> sections;
  DateTime lastModified;

  ResumeProject({
    required this.id,
    required this.userId,
    this.title = 'Untitled Resume',
    required this.design,
    required this.sections,
    required this.lastModified,
  });

  factory ResumeProject.create(String userId) {
    return ResumeProject(
      id: const Uuid().v4(),
      userId: userId,
      design: GlobalDesign.dflt(),
      sections: [
        HeaderSection.create(),
        SummarySection.create(),
        ExperienceSection.create(),
        EducationSection.create(),
        SkillsSection.create(),
      ],
      lastModified: DateTime.now(),
    );
  }

  factory ResumeProject.withExampleData(String userId) {
    return ResumeProject(
      id: const Uuid().v4(),
      userId: userId,
      title: 'Example Resume',
      design: GlobalDesign.dflt(),
      sections: [
        HeaderSection.create()
          ..fullName = 'Neelanjan V'
          ..email = 'neelanjan.v@example.com'
          ..phone = '+91 98765 43210'
          ..location = 'Bangalore, India'
          ..linkedin = 'linkedin.com/in/neelanjanv'
          ..portfolio = 'neelanjan.dev'
          ..photoUrl = 'https://i.pravatar.cc/300?u=neelanjan',
        SummarySection.create()
          ..text =
              'Detail-oriented Software Developer with passion for building scalable web and mobile applications. Proficient in Flutter, React, and Cloud technologies. Dedicated to writing clean, maintainable code and solving complex problems.',
        ExperienceSection.create()
          ..items = [
            ExperienceItem.create()
              ..company = 'Innovative Tech'
              ..role = 'Flutter Developer'
              ..location = 'Bangalore'
              ..startDate = 'Jun 2024'
              ..endDate = 'Present'
              ..description =
                  '• Developing cross-platform mobile applications for diverse clients.\n• Optimizing app performance and ensuring strict adherence to design specifications.',
            ExperienceItem.create()
              ..company = 'Campus Startup'
              ..role = 'Frontend Intern'
              ..location = 'Remote'
              ..startDate = 'Jan 2024'
              ..endDate = 'May 2024'
              ..description =
                  '• Collaborated on a React-based dashboard for student analytics.\n• Implemented responsive UI components and integrated REST APIs.',
          ],
        EducationSection.create()
          ..items = [
            EducationItem.create()
              ..school = 'Institute of Technology'
              ..degree = 'B.Tech in Computer Science'
              ..location = 'Bangalore'
              ..startDate = '2021'
              ..endDate = '2025'
              ..grade = '8.5 CGPA',
          ],
        ProjectSection.create()
          ..items = [
            ProjectItem.create()
              ..name = 'E-Commerce Platform'
              ..role = 'Full Stack Developer'
              ..startDate = 'Jan 2023'
              ..endDate = 'May 2023'
              ..link = 'github.com/johndoe/shop'
              ..description =
                  'Built a fully functional e-commerce site with product search, cart, and stripe payments using MERN stack.',
            ProjectItem.create()
              ..name = 'Weather App'
              ..role = 'Mobile Developer'
              ..startDate = 'Oct 2022'
              ..endDate = 'Dec 2022'
              ..link = 'github.com/johndoe/weather'
              ..description =
                  'Created a weather application using Flutter and OpenWeatherMap API, featuring real-time updates and location-based forecasts.',
          ],
        SkillsSection.create()
          ..skills = [
            'Flutter',
            'Dart',
            'React',
            'JavaScript',
            'Node.js',
            'Python',
            'SQL',
            'Git',
            'Firebase',
          ],
        LanguagesSection.create()
          ..items = [
            LanguageItem.create()
              ..name = 'English'
              ..proficiency = 'Native',
            LanguageItem.create()
              ..name = 'Spanish'
              ..proficiency = 'Intermediate',
          ],
        CertificateSection.create()
          ..items = [
            CertificateItem.create()
              ..name = 'AWS Certified Cloud Practitioner'
              ..issuer = 'Amazon Web Services'
              ..date = '2023',
            CertificateItem.create()
              ..name = 'Google Data Analytics Professional Certificate'
              ..issuer = 'Coursera'
              ..date = '2022',
          ],
        VolunteeringSection.create()
          ..items = [
            ExperienceItem.create()
              ..company = 'Local Animal Shelter'
              ..role = 'Volunteer'
              ..startDate = '2021'
              ..endDate = 'Present'
              ..description =
                  'Assisted in daily care of animals and organized adoption events.',
          ],
      ],
      lastModified: DateTime.now(),
    );
  }

  ResumeProject copyWith({
    String? title,
    GlobalDesign? design,
    List<ResumeSection>? sections,
  }) {
    return ResumeProject(
      id: id,
      userId: userId,
      title: title ?? this.title,
      design: design ?? this.design,
      sections: sections ?? this.sections.map((s) => s.copy()).toList(),
      lastModified: DateTime.now(),
    );
  }
}

class GlobalDesign {
  String fontParam; // e.g. 'Inter'
  double baseFontSize;
  Color primaryColor;
  Color secondaryColor;
  Color backgroundColor;
  double pageMargin;
  double sectionSpacing;
  String templateId;

  GlobalDesign({
    required this.fontParam,
    required this.baseFontSize,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.pageMargin,
    required this.sectionSpacing,
    this.templateId = 'modern',
  });

  factory GlobalDesign.dflt() {
    return GlobalDesign(
      fontParam: 'Inter',
      baseFontSize: 10.0,
      primaryColor: const Color(0xFF2563EB), // Blue 600
      secondaryColor: const Color(0xFF1E40AF), // Blue 800
      backgroundColor: Colors.white,
      pageMargin: 20.0,
      sectionSpacing: 15.0,
      templateId: 'modern',
    );
  }

  GlobalDesign copyWith({
    String? fontParam,
    double? baseFontSize,
    Color? primaryColor,
    Color? secondaryColor,
    Color? backgroundColor,
    double? pageMargin,
    double? sectionSpacing,
    String? templateId,
  }) {
    return GlobalDesign(
      fontParam: fontParam ?? this.fontParam,
      baseFontSize: baseFontSize ?? this.baseFontSize,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      pageMargin: pageMargin ?? this.pageMargin,
      sectionSpacing: sectionSpacing ?? this.sectionSpacing,
      templateId: templateId ?? this.templateId,
    );
  }
}

abstract class ResumeSection {
  String id;
  String title;
  SectionType type;
  bool isVisible;
  SectionStyle style;

  ResumeSection({
    required this.id,
    required this.title,
    required this.type,
    this.isVisible = true,
    required this.style,
  });

  ResumeSection copy();
}

class SectionStyle {
  double? marginTop;
  double? marginBottom;

  SectionStyle({this.marginTop, this.marginBottom});
}

// --- Specific Section Implementations ---

class HeaderSection extends ResumeSection {
  String fullName;
  String email;
  String phone;
  String? linkedin;
  String? portfolio;
  String? location;
  String? photoUrl;

  HeaderSection({
    required super.id,
    required super.title,
    super.type = SectionType.header,
    required super.style,
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.linkedin,
    this.portfolio,
    this.location,
    this.photoUrl,
  });

  factory HeaderSection.create() {
    return HeaderSection(
      id: const Uuid().v4(),
      title: 'Personal Details',
      style: SectionStyle(),
    );
  }

  @override
  ResumeSection copy() {
    return HeaderSection(
      id: id,
      title: title,
      style: SectionStyle(
        marginTop: style.marginTop,
        marginBottom: style.marginBottom,
      ),
      fullName: fullName,
      email: email,
      phone: phone,
      linkedin: linkedin,
      portfolio: portfolio,
      location: location,
      photoUrl: photoUrl,
    );
  }
}

class SummarySection extends ResumeSection {
  String text;

  SummarySection({
    required super.id,
    required super.title,
    super.type = SectionType.summary,
    required super.style,
    this.text = '',
  });

  factory SummarySection.create() {
    return SummarySection(
      id: const Uuid().v4(),
      title: 'Professional Summary',
      style: SectionStyle(),
    );
  }

  @override
  ResumeSection copy() {
    return SummarySection(
      id: id,
      title: title,
      style: SectionStyle(
        marginTop: style.marginTop,
        marginBottom: style.marginBottom,
      ),
      text: text,
    );
  }
}

class ExperienceSection extends ResumeSection {
  List<ExperienceItem> items;

  ExperienceSection({
    required super.id,
    required super.title,
    super.type = SectionType.experience,
    required super.style,
    required this.items,
  });

  factory ExperienceSection.create() {
    return ExperienceSection(
      id: const Uuid().v4(),
      title: 'Experience',
      style: SectionStyle(),
      items: [],
    );
  }

  @override
  ResumeSection copy() {
    return ExperienceSection(
      id: id,
      title: title,
      style: SectionStyle(
        marginTop: style.marginTop,
        marginBottom: style.marginBottom,
      ),
      items: items.map((e) => e.copy()).toList(),
    );
  }
}

class ExperienceItem {
  String id;
  String company;
  String role;
  String location;
  String startDate; // e.g. "Jan 2020"
  String endDate;
  bool isCurrent;
  String description;

  ExperienceItem({
    required this.id,
    this.company = '',
    this.role = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrent = false,
    this.description = '',
  });

  factory ExperienceItem.create() {
    return ExperienceItem(id: const Uuid().v4());
  }

  ExperienceItem copy() {
    return ExperienceItem(
      id: id,
      company: company,
      role: role,
      location: location,
      startDate: startDate,
      endDate: endDate,
      isCurrent: isCurrent,
      description: description,
    );
  }
}

class EducationSection extends ResumeSection {
  List<EducationItem> items;

  EducationSection({
    required super.id,
    required super.title,
    super.type = SectionType.education,
    required super.style,
    required this.items,
  });

  factory EducationSection.create() {
    return EducationSection(
      id: const Uuid().v4(),
      title: 'Education',
      style: SectionStyle(),
      items: [],
    );
  }

  @override
  ResumeSection copy() {
    return EducationSection(
      id: id,
      title: title,
      style: SectionStyle(
        marginTop: style.marginTop,
        marginBottom: style.marginBottom,
      ),
      items: items.map((e) => e.copy()).toList(),
    );
  }
}

class EducationItem {
  String id;
  String school;
  String degree;
  String location;
  String startDate;
  String endDate;
  String? grade;

  EducationItem({
    required this.id,
    this.school = '',
    this.degree = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.grade,
  });

  factory EducationItem.create() {
    return EducationItem(id: const Uuid().v4());
  }

  EducationItem copy() {
    return EducationItem(
      id: id,
      school: school,
      degree: degree,
      location: location,
      startDate: startDate,
      endDate: endDate,
      grade: grade,
    );
  }
}

class SkillsSection extends ResumeSection {
  List<String> skills;

  SkillsSection({
    required super.id,
    required super.title,
    super.type = SectionType.skills,
    required super.style,
    required this.skills,
  });

  factory SkillsSection.create() {
    return SkillsSection(
      id: const Uuid().v4(),
      title: 'Skills',
      style: SectionStyle(),
      skills: [],
    );
  }

  @override
  ResumeSection copy() {
    return SkillsSection(
      id: id,
      title: title,
      style: SectionStyle(
        marginTop: style.marginTop,
        marginBottom: style.marginBottom,
      ),
      skills: List.from(skills),
    );
  }
}

class ProjectSection extends ResumeSection {
  List<ProjectItem> items;

  ProjectSection({
    required super.id,
    required super.title,
    super.type = SectionType.projects,
    required super.style,
    required this.items,
  });

  factory ProjectSection.create() => ProjectSection(
    id: const Uuid().v4(),
    title: 'Projects',
    style: SectionStyle(),
    items: [],
  );

  @override
  ResumeSection copy() => ProjectSection(
    id: id,
    title: title,
    style: style,
    items: items.map((e) => e.copy()).toList(),
  );
}

class ProjectItem {
  String id;
  String name;
  String role;
  String startDate;
  String endDate;
  String link;
  String description;

  ProjectItem({
    required this.id,
    this.name = '',
    this.role = '',
    this.startDate = '',
    this.endDate = '',
    this.link = '',
    this.description = '',
  });

  factory ProjectItem.create() => ProjectItem(id: const Uuid().v4());

  ProjectItem copy() => ProjectItem(
    id: id,
    name: name,
    role: role,
    startDate: startDate,
    endDate: endDate,
    link: link,
    description: description,
  );
}

class CertificateSection extends ResumeSection {
  List<CertificateItem> items;

  CertificateSection({
    required super.id,
    required super.title,
    super.type = SectionType.certificates,
    required super.style,
    required this.items,
  });

  factory CertificateSection.create() => CertificateSection(
    id: const Uuid().v4(),
    title: 'Certifications',
    style: SectionStyle(),
    items: [],
  );

  @override
  ResumeSection copy() => CertificateSection(
    id: id,
    title: title,
    style: style,
    items: items.map((e) => e.copy()).toList(),
  );
}

class CertificateItem {
  String id;
  String name;
  String issuer;
  String date;
  String link;

  CertificateItem({
    required this.id,
    this.name = '',
    this.issuer = '',
    this.date = '',
    this.link = '',
  });

  factory CertificateItem.create() => CertificateItem(id: const Uuid().v4());

  CertificateItem copy() => CertificateItem(
    id: id,
    name: name,
    issuer: issuer,
    date: date,
    link: link,
  );
}

class LanguagesSection extends ResumeSection {
  List<LanguageItem> items;

  LanguagesSection({
    required super.id,
    required super.title,
    super.type = SectionType.languages,
    required super.style,
    required this.items,
  });

  factory LanguagesSection.create() => LanguagesSection(
    id: const Uuid().v4(),
    title: 'Languages',
    style: SectionStyle(),
    items: [],
  );

  @override
  ResumeSection copy() => LanguagesSection(
    id: id,
    title: title,
    style: style,
    items: items.map((e) => e.copy()).toList(),
  );
}

class LanguageItem {
  String id;
  String name;
  String proficiency;

  LanguageItem({required this.id, this.name = '', this.proficiency = ''});

  factory LanguageItem.create() => LanguageItem(id: const Uuid().v4());

  LanguageItem copy() =>
      LanguageItem(id: id, name: name, proficiency: proficiency);
}

class VolunteeringSection extends ResumeSection {
  List<ExperienceItem> items;

  VolunteeringSection({
    required super.id,
    required super.title,
    super.type = SectionType.volunteering,
    required super.style,
    required this.items,
  });

  factory VolunteeringSection.create() => VolunteeringSection(
    id: const Uuid().v4(),
    title: 'Volunteering',
    style: SectionStyle(),
    items: [],
  );

  @override
  ResumeSection copy() => VolunteeringSection(
    id: id,
    title: title,
    style: style,
    items: items.map((e) => e.copy()).toList(),
  );
}
