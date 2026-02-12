import 'dart:math';
import 'package:flutter/foundation.dart';
import 'text_utils.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:http/http.dart' as http;

class ResumeMatchingService {
  // Singleton
  static final ResumeMatchingService _instance =
      ResumeMatchingService._internal();
  factory ResumeMatchingService() => _instance;
  ResumeMatchingService._internal();

  // Cache for extracted resume text to avoid re-downloading
  String? _cachedResumeText;
  String? _cachedResumeUrl;

  Future<String?> extractTextFromPdf(String url) async {
    if (_cachedResumeUrl == url && _cachedResumeText != null) {
      return _cachedResumeText;
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        debugPrint('Failed to download PDF: ${response.statusCode}');
        return null; // Or throw error
      }

      final PdfDocument document = PdfDocument(inputBytes: response.bodyBytes);
      String text = PdfTextExtractor(document).extractText();
      document.dispose();

      _cachedResumeText = text;
      _cachedResumeUrl = url;
      return text;
    } catch (e) {
      debugPrint('Error extracting PDF text: $e');
      return null;
    }
  }

  /// Calculates the match score (0-100) and details
  /// Calculates the match score (0-100) and details
  Map<String, dynamic> calculateMatch(
    String resumeText,
    String jobDescription, {
    String? jobRequirements, // New parameter for high-priority tokens
    List<String>? jobSkills,
  }) {
    final Set<String> resumeTokens = TextUtils.tokenize(resumeText);

    // 1. Build the "Target Set" of tokens (What we are looking for)
    Set<String> targetTokens = {};

    // A. Priority 1: Recruiter-entered Requirements (The "Golden Source")
    if (jobRequirements != null && jobRequirements.isNotEmpty) {
      targetTokens.addAll(TextUtils.tokenize(jobRequirements));
    }

    // B. Priority 2: Explicit Skills (if any)
    if (jobSkills != null) {
      for (var skill in jobSkills) {
        targetTokens.addAll(TextUtils.tokenize(skill));
      }
    }

    // C. Fallback: If we have very few tokens from requirements (< 5),
    // we assume the recruiter might have put details in the description instead.
    if (targetTokens.length < 5) {
      targetTokens.addAll(TextUtils.tokenize(jobDescription));
    }

    if (targetTokens.isEmpty) {
      return {'score': 0, 'matched': <String>[], 'missing': <String>[]};
    }

    // 2. Calculate Intersection (Matched Keywords)
    final Set<String> intersection = resumeTokens.intersection(targetTokens);

    // 3. Calculate Score using Coverage Ratio
    // Score = (Matches / Total Requirements) * 100
    double score = (intersection.length / targetTokens.length) * 100;

    // Boost score slightly for semantic matches or near-matches (heuristic)
    // and cap at 100.
    score = min(score * 1.2, 100);

    return {
      'score': score.round(),
      'matched': intersection.toList(),
      'missing': targetTokens.difference(intersection).toList(),
    };
  }
}
