import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class CalorieCalculatorPage extends StatefulWidget {
  const CalorieCalculatorPage({super.key});

  @override
  State<CalorieCalculatorPage> createState() => _CalorieCalculatorPageState();
}

class _CalorieCalculatorPageState extends State<CalorieCalculatorPage> {
  final TextEditingController _weightController = TextEditingController(text: "70");
  final TextEditingController _heightController = TextEditingController(text: "170");
  final TextEditingController _ageController = TextEditingController(text: "25");
  String _gender = 'Male';
  String _activity = 'Sedentary';
  double _bmr = 0;
  double _tdee = 0;

  final Map<String, double> _activityLevels = {
    'Sedentary': 1.2,
    'Light': 1.375,
    'Moderate': 1.55,
    'Active': 1.725,
    'Very Active': 1.9,
  };

  void _calculate() {
    double weight = double.tryParse(_weightController.text) ?? 0;
    double height = double.tryParse(_heightController.text) ?? 0;
    double age = double.tryParse(_ageController.text) ?? 0;

    if (weight > 0 && height > 0 && age > 0) {
      setState(() {
        if (_gender == 'Male') {
          _bmr = 88.362 + (13.397 * weight) + (4.799 * height) - (5.677 * age);
        } else {
          _bmr = 447.593 + (9.247 * weight) + (3.098 * height) - (4.330 * age);
        }
        _tdee = _bmr * _activityLevels[_activity]!;
      });
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة السعرات الحرارية',
        'weight': 'الوزن (كجم)',
        'height': 'الطول (سم)',
        'age': 'العمر',
        'gender': 'الجنس',
        'male': 'ذكر',
        'female': 'أنثى',
        'activity': 'مستوى النشاط',
        'calc': 'احسب الاحتياج اليومي',
        'bmr': 'معدل الأيض الأساسي (BMR)',
        'tdee': 'السعرات اليومية للمحافظة على الوزن',
        'Sedentary': 'خامل (قليل الحركة)',
        'Light': 'نشاط خفيف',
        'Moderate': 'نشاط متوسط',
        'Active': 'نشط جداً',
        'Very Active': 'نشاط فائق',
      },
      'en': {
        'title': 'Calorie Calculator',
        'weight': 'Weight (kg)',
        'height': 'Height (cm)',
        'age': 'Age',
        'gender': 'Gender',
        'male': 'Male',
        'female': 'Female',
        'activity': 'Activity Level',
        'calc': 'Calculate Daily Needs',
        'bmr': 'Base Metabolic Rate (BMR)',
        'tdee': 'Daily Calories for Maintenance',
        'Sedentary': 'Sedentary',
        'Light': 'Light Activity',
        'Moderate': 'Moderate Activity',
        'Active': 'Active',
        'Very Active': 'Very Active',
      },
      'fr': {
        'title': 'Calculateur de calories',
        'weight': 'Poids (kg)',
        'height': 'Taille (cm)',
        'age': 'Âge',
        'gender': 'Genre',
        'male': 'Homme',
        'female': 'Femme',
        'activity': 'Niveau d\'activité',
        'calc': 'Calculer les besoins',
        'bmr': 'Métabolisme de base (BMR)',
        'tdee': 'Calories quotidiennes de maintien',
        'Sedentary': 'Sédentaire',
        'Light': 'Activité légère',
        'Moderate': 'Activité modérée',
        'Active': 'Actif',
        'Very Active': 'Très actif',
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
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_weightController, _t('weight'), Remix.scales_line)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField(_heightController, _t('height'), Remix.ruler_line)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_ageController, _t('age'), Remix.calendar_event_line)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_t('gender'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              DropdownButton<String>(
                                value: _gender,
                                isExpanded: true,
                                dropdownColor: AppTheme.surfaceDark,
                                items: ['Male', 'Female'].map((String val) {
                                  return DropdownMenuItem<String>(
                                    value: val,
                                    child: Text(_t(val.toLowerCase()), style: const TextStyle(color: Colors.white)),
                                  );
                                }).toList(),
                                onChanged: (val) => setState(() => _gender = val!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t('activity'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        DropdownButton<String>(
                          value: _activity,
                          isExpanded: true,
                          dropdownColor: AppTheme.surfaceDark,
                          items: _activityLevels.keys.map((String val) {
                            return DropdownMenuItem<String>(
                              value: val,
                              child: Text(_t(val), style: const TextStyle(color: Colors.white, fontSize: 13)),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _activity = val!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_tdee > 0) ...[
                const SizedBox(height: 48),
                _buildResultCard(_t('bmr'), _bmr.toInt().toString(), "Kcal"),
                const SizedBox(height: 16),
                _buildResultCard(_t('tdee'), _tdee.toInt().toString(), "Kcal", isPrimary: true),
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
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
        prefixIcon: Icon(icon, color: AppTheme.accentGold, size: 18),
      ),
    );
  }

  Widget _buildResultCard(String label, String value, String unit, {bool isPrimary = false}) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: isPrimary ? AppTheme.accentGold : Colors.white10,
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: TextStyle(color: isPrimary ? AppTheme.accentGold : Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Text(unit, style: const TextStyle(color: Colors.white38, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }
}
