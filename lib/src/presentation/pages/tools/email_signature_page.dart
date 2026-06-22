import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class EmailSignaturePage extends StatefulWidget {
  const EmailSignaturePage({super.key});

  @override
  State<EmailSignaturePage> createState() => _EmailSignaturePageState();
}

class _EmailSignaturePageState extends State<EmailSignaturePage> {
  final TextEditingController _nameController = TextEditingController(text: "John Doe");
  final TextEditingController _jobController = TextEditingController(text: "Senior Developer");
  final TextEditingController _companyController = TextEditingController(text: "Tech Solutions");
  final TextEditingController _phoneController = TextEditingController(text: "+1 234 567 890");
  final TextEditingController _siteController = TextEditingController(text: "www.techsol.com");

  String _htmlResult = "";

  void _generate() {
    String name = _nameController.text;
    String job = _jobController.text;
    String company = _companyController.text;
    String phone = _phoneController.text;
    String site = _siteController.text;

    setState(() {
      _htmlResult = '''
<div style="font-family: Arial, sans-serif; color: #333; line-height: 1.5;">
  <strong style="font-size: 18px; color: #D4AF37;">$name</strong><br>
  <span style="color: #666;">$job</span> | <strong>$company</strong><br>
  <hr style="border: none; border-top: 1px solid #ddd; margin: 10px 0;">
  <span style="color: #888;">📞 $phone</span><br>
  <a href="https://$site" style="color: #D4AF37; text-decoration: none;">🌐 $site</a>
</div>
''';
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد توقيع البريد الإلكتروني',
        'name': 'الاسم الكامل',
        'job': 'المسمى الوظيفي',
        'company': 'الشركة',
        'phone': 'رقم الهاتف',
        'site': 'الموقع الإلكتروني',
        'generate': 'توليد التوقيع',
        'preview': 'المعاينة البصرية',
        'html': 'كود HTML للتوقيع',
        'copy': 'تم نسخ كود HTML!',
      },
      'en': {
        'title': 'Email Signature Generator',
        'name': 'Full Name',
        'job': 'Job Title',
        'company': 'Company',
        'phone': 'Phone Number',
        'site': 'Website',
        'generate': 'Generate Signature',
        'preview': 'Visual Preview',
        'html': 'HTML Code',
        'copy': 'HTML Copied!',
      },
      'fr': {
        'title': 'Générateur de signature',
        'name': 'Nom complet',
        'job': 'Poste',
        'company': 'Entreprise',
        'phone': 'Téléphone',
        'site': 'Site web',
        'generate': 'Générer',
        'preview': 'Aperçu visuel',
        'html': 'Code HTML',
        'copy': 'HTML copié !',
      }
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_t('title'))),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildTextField(_nameController, _t('name'), Remix.user_line),
                    const SizedBox(height: 16),
                    _buildTextField(_jobController, _t('job'), Remix.briefcase_line),
                    const SizedBox(height: 16),
                    _buildTextField(_companyController, _t('company'), Remix.building_line),
                    const SizedBox(height: 16),
                    _buildTextField(_phoneController, _t('phone'), Remix.phone_line),
                    const SizedBox(height: 16),
                    _buildTextField(_siteController, _t('site'), Remix.global_line),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _generate,
                child: Text(_t('generate')),
              ),
              if (_htmlResult.isNotEmpty) ...[
                const SizedBox(height: 48),
                Text(_t('preview'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_nameController.text, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("${_jobController.text} | ${_companyController.text}", style: const TextStyle(color: Colors.black54, fontSize: 12)),
                        const Divider(height: 20),
                        Text("📞 ${_phoneController.text}", style: const TextStyle(color: Colors.black38, fontSize: 12)),
                        Text("🌐 ${_siteController.text}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Text(_t('html'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Stack(
                  children: [
                    TextField(
                      controller: TextEditingController(text: _htmlResult),
                      readOnly: true,
                      maxLines: 5,
                      style: const TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: 11),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.black.withValues(alpha: 0.2),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        icon: const Icon(Remix.file_copy_line, color: AppTheme.accentGold, size: 20),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _htmlResult));
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
        prefixIcon: Icon(icon, color: AppTheme.accentGold, size: 18),
      ),
    );
  }
}
