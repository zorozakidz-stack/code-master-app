import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/models/job_model.dart';
import '../widgets/glass_card.dart';

class JobDetailPage extends StatefulWidget {
  final String jobId;
  const JobDetailPage({super.key, required this.jobId});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  JobModel? _job;
  List<JobApplicationModel> _applications = [];
  bool _isLoading = true;
  bool _isOwner = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadJobDetails();
  }

  Future<void> _loadJobDetails() async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db!.query('jobs', where: 'id = ?', whereArgs: [widget.jobId]);
    
    if (maps.isNotEmpty) {
      final job = JobModel.fromMap(maps.first);
      final isOwner = job.postedBy == 'local_user' || job.postedBy == 'default_admin';
      
      if (isOwner) {
        final appMaps = await db.query('job_applications', where: 'job_id = ?', whereArgs: [widget.jobId]);
        _applications = appMaps.map((m) => JobApplicationModel.fromMap(m)).toList();
      }

      setState(() {
        _job = job;
        _isOwner = isOwner;
        _isLoading = false;
      });
    }
  }

  Future<void> _submitApplication() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى ملء الاسم والبريد الإلكتروني'), backgroundColor: AppTheme.errorRed)
      );
      return;
    }

    final db = await DatabaseHelper.instance.database;
    final uuid = const Uuid();
    
    await db!.insert('job_applications', {
      'id': uuid.v4(),
      'job_id': widget.jobId,
      'applicant_name': _nameController.text,
      'applicant_email': _emailController.text,
      'applicant_message': _messageController.text,
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.rawUpdate('UPDATE jobs SET applicants_count = applicants_count + 1 WHERE id = ?', [widget.jobId]);

    if (mounted) {
      _showSuccessDialog();
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
      _loadJobDetails();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 64)
                .animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            Text('تم التقديم بنجاح!', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24)),
            const SizedBox(height: 12),
            const Text('سيتواصل معك صاحب العمل في حال تمت الموافقة على طلبك.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('حسناً'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.accentGold)));
    if (_job == null) return const Scaffold(body: Center(child: Text('الوظيفة غير موجودة')));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildJobHeader(context)
                          .animate().fadeIn().slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 32), // Mission 1
                      _buildStatsRow(context)
                          .animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 32), // Mission 1
                      _buildDescriptionSection(context)
                          .animate().fadeIn(delay: 400.ms),
                      const SizedBox(height: 32), // Mission 1
                      if (_isOwner) 
                        _buildApplicantsList(context) 
                      else 
                        _buildApplicationForm(context),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () => context.pop(),
          ),
          Text('تفاصيل الوظيفة', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            icon: const Icon(Remix.share_forward_line, color: AppTheme.accentGold, size: 24),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildJobHeader(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Remix.building_2_fill, color: AppTheme.accentGold, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_job!.title, style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 4),
                Text(_job!.company, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Remix.map_pin_2_line, size: 14, color: Colors.white38),
                    const SizedBox(width: 4),
                    Text(_job!.location, style: const TextStyle(color: Colors.white38, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildStatItem(context, Remix.wallet_3_fill, 'الراتب المتوقع', _job!.salary)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatItem(context, Remix.briefcase_fill, 'نوع العمل', _job!.type)),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String label, String value) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.accentGold, size: 20),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'الوصف والمتطلبات', Remix.file_list_3_line),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_job!.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6, color: Colors.white.withValues(alpha: 0.8))),
              Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Divider(color: Colors.white.withValues(alpha: 0.05), height: 1)),
              Text('المتطلبات الأساسية:', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 12),
              Text(_job!.requirements, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6, color: Colors.white.withValues(alpha: 0.8))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.accentGold, size: 22),
        const SizedBox(width: 12),
        Text(title, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 20)),
      ],
    );
  }

  Widget _buildApplicationForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'قدم طلبك الآن', Remix.send_plane_fill),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildInput('الاسم الكامل', _nameController, Remix.user_3_line),
              const SizedBox(height: 16),
              _buildInput('البريد الإلكتروني', _emailController, Remix.mail_send_line),
              const SizedBox(height: 16),
              _buildInput('رسالة للمعلن (اختياري)', _messageController, Remix.chat_smile_2_line, maxLines: 4),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52, // Mission 4
                child: ElevatedButton(
                  onPressed: _submitApplication,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Mission 4
                  ),
                  child: const Text('إرسال طلب التوظيف', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildApplicantsList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionHeader(context, 'المتقدمون للوظيفة', Remix.group_line),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Text('${_applications.length} طلبات', style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_applications.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                children: [
                  const Icon(Remix.user_search_line, size: 64, color: Colors.white10),
                  const SizedBox(height: 16),
                  const Text('لا يوجد متقدمون حتى الآن', style: TextStyle(color: Colors.white24)),
                ],
              ),
            ),
          )
        else
          ..._applications.asMap().entries.map((entry) {
            final i = entry.key;
            final app = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.accentGold.withValues(alpha: 0.1),
                          child: Text(app.applicantName[0], style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(app.applicantName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(app.applicantEmail, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 20),
                      ],
                    ),
                    if (app.applicantMessage.isNotEmpty) ...[
                      Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(color: Colors.white.withValues(alpha: 0.05), height: 1)),
                      Text(app.applicantMessage, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
                    ],
                  ],
                ),
              ),
            ).animate().fadeIn(delay: (i * 100).ms).slideX(begin: 0.1, end: 0);
          }),
      ],
    );
  }

  Widget _buildInput(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38, fontSize: 13),
          prefixIcon: Icon(icon, color: AppTheme.accentGold, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}
