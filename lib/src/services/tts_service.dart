import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService instance = TtsService._();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isCurrentlySpeaking = false;

  TtsService._();

  Future<void> init() async {
    await _flutterTts.setLanguage('ar-SA');
    await _flutterTts.setSpeechRate(1.0);
    await _flutterTts.setVolume(0.8);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setCompletionHandler(() {
      _isCurrentlySpeaking = false;
    });

    _flutterTts.setErrorHandler((msg) {
      _isCurrentlySpeaking = false;
      debugPrint("TTS error: $msg");
    });
  }

  Future<void> speak(String text, {String language = 'ar-SA'}) async {
    if (text.isEmpty) return;
    _isCurrentlySpeaking = true;
    await _flutterTts.setLanguage(language);
    await _flutterTts.speak(text);
  }

  Future<void> speakMixed(String text) async {
    if (text.isEmpty) return;
    _isCurrentlySpeaking = true;

    final segments = _splitByLanguage(text);
    for (final seg in segments) {
      if (!_isCurrentlySpeaking) break;
      await _flutterTts.setLanguage(seg.language);
      await _flutterTts.speak(seg.text);
      await Future.delayed(const Duration(milliseconds: 100));
    }

    _isCurrentlySpeaking = false;
  }

  List<_TtsSegment> _splitByLanguage(String text) {
    final result = <_TtsSegment>[];
    final arabicRegex = RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]');
    final frenchRegex = RegExp(r'[àâçéèêëîïôûùüÿœæÀÂÇÉÈÊËÎÏÔÛÙÜŸŒÆ]');

    String currentText = '';
    String currentLang = '';

    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      final isArabic = arabicRegex.hasMatch(char);
      final isFrench = frenchRegex.hasMatch(char);
      final isLatin = char.codeUnitAt(0) < 256 && !isArabic && !isFrench;
      String lang;
      if (isArabic) {
        lang = 'ar-SA';
      } else if (isFrench) {
        lang = 'fr-FR';
      } else if (isLatin) {
        lang = 'en-US';
      } else {
        lang = currentLang;
      }

      if (currentText.isNotEmpty && lang != currentLang) {
        result.add(_TtsSegment(currentText.trim(), currentLang));
        currentText = '';
      }
      currentLang = lang;
      currentText += char;
    }

    if (currentText.trim().isNotEmpty) {
      result.add(_TtsSegment(currentText.trim(), currentLang));
    }

    return result;
  }

  Future<void> stop() async {
    _isCurrentlySpeaking = false;
    await _flutterTts.stop();
  }

  Future<void> pause() async {
    await _flutterTts.pause();
  }

  Future<bool> isSpeaking() async {
    return _isCurrentlySpeaking;
  }

  FlutterTts get engine => _flutterTts;

  Future<void> setLanguage(String languageCode) async {
    await _flutterTts.setLanguage(languageCode);
  }

  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  Future<void> setVolume(double volume) async {
    await _flutterTts.setVolume(volume);
  }
}

class _TtsSegment {
  final String text;
  final String language;
  const _TtsSegment(this.text, this.language);
}
