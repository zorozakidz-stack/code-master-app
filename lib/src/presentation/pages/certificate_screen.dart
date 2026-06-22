import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../../data/models/course_certificate.dart';
import '../../services/certificate_service.dart';
import '../widgets/share_card.dart';

class CertificateScreen extends StatefulWidget {
  final CourseCertificate certificate;
  const CertificateScreen({super.key, required this.certificate});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  final GlobalKey _shareKey = GlobalKey();

  Future<void> _shareCertificate(BuildContext context) async {
    final c = widget.certificate;
    await captureAndShareCard(
      repaintKey: _shareKey,
      context: context,
      text: '🎓 حصلت على شهادة إتمام مسار ${c.courseName} في Code Master!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.certificate;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('شهادة إتمام'),
        backgroundColor: bgColor,
        actions: [
          IconButton(
            icon: const Icon(Remix.share_line),
            tooltip: 'مشاركة',
            onPressed: () => _shareCertificate(context),
          ),
          IconButton(
            icon: const Icon(Remix.download_2_line),
            tooltip: 'تنزيل PDF',
            onPressed: () => CertificateService.instance.downloadPdf(c),
          ),
        ],
      ),
      body: Stack(
        children: [
          Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.accentGold, width: 4),
              borderRadius: BorderRadius.circular(16),
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              boxShadow: [
                BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.2), blurRadius: 20),
              ],
            ),
            child: Column(
              children: [
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'شهادة إتمام',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
                  ),
                ),
                const SizedBox(height: 30),
                Text('نشهد بأن', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                const SizedBox(height: 12),
                Text(
                  c.userName,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
                ),
                const SizedBox(height: 12),
                Text('قد أتم بنجاح المسار التعليمي', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    c.courseName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),
                Text('تاريخ الإكمال', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                const SizedBox(height: 4),
                Text(c.completionDate, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'رقم الشهادة: ${c.certificateId}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Code Master', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
                Text('منصة تعليم البرمجة', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                const SizedBox(height: 40),
                SizedBox(
                  width: 200,
                  child: ElevatedButton.icon(
                    onPressed: () => CertificateService.instance.downloadPdf(c),
                    icon: const Icon(Remix.download_2_line),
                    label: const Text('تنزيل PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
          Offstage(
            child: RepaintBoundary(
              key: _shareKey,
              child: ShareCard(
                userName: c.userName,
                achievementTitle: 'شهادة إتمام مسار',
                achievementDetail: c.courseName,
                dateText: c.completionDate,
                icon: Remix.award_fill,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
