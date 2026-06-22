import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../widgets/glass_card.dart';

class AddJobPage extends StatefulWidget {
  const AddJobPage({super.key});

  @override
  State<AddJobPage> createState() => _AddJobPageState();
}

class _AddJobPageState extends State<AddJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _emailController = TextEditingController();
  String _selectedType = 'دوام كامل';

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitJob() async {
    if (!_formKey.currentState!.validate()) return;

    final db = await DatabaseHelper.instance.database;
    final uuid = const Uuid();
    final now = DateTime.now().toIso8601String();

    final jobData = {
      'id': uuid.v4(),
      'title': _titleController.text,
      'company': _companyController.text,
      'location': _locationController.text,
      'type': _selectedType,
      'salary': _salaryController.text,
      'description': _descriptionController.text,
      'requirements': _requirementsController.text,
      'contact_email': _emailController.text,
      'posted_by': 'local_user',
      'posted_by_name': 'مستخدم كود ماستر',
      'applicants_count': 0,
      'is_active': 1,
      'created_at': now
    };

    await db!.insert('jobs', jobData);
    
    if (mounted) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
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
            Text('تم النشر بنجاح!', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24)),
            const SizedBox(height: 12),
            const Text('لقد تم نشر فرصتك الوظيفية للمجتمع بنجاح.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.pop();
                },
                child: const Text('تم'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context)
                            .animate().fadeIn().slideY(begin: 0.1, end: 0),
                        const SizedBox(height: 32),
                        GlassCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              _buildTextField('عنوان الوظيفة', _titleController, Remix.briefcase_4_line, 'مثال: مطور فلاتر'),
                              const SizedBox(height: 16),
                              _buildTextField('اسم الشركة', _companyController, Remix.building_4_line, 'مثال: شركة مسار التقنية'),
                              const SizedBox(height: 16),
                              _buildTextField('الموقع', _locationController, Remix.map_pin_3_line, 'مثال: الرياض أو عن بعد'),
                              const SizedBox(height: 16),
                              _buildDropdown(),
                              const SizedBox(height: 16),
                              _buildTextField('الراتب المتوقع', _salaryController, Remix.money_dollar_box_line, 'مثال: 3000-4000\$'),
                              const SizedBox(height: 16),
                              _buildTextField('وصف الوظيفة', _descriptionController, Remix.file_list_3_line, 'اكتب وصفاً مفصلاً للمهام...', maxLines: 5),
                              const SizedBox(height: 16),
                              _buildTextField('المتطلبات', _requirementsController, Remix.list_check_3, 'مثال: خبرة 3 سنوات في فلاتر...', maxLines: 3),
                              const SizedBox(height: 16),
                              _buildTextField('البريد الإلكتروني للتواصل', _emailController, Remix.mail_send_line, 'example@company.com', isEmail: true),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 52, // Mission 4
                          child: ElevatedButton(
                            onPressed: _submitJob,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentGold,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Mission 4
                            ),
                            child: const Text('نشر الوظيفة الآن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ),
                        const SizedBox(height: 60),
                      ],
                    ),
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
          Text('إضافة فرصة وظيفية', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(width: 48), // Spacer
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('شارك الفرص 💼', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text('ساهم في نمو المجتمع البرمجي بنشر الفرص المتاحة لديك.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, String hint, {int maxLines = 1, bool isEmail = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: TextFormField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
              prefixIcon: Icon(icon, color: Colors.white38, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'هذا الحقل مطلوب';
              if (isEmail && !v.contains('@')) return 'يرجى إدخال بريد إلكتروني صحيح';
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown() {
    final types = ['دوام كامل', 'دوام جزئي', 'عن بعد', 'تطوعي'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('نوع الوظيفة', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedType,
              isExpanded: true,
              dropdownColor: AppTheme.surfaceDark,
              icon: const Icon(Remix.arrow_down_s_line, color: AppTheme.accentGold),
              style: const TextStyle(color: Colors.white),
              items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
          ),
        ),
      ],
    );
  }
}
