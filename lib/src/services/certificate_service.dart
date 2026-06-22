import 'dart:io';
import 'dart:math';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:printing/printing.dart';
import '../data/datasources/local/database_helper.dart';
import '../data/models/course_certificate.dart';

class CertificateService {
  static final CertificateService instance = CertificateService._internal();
  factory CertificateService() => instance;
  CertificateService._internal();

  List<CourseCertificate> _cache = [];
  bool _loaded = false;

  Future<List<CourseCertificate>> getAllCertificates() async {
    if (!_loaded) await _load();
    return List.unmodifiable(_cache);
  }

  Future<bool> hasCertificate(String courseId) async {
    if (!_loaded) await _load();
    return _cache.any((c) => c.courseId == courseId);
  }

  Future<bool> checkAndGenerateCertificate(String courseId, String courseName, String userName, int totalLessons, int completedCount) async {
    if (completedCount < totalLessons) return false;
    if (await hasCertificate(courseId)) return false;

    final certId = _generateCertificateId();
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final cert = CourseCertificate(
      id: '${courseId}_cert_${now.millisecondsSinceEpoch}',
      courseId: courseId,
      courseName: courseName,
      userName: userName,
      completionDate: dateStr,
      certificateId: certId,
    );

    final db = await DatabaseHelper.instance.database;
    if (db != null) {
      try {
        await db.insert('course_certificates', cert.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      } catch (_) {
        try {
          final prefs = await SharedPreferences.getInstance();
          final list = prefs.getStringList('course_certificates') ?? [];
          list.add(
            '${cert.id}||${cert.courseId}||${cert.courseName}||${cert.userName}||${cert.completionDate}||${cert.certificateId}');
          await prefs.setStringList('course_certificates', list);
        } catch (_) {}
      }
    }
    _cache.add(cert);
    return true;
  }

  Future<void> generatePdf(CourseCertificate cert) async {
    final pdf = await _buildPdf(cert);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/certificate_${cert.certificateId}.pdf');
    await file.writeAsBytes(await pdf.save());
    await Printing.sharePdf(bytes: await pdf.save(), filename: file.path);
  }

  Future<void> downloadPdf(CourseCertificate cert) async {
    final pdf = await _buildPdf(cert);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/certificate_${cert.certificateId}.pdf');
    await file.writeAsBytes(await pdf.save());
    await Printing.sharePdf(bytes: await pdf.save(), filename: file.path);
  }

  String _generateCertificateId() {
    final r = Random();
    final nums = List.generate(8, (_) => r.nextInt(10)).join();
    return 'CERT-$nums';
  }

  Future<pw.Document> _buildPdf(CourseCertificate cert) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (ctx) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColor.fromHex('#D4AF37'), width: 4),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(16)),
            ),
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              children: [
                pw.SizedBox(height: 20),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#D4AF37'),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Text(
                    'شهادة إتمام',
                    style: pw.TextStyle(fontSize: 36, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#1A1A2E')),
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  'نشهد بأن',
                  style: pw.TextStyle(fontSize: 20, color: PdfColor.fromHex('#666666')),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  cert.userName,
                  style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#1A1A2E')),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  'قد أتم بنجاح المسار التعليمي',
                  style: pw.TextStyle(fontSize: 18, color: PdfColor.fromHex('#666666')),
                ),
                pw.SizedBox(height: 16),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#1A1A2E'),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Text(
                    cert.courseName,
                    style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#FFFFFF')),
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text('تاريخ الإكمال', style: pw.TextStyle(fontSize: 12, color: PdfColor.fromHex('#999999'))),
                        pw.SizedBox(height: 4),
                        pw.Text(cert.completionDate, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 40),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#F5F5F5'),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Text(
                    'رقم الشهادة: ${cert.certificateId}',
                    style: pw.TextStyle(fontSize: 12, color: PdfColor.fromHex('#999999'), fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 40),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text('Code Master', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#D4AF37'))),
                        pw.Text('منصة تعليم البرمجة', style: pw.TextStyle(fontSize: 11, color: PdfColor.fromHex('#999999'))),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    return pdf;
  }

  Future<void> _load() async {
    final db = await DatabaseHelper.instance.database;
    if (db != null) {
      try {
        final maps = await db.query('course_certificates', orderBy: 'completion_date DESC');
        _cache = maps.map((m) => CourseCertificate.fromMap(m)).toList();
      } catch (_) {
        _cache = [];
      }
    } else {
      try {
        final prefs = await SharedPreferences.getInstance();
        final list = prefs.getStringList('course_certificates') ?? [];
        _cache = list.map((s) {
          final parts = s.split('||');
          return CourseCertificate(
            id: parts[0], courseId: parts[1], courseName: parts[2],
            userName: parts[3], completionDate: parts[4], certificateId: parts[5],
          );
        }).toList();
      } catch (_) {
        _cache = [];
      }
    }
    _loaded = true;
  }
}
