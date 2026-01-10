import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../data/certificate_service.dart';

class CertificateScreen extends StatelessWidget {
  final String studentName;
  final String courseName;
  final DateTime completionDate;
  final String certificateId;

  const CertificateScreen({
    super.key,
    required this.studentName,
    required this.courseName,
    required this.completionDate,
    required this.certificateId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Certificate'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: PdfPreview(
        build: (format) async {
          return CertificateService().generateCertificate(
            studentName: studentName,
            courseName: courseName,
            completionDate: completionDate,
            certificateId: certificateId,
          );
        },
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
      ),
    );
  }
}
