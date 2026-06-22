import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class TimezoneConverterPage extends StatefulWidget {
  const TimezoneConverterPage({super.key});

  @override
  State<TimezoneConverterPage> createState() => _TimezoneConverterPageState();
}

class _TimezoneConverterPageState extends State<TimezoneConverterPage> {
  String _fromZone = 'Africa/Algiers';
  String _toZone = 'America/New_York';
  DateTime _now = DateTime.now();

  final List<String> _popularZones = [
    'Africa/Algiers',
    'America/New_York',
    'Europe/London',
    'Asia/Dubai',
    'Asia/Tokyo',
    'Europe/Paris',
    'Asia/Riyadh',
    'Australia/Sydney',
  ];

  String _formatTime(DateTime dt, String zoneName) {
    try {
      final location = tz.getLocation(zoneName);
      final localized = tz.TZDateTime.from(dt, location);
      return "${localized.hour.toString().padLeft(2, '0')}:${localized.minute.toString().padLeft(2, '0')}:${localized.second.toString().padLeft(2, '0')}";
    } catch (e) {
      return "--:--:--";
    }
  }

  String _getOffset(String zoneName) {
    try {
      final location = tz.getLocation(zoneName);
      final now = tz.TZDateTime.now(location);
      final offset = now.timeZoneOffset;
      final hours = offset.inHours;
      final minutes = offset.inMinutes.remainder(60).abs();
      return "GMT ${hours >= 0 ? '+' : ''}$hours:${minutes.toString().padLeft(2, '0')}";
    } catch (e) {
      return "GMT +0:00";
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول المناطق الزمنية',
        'from': 'من منطقة',
        'to': 'إلى منطقة',
        'current': 'الوقت الحالي:',
        'diff': 'فرق التوقيت:',
      },
      'en': {
        'title': 'Timezone Converter',
        'from': 'From Timezone',
        'to': 'To Timezone',
        'current': 'Current Time:',
        'diff': 'Time Difference:',
      },
      'fr': {
        'title': 'Convertisseur de fuseau',
        'from': 'De fuseau horaire',
        'to': 'Vers fuseau horaire',
        'current': 'Heure actuelle :',
        'diff': 'Décalage :',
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildZoneSelector(_t('from'), _fromZone, (v) => setState(() => _fromZone = v!)),
              const SizedBox(height: 16),
              const Icon(Remix.arrow_up_down_line, color: AppTheme.accentGold),
              const SizedBox(height: 16),
              _buildZoneSelector(_t('to'), _toZone, (v) => setState(() => _toZone = v!)),
              const SizedBox(height: 48),
              _buildTimeDisplay(_fromZone, isSource: true),
              const SizedBox(height: 16),
              _buildTimeDisplay(_toZone),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZoneSelector(String label, String value, Function(String?) onChanged) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: AppTheme.surfaceDark,
            underline: Container(),
            items: _popularZones.map((String zone) {
              return DropdownMenuItem<String>(
                value: zone,
                child: Text(zone.split('/').last.replaceAll('_', ' '), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeDisplay(String zoneName, {bool isSource = false}) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: isSource ? Colors.white10 : AppTheme.accentGold,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(zoneName.split('/').last.replaceAll('_', ' '), style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
              Text(_getOffset(zoneName), style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
          Text(
            _formatTime(_now, zoneName),
            style: TextStyle(color: isSource ? Colors.white : AppTheme.accentGold, fontSize: 32, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}
