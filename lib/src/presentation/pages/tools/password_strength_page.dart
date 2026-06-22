import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class PasswordStrengthPage extends StatefulWidget {
  const PasswordStrengthPage({super.key});

  @override
  State<PasswordStrengthPage> createState() => _PasswordStrengthPageState();
}

class _PasswordStrengthPageState extends State<PasswordStrengthPage> {
  final TextEditingController _controller = TextEditingController();
  double _strength = 0;
  String _message = "";
  Color _strengthColor = AppTheme.errorRed;
  bool _obscureText = true;

  void _checkStrength(String password) {
    double strength = 0;
    if (password.length >= 8) strength += 0.2;
    if (password.length >= 12) strength += 0.2;
    if (password.contains(RegExp(r'[A-Z]'))) strength += 0.2;
    if (password.contains(RegExp(r'[0-9]'))) strength += 0.2;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.2;

    setState(() {
      _strength = strength;
      if (_strength < 0.4) {
        _message = _t('weak');
        _strengthColor = AppTheme.errorRed;
      } else if (_strength < 0.8) {
        _message = _t('medium');
        _strengthColor = AppTheme.warningOrange;
      } else {
        _message = _t('strong');
        _strengthColor = AppTheme.successGreen;
      }
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'فحص قوة كلمة المرور',
        'hint': 'أدخل كلمة المرور هنا...',
        'weak': 'ضعيفة جداً ⚠️',
        'medium': 'متوسطة - يمكن تحسينها 🛡️',
        'strong': 'قوية جداً! ✅',
        'tip1': 'استخدم 12 حرفاً على الأقل.',
        'tip2': 'أضف أرقاماً ورموزاً خاصة.',
        'tip3': 'امزج بين الأحرف الكبيرة والصغيرة.',
      },
      'en': {
        'title': 'Password Strength',
        'hint': 'Enter password here...',
        'weak': 'Very Weak ⚠️',
        'medium': 'Medium - Could be better 🛡️',
        'strong': 'Very Strong! ✅',
        'tip1': 'Use at least 12 characters.',
        'tip2': 'Add numbers and special symbols.',
        'tip3': 'Mix uppercase and lowercase letters.',
      },
      'fr': {
        'title': 'Force du mot de passe',
        'hint': 'Entrez le mot de passe ici...',
        'weak': 'Très faible ⚠️',
        'medium': 'Moyen - Peut être amélioré 🛡️',
        'strong': 'Très fort ! ✅',
        'tip1': 'Utilisez au moins 12 caractères.',
        'tip2': 'Ajoutez des chiffres et des symboles.',
        'tip3': 'Mélangez majuscules et minuscules.',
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
                    TextField(
                      controller: _controller,
                      obscureText: _obscureText,
                      style: const TextStyle(color: Colors.white),
                      onChanged: _checkStrength,
                      decoration: InputDecoration(
                        hintText: _t('hint'),
                        hintStyle: const TextStyle(color: Colors.white24),
                        suffixIcon: IconButton(
                          icon: Icon(_obscureText ? Remix.eye_off_line : Remix.eye_line, color: Colors.white38),
                          onPressed: () => setState(() => _obscureText = !_obscureText),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _strength,
                        minHeight: 12,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(_strengthColor),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(_message, style: TextStyle(color: _strengthColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _buildTip(Remix.character_recognition_line, _t('tip1')),
              _buildTip(Remix.hashtag, _t('tip2')),
              _buildTip(Remix.font_size, _t('tip3')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accentGold, size: 20),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14))),
        ],
      ),
    );
  }
}
