import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/resume_template.dart';
import '../domain/resume_model.dart';

class ModernTemplate extends ResumeTemplate {
  @override
  String get id => 'modern';

  @override
  String get name => 'Modern Blue';

  @override
  String get description => 'A clean, two-column layout with blue accents.';

  @override
  String get thumbnailAsset => 'assets/templates/modern.png'; // Placeholder

  @override
  Future<Uint8List> generatePdf(ResumeData data) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left Column (Sidebar)
              pw.Container(
                width: 180,
                padding: const pw.EdgeInsets.all(20),
                color: PdfColors.blueGrey900,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      data.personalDetails.fullName,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'Contact',
                      style: pw.TextStyle(
                        color: PdfColors.blue100,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Divider(color: PdfColors.blue100),
                    pw.Text(
                      data.personalDetails.email,
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                      ),
                    ),
                    pw.Text(
                      data.personalDetails.phone,
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                      ),
                    ),
                    if (data.personalDetails.linkedinUrl != null)
                      pw.Text(
                        data.personalDetails.linkedinUrl!,
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 10,
                        ),
                      ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'Skills',
                      style: pw.TextStyle(
                        color: PdfColors.blue100,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Divider(color: PdfColors.blue100),
                    ...data.skills.map(
                      (s) => pw.Text(
                        s,
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Right Column (Main Content)
              pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(20),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (data.summary.isNotEmpty) ...[
                        pw.Text(
                          'Professional Summary',
                          style: pw.TextStyle(
                            color: PdfColors.blue900,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(data.summary),
                        pw.SizedBox(height: 20),
                      ],
                      if (data.experience.isNotEmpty) ...[
                        pw.Text(
                          'Experience',
                          style: pw.TextStyle(
                            color: PdfColors.blue900,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Divider(color: PdfColors.blue900),
                        ...data.experience.map((exp) {
                          return pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                exp.jobTitle,
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.Text(
                                exp.company,
                                style: const pw.TextStyle(
                                  color: PdfColors.grey700,
                                ),
                              ),
                              pw.Text(
                                '${exp.startDate} - ${exp.isCurrent ? "Present" : exp.endDate}',
                                style: const pw.TextStyle(fontSize: 10),
                              ),
                              pw.Text(
                                exp.description,
                                style: const pw.TextStyle(fontSize: 10),
                              ),
                              pw.SizedBox(height: 10),
                            ],
                          );
                        }),
                        pw.SizedBox(height: 20),
                      ],
                      if (data.education.isNotEmpty) ...[
                        pw.Text(
                          'Education',
                          style: pw.TextStyle(
                            color: PdfColors.blue900,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Divider(color: PdfColors.blue900),
                        ...data.education.map((edu) {
                          return pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                edu.degree,
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.Text(
                                edu.school,
                                style: const pw.TextStyle(
                                  color: PdfColors.grey700,
                                ),
                              ),
                              pw.Text(
                                '${edu.startDate} - ${edu.endDate}',
                                style: const pw.TextStyle(fontSize: 10),
                              ),
                              if (edu.grade != null)
                                pw.Text(
                                  'Grade: ${edu.grade}',
                                  style: const pw.TextStyle(fontSize: 10),
                                ),
                              pw.SizedBox(height: 10),
                            ],
                          );
                        }),
                      ],
                      if (data.projects.isNotEmpty) ...[
                        pw.SizedBox(height: 20),
                        pw.Text(
                          'Projects',
                          style: pw.TextStyle(
                            color: PdfColors.blue900,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Divider(color: PdfColors.blue900),
                        ...data.projects.map((proj) {
                          return pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                proj.title,
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.Text(
                                proj.description,
                                style: const pw.TextStyle(fontSize: 10),
                              ),
                              if (proj.link != null)
                                pw.Text(
                                  proj.link!,
                                  style: const pw.TextStyle(
                                    fontSize: 10,
                                    color: PdfColors.blue,
                                  ),
                                ),
                              pw.SizedBox(height: 10),
                            ],
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}

class ClassicTemplate extends ResumeTemplate {
  @override
  String get id => 'classic';

  @override
  String get name => 'Classic Minimal';

  @override
  String get description =>
      'A traditional, single-column layout suitable for formal applications.';

  @override
  String get thumbnailAsset => 'assets/templates/classic.png'; // Placeholder

  @override
  Future<Uint8List> generatePdf(ResumeData data) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      data.personalDetails.fullName,
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      '${data.personalDetails.email} | ${data.personalDetails.phone}',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                    if (data.personalDetails.linkedinUrl != null)
                      pw.Text(
                        data.personalDetails.linkedinUrl!,
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey700,
                        ),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              if (data.summary.isNotEmpty) ...[
                pw.Text(
                  'Professional Summary',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(data.summary),
                pw.SizedBox(height: 15),
              ],

              if (data.experience.isNotEmpty) ...[
                pw.Text(
                  'Experience',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(thickness: 0.5),
                ...data.experience.map((exp) {
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            exp.jobTitle,
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                          pw.Text(
                            exp.company,
                            style: const pw.TextStyle(
                              fontStyle: pw.FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      pw.Text(
                        '${exp.startDate} - ${exp.isCurrent ? "Present" : exp.endDate}',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.Text(
                        exp.description,
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 10),
                    ],
                  );
                }),
                pw.SizedBox(height: 15),
              ],

              if (data.education.isNotEmpty) ...[
                pw.Text(
                  'Education',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(thickness: 0.5),
                ...data.education.map((edu) {
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            edu.degree,
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                          pw.Text('${edu.startDate} - ${edu.endDate}'),
                        ],
                      ),
                      pw.Text(
                        edu.school,
                        style: const pw.TextStyle(
                          fontStyle: pw.FontStyle.italic,
                        ),
                      ),
                      if (edu.grade != null)
                        pw.Text(
                          'Grade: ${edu.grade}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      pw.SizedBox(height: 10),
                    ],
                  );
                }),
                pw.SizedBox(height: 15),
              ],

              if (data.skills.isNotEmpty) ...[
                pw.Text(
                  'Skills',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(thickness: 0.5),
                pw.Text(data.skills.join(' • ')),
              ],
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}

class ResumeRepository {
  final List<ResumeTemplate> _templates = [ModernTemplate(), ClassicTemplate()];
  final SupabaseClient _supabase = Supabase.instance.client;

  List<ResumeTemplate> getTemplates() => _templates;

  ResumeTemplate getTemplateById(String id) {
    return _templates.firstWhere(
      (t) => t.id == id,
      orElse: () => _templates.first,
    );
  }

  Future<void> saveResume(ResumeData data) async {
    try {
      final resumeData = data.toJson();
      // Remove id if empty so Supabase generates it
      if (data.id.isEmpty) {
        resumeData.remove('id');
      }

      final response = await _supabase
          .from('resumes')
          .upsert(resumeData)
          .select()
          .single();

      data.id = response['id'];
    } catch (e) {
      // Handle error (e.g., if table doesn't exist yet)
      print('Error saving resume: $e');
      rethrow;
    }
  }

  Future<List<ResumeData>> getResumes(String userId) async {
    try {
      final response = await _supabase
          .from('resumes')
          .select()
          .eq('user_id', userId)
          .order('updated_at', ascending: false);

      return (response as List).map((e) => ResumeData.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching resumes: $e');
      return [];
    }
  }

  Future<ResumeData?> getResumeById(String resumeId) async {
    try {
      final response = await _supabase
          .from('resumes')
          .select()
          .eq('id', resumeId)
          .maybeSingle();

      if (response == null) return null;
      return ResumeData.fromJson(response);
    } catch (e) {
      print('Error fetching resume by id: $e');
      return null;
    }
  }
}
