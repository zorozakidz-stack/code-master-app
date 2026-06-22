import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/foundation.dart';

@JS()
external JSObject get globalThis;

class PyodideService {
  static final PyodideService instance = PyodideService._();
  PyodideService._();

  bool _initialized = false;
  bool _loading = false;

  Future<bool> initialize() async {
    if (_initialized) return true;
    if (!kIsWeb) return false;
    if (_loading) return false;
    _loading = true;
    try {
      final promise = globalThis.getProperty('pyodideReadyPromise'.toJS) as JSPromise;
      await promise.toDart;
      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('Pyodide init error: $e');
      return false;
    } finally {
      _loading = false;
    }
  }

  Future<String> runPython(String code) async {
    if (!kIsWeb) return '⚠️ التنفيذ متاح فقط على المتصفح.';
    if (_loading) return '⏳ جاري تحميل محرك Python...';
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) return '⚠️ فشل تحميل محرك Python.';
    }
    try {
      final pyodide = globalThis.getProperty('pyodide'.toJS) as JSObject;
      final indented = code.split('\n').map((l) => '    $l').join('\n');
      final wrapped = '''
import sys, io
sys.stdout = io.StringIO()
try:
$indented
except Exception as e:
    sys.stdout.write(str(e))
__out__ = sys.stdout.getvalue()
sys.stdout = sys.__stdout__
__out__
''';
      final result = pyodide.callMethod('runPython'.toJS, [wrapped.toJS].toJS);
      return (result as JSString?)?.toDart ?? '';
    } catch (e) {
      return 'خطأ: $e';
    }
  }

  Future<String> runPythonRaw(String code) async {
    if (!kIsWeb) return '⚠️ التنفيذ متاح فقط على المتصفح.';
    if (_loading) return '⏳ جاري تحميل محرك Python...';
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) return '⚠️ فشل تحميل محرك Python.';
    }
    try {
      final pyodide = globalThis.getProperty('pyodide'.toJS) as JSObject;
      final result = pyodide.callMethod('runPython'.toJS, [code.toJS].toJS);
      return (result as JSString?)?.toDart ?? '';
    } catch (e) {
      return 'خطأ: $e';
    }
  }

  bool get isInitialized => _initialized;
  bool get isLoading => _loading;
  bool get isAvailable => kIsWeb;
}
