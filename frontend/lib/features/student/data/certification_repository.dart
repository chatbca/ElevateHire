import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/image_service.dart';

class CertificationRepository {
  final SupabaseClient _supabase;
  final ImageService _imageService;

  CertificationRepository(this._supabase, this._imageService);

  // Get all certification providers
  Future<List<Map<String, dynamic>>> getCertificationProviders() async {
    try {
      final response = await _supabase
          .from('certification_providers')
          .select()
          .eq('is_active', true)
          .order('trust_score', ascending: false);
      
      return response;
    } catch (e) {
      // If table doesn't exist, throw a more descriptive error
      if (e.toString().contains('relation "certification_providers" does not exist')) {
        throw Exception('Certification system not set up. Please run the database migration first.');
      }
      rethrow;
    }
  }

  // Get student's certifications
  Future<List<Map<String, dynamic>>> getStudentCertifications(String studentId) async {
    final response = await _supabase
        .from('student_certifications')
        .select('''
          *,
          certification_providers(name, short_code, logo_url, trust_score)
        ''')
        .eq('student_id', studentId)
        .order('created_at', ascending: false);
    
    return response;
  }

  // Get student's skills from certifications
  Future<List<Map<String, dynamic>>> getStudentSkills(String studentId) async {
    final response = await _supabase
        .from('student_skills')
        .select('''
          *,
          skills_database(name, category, subcategory, market_demand)
        ''')
        .eq('student_id', studentId)
        .eq('is_verified', true)
        .order('total_points', ascending: false);
    
    // Transform the response to flatten the skills_database data
    return response.map((skill) {
      final skillData = skill['skills_database'];
      return {
        ...skill,
        'skill_name': skillData?['name'] ?? 'Unknown Skill',
        'skill_category': skillData?['category'] ?? 'general',
        'skill_subcategory': skillData?['subcategory'] ?? '',
        'market_demand': skillData?['market_demand'] ?? 50,
      };
    }).toList();
  }

  // Upload and add new certification
  Future<Map<String, dynamic>> addCertification({
    required String studentId,
    required String certificateName,
    required String providerId,
    String? certificateId,
    String? certificateUrl,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? filePath,
  }) async {
    String? fileUrl;
    
    // Upload certificate file if provided
    if (filePath != null) {
      fileUrl = await _imageService.uploadCertificate(
        filePath, 
        studentId,
      );
    }

    // Insert certification record
    final response = await _supabase
        .from('student_certifications')
        .insert({
          'student_id': studentId,
          'provider_id': providerId,
          'certificate_name': certificateName,
          'certificate_id': certificateId,
          'certificate_url': certificateUrl,
          'issue_date': issueDate?.toIso8601String(),
          'expiry_date': expiryDate?.toIso8601String(),
          'certificate_file_url': fileUrl,
          'validation_status': 'pending',
        })
        .select()
        .single();

    // Trigger validation
    await validateCertification(response['id']);

    return response;
  }

