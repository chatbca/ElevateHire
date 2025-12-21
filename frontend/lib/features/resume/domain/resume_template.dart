import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'resume_model.dart';

abstract class ResumeTemplate {
  String get id;
  String get name;
  String get description;
  String get thumbnailAsset; // Path to a thumbnail image

  Future<Uint8List> generatePdf(ResumeData data);
}
