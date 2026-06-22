class PyodideService {
  static final PyodideService instance = PyodideService._();
  PyodideService._();

  Future<bool> initialize() async => false;
  Future<String> runPython(String code) async => '⚠️ التنفيذ متاح فقط على المتصفح.';
  Future<String> runPythonRaw(String code) async => '⚠️ التنفيذ متاح فقط على المتصفح.';

  bool get isInitialized => false;
  bool get isLoading => false;
  bool get isAvailable => false;
}