  // Validate certificate using Edge Function
  Future<void> validateCertification(String certificationId) async {
    try {
      // Get certification details
      final certification = await _supabase
          .from('student_certifications')
          .select('*')
          .eq('id', certificationId)
          .single();

      // Call validation Edge Function
      final response = await _supabase.functions.invoke(
        'validate-certificate',
        body: {
          'certificateId': certification['certificate_id'],
          'certificateName': certification['certificate_name'],
          'certificateUrl': certification['certificate_url'],
          'providerId': certification['provider_id'],
          'issueDate': certification['issue_date'],
          'fileUrl': certification['certificate_file_url'],
        },
      );

      if (response.data['success']) {
        final validation = response.data['validation'];
        
        // Update certification with validation results
        await _supabase
            .from('student_certifications')
            .update({
              'validation_status': validation['status'],
              'validation_method': validation['method'],
              'validation_score': validation['confidence'],
              'validation_details': validation['validationDetails'],
              'extracted_skills': validation['extractedSkills'],
              'validated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', certificationId);
      } else {
        // Mark as failed validation
        await _supabase
            .from('student_certifications')
            .update({
              'validation_status': 'rejected',
              'validation_details': {'error': response.data['error']},
              'validated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', certificationId);
      }
    } catch (e) {
      print('Validation error: $e');
      // Mark as failed validation
      await _supabase
          .from('student_certifications')
          .update({
            'validation_status': 'rejected',
            'validation_details': {'error': e.toString()},
            'validated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', certificationId);
      rethrow;
    }
  }

  // Delete certification
  Future<void> deleteCertification(String certificationId) async {
    // Get certification to delete file
    final certification = await _supabase
        .from('student_certifications')
        .select('certificate_file_url')
        .eq('id', certificationId)
        .single();

    // Delete file from storage if exists
    if (certification['certificate_file_url'] != null) {
      try {
        final url = certification['certificate_file_url'] as String;
        final path = Uri.parse(url).path.split('/').last;
        await _supabase.storage.from('certificates').remove([path]);
      } catch (e) {
        print('Error deleting file: $e');
      }
    }

    // Delete certification record
    await _supabase
        .from('student_certifications')
        .delete()
        .eq('id', certificationId);
  }

  // Update certification
  Future<void> updateCertification(String certificationId, Map<String, dynamic> updates) async {
    await _supabase
        .from('student_certifications')
        .update(updates)
        .eq('id', certificationId);
  }

  // Get skills database for autocomplete
  Future<List<Map<String, dynamic>>> getSkillsDatabase({String? category, String? search}) async {
    var query = _supabase
        .from('skills_database')
        .select()
        .eq('is_active', true);

    if (category != null) {
      query = query.eq('category', category);
    }

    if (search != null && search.isNotEmpty) {
      query = query.or('name.ilike.%$search%,keywords.cs.{$search}');
    }

    return await query.order('market_demand', ascending: false).limit(50);
  }

  // Get certification statistics
  Future<Map<String, dynamic>> getCertificationStats(String studentId) async {
    final certifications = await getStudentCertifications(studentId);
    final skills = await getStudentSkills(studentId);

    final totalCertifications = certifications.length;
    final validatedCertifications = certifications.where((c) => c['validation_status'] == 'validated').length;
    final pendingCertifications = certifications.where((c) => c['validation_status'] == 'pending').length;
    final rejectedCertifications = certifications.where((c) => c['validation_status'] == 'rejected').length;
    
    final totalSkillPoints = skills.fold<int>(0, (sum, skill) => sum + (skill['total_points'] as int? ?? 0));
    final certificationPoints = skills.fold<int>(0, (sum, skill) => sum + (skill['certification_points'] as int? ?? 0));
    
    final skillsByCategory = <String, int>{};
    for (final skill in skills) {
      final category = skill['skill_category'] as String? ?? 'other';
      skillsByCategory[category] = (skillsByCategory[category] ?? 0) + 1;
    }

    return {
      'total_certifications': totalCertifications,
      'validated_certifications': validatedCertifications,
      'pending_certifications': pendingCertifications,
      'rejected_certifications': rejectedCertifications,
      'validation_rate': totalCertifications > 0 ? (validatedCertifications / totalCertifications * 100).round() : 0,
      'total_skills': skills.length,
      'total_skill_points': totalSkillPoints,
      'certification_points': certificationPoints,
      'skills_by_category': skillsByCategory,
      'top_skills': skills.take(5).map((s) => {
        'name': s['skill_name'],
        'points': s['total_points'],
        'level': s['proficiency_level'],
      }).toList(),
    };
  }

  // Bulk validate certifications
  Future<void> bulkValidateCertifications(List<String> certificationIds) async {
    for (final id in certificationIds) {
      try {
        await validateCertification(id);
      } catch (e) {
        print('Failed to validate certification $id: $e');
      }
    }
  }

  // Get validation history
  Future<List<Map<String, dynamic>>> getValidationHistory(String studentId) async {
    final response = await _supabase
        .from('student_certifications')
        .select('''
          id,
          certificate_name,
          validation_status,
          validation_method,
          validation_score,
          validated_at,
          certification_providers(name, short_code)
        ''')
        .eq('student_id', studentId)
        .not('validated_at', 'is', null)
        .order('validated_at', ascending: false);

    return response;
  }

  // Search certifications
  Future<List<Map<String, dynamic>>> searchCertifications(String studentId, String query) async {
    final response = await _supabase
        .from('student_certifications')
        .select('''
          *,
          certification_providers(name, short_code, logo_url)
        ''')
        .eq('student_id', studentId)
        .or('certificate_name.ilike.%$query%,certificate_id.ilike.%$query%')
        .order('created_at', ascending: false);

    return response;
  }
}