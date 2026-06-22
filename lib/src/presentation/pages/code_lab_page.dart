import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:highlight/languages/python.dart';
import 'package:highlight/languages/javascript.dart';
import 'package:highlight/languages/java.dart';
import 'package:highlight/languages/cpp.dart';
import 'package:highlight/languages/dart.dart';
import 'package:highlight/languages/sql.dart';
import 'package:highlight/languages/ruby.dart';
import 'package:highlight/languages/go.dart';
import 'package:highlight/languages/rust.dart';
import 'package:highlight/languages/kotlin.dart';
import 'package:highlight/languages/swift.dart';
import 'package:highlight/languages/php.dart';
import 'package:highlight/languages/typescript.dart';
import 'package:highlight/languages/cs.dart';
import 'package:highlight/languages/matlab.dart';
import 'package:highlight/languages/r.dart';
import 'package:flutter_highlight/themes/monokai-sublime.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class CodeLabPage extends StatefulWidget {
  final String? initialCode;
  final String? initialLanguage;

  const CodeLabPage({super.key, this.initialCode, this.initialLanguage});

  @override
  State<CodeLabPage> createState() => _CodeLabPageState();
}

class _CodeLabPageState extends State<CodeLabPage> {
  late CodeController _codeController;
  String _selectedLanguage = 'Python';
  String _outputText = '';
  bool _isRunning = false;

  final Map<String, dynamic> _languages = {
    'Python': python,
    'JavaScript': javascript,
    'Java': java,
    'C++': cpp,
    'Dart': dart,
    'SQL': sql,
    'Ruby': ruby,
    'Go': go,
    'Rust': rust,
    'Kotlin': kotlin,
    'Swift': swift,
    'PHP': php,
    'TypeScript': typescript,
    'C#': cs,
    'MATLAB': matlab,
    'R': r,
  };

  final Map<String, String> _defaultCodes = {
    'Python': '# اكتب كود Python هنا\nprint("Hello, Code Master!")',
    'JavaScript': '// اكتب كود JavaScript هنا\nconsole.log("Hello, Code Master!");',
    'Java': '// اكتب كود Java هنا\npublic class Main {\n    public static void main(String[] args) {\n        System.out.println("Hello, Code Master!");\n    }\n}',
    'C++': '// اكتب كود C++ هنا\n#include <iostream>\nint main() {\n    std::cout << "Hello, Code Master!" << std::endl;\n    return 0;\n}',
    'Dart': '// اكتب كود Dart هنا\nvoid main() {\n    print("Hello, Code Master!");\n}',
    'SQL': '-- اكتب استعلام SQL هنا\nSELECT * FROM users WHERE active = 1;',
    'Ruby': '# اكتب كود Ruby هنا\nputs "Hello, Code Master!"',
    'Go': '// اكتب كود Go هنا\npackage main\nimport "fmt"\nfunc main() {\n    fmt.Println("Hello, Code Master!")\n}',
    'Rust': '// اكتب كود Rust هنا\nfn main() {\n    println!("Hello, Code Master!");\n}',
    'Kotlin': '// اكتب كود Kotlin هنا\nfun main() {\n    println("Hello, Code Master!")\n}',
    'Swift': '// اكتب كود Swift هنا\nprint("Hello, Code Master!")',
    'PHP': '<?php\n// اكتب كود PHP هنا\necho "Hello, Code Master!";\n?>',
    'TypeScript': '// اكتب كود TypeScript هنا\nconsole.log("Hello, Code Master!");',
    'C#': '// اكتب كود C# هنا\nusing System;\nclass Program {\n    static void Main() {\n        Console.WriteLine("Hello, Code Master!");\n    }\n}',
    'MATLAB': '% اكتب كود MATLAB هنا\ndisp(\'Hello, Code Master!\')',
    'R': '# اكتب كود R هنا\nprint("Hello, Code Master!")',
  };

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.initialLanguage ?? 'Python';
    _codeController = CodeController(
      text: widget.initialCode ?? _defaultCodes[_selectedLanguage],
      language: _languages[_selectedLanguage],
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _onLanguageChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _selectedLanguage = newValue;
        _codeController.language = _languages[_selectedLanguage];
        if (widget.initialCode == null) {
          _codeController.text = _defaultCodes[_selectedLanguage]!;
        }
      });
    }
  }

  Future<void> _runCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() => _outputText = 'لا يوجد كود لتشغيله.');
      return;
    }

    setState(() {
      _isRunning = true;
      _outputText = '';
    });

    // محاكاة وقت التنفيذ
    await Future.delayed(const Duration(milliseconds: 1500));

    String simulationResult = '';

    // منطق المحاكاة البسيط
    try {
      if (_selectedLanguage == 'Python') {
        simulationResult = _simulatePython(code);
      } else if (_selectedLanguage == 'JavaScript' || _selectedLanguage == 'TypeScript') {
        simulationResult = _simulateJS(code);
      } else if (_selectedLanguage == 'Java') {
        simulationResult = _simulateJava(code);
      } else if (_selectedLanguage == 'Dart') {
        simulationResult = _simulateDart(code);
      } else if (_selectedLanguage == 'SQL') {
        simulationResult = 'تم تنفيذ الاستعلام بنجاح.\n(محاكاة: استرجاع 5 صفوف من جدول users)';
      } else {
        simulationResult = 'تم تنفيذ الكود بنجاح (المخرجات غير متوفرة لهذه اللغة حالياً).';
      }
    } catch (e) {
      simulationResult = 'خطأ في التنفيذ: تأكد من صياغة الكود.';
    }

    setState(() {
      _isRunning = false;
      _outputText = simulationResult;
    });
  }

  String _simulatePython(String code) {
    final lines = code.split('\n');
    List<String> results = [];
    for (var line in lines) {
      final printMatch = RegExp(r'print\s*\((.*)\)').firstMatch(line);
      if (printMatch != null) {
        var content = printMatch.group(1)?.trim() ?? '';
        if ((content.startsWith('"') && content.endsWith('"')) || (content.startsWith("'") && content.endsWith("'"))) {
          results.add(content.substring(1, content.length - 1));
        } else if (RegExp(r'^\d+[\+\-\*\/]\d+$').hasMatch(content.replaceAll(' ', ''))) {
          results.add(_calculateSimpleMath(content).toString());
        } else {
          results.add(content);
        }
      }
    }
    return results.isEmpty ? 'تم تنفيذ الكود بنجاح.' : results.join('\n');
  }

  String _simulateJS(String code) {
    final lines = code.split('\n');
    List<String> results = [];
    for (var line in lines) {
      final logMatch = RegExp(r'console\.log\s*\((.*)\)').firstMatch(line);
      if (logMatch != null) {
        var content = logMatch.group(1)?.trim() ?? '';
        if (content.endsWith(';')) content = content.substring(0, content.length - 1);
        if ((content.startsWith('"') && content.endsWith('"')) || (content.startsWith("'") && content.endsWith("'"))) {
          results.add(content.substring(1, content.length - 1));
        } else {
          results.add(content);
        }
      }
    }
    return results.isEmpty ? 'تم تنفيذ الكود بنجاح.' : results.join('\n');
  }

  String _simulateJava(String code) {
    if (code.contains('System.out.println')) {
      final match = RegExp(r'System\.out\.println\s*\("(.*)"\)').firstMatch(code);
      return match?.group(1) ?? 'تم تنفيذ الكود بنجاح.';
    }
    return 'تم تنفيذ الكود بنجاح.';
  }

  String _simulateDart(String code) {
    if (code.contains('print')) {
      final match = RegExp(r'print\s*\("(.*)"\)').firstMatch(code);
      return match?.group(1) ?? 'تم تنفيذ الكود بنجاح.';
    }
    return 'تم تنفيذ الكود بنجاح.';
  }

  double _calculateSimpleMath(String expression) {
    // محاكي عمليات حسابية بسيط جداً (رقمين وعملية واحدة)
    final clean = expression.replaceAll(' ', '');
    if (clean.contains('+')) {
      final parts = clean.split('+');
      return double.parse(parts[0]) + double.parse(parts[1]);
    }
    if (clean.contains('-')) {
      final parts = clean.split('-');
      return double.parse(parts[0]) - double.parse(parts[1]);
    }
    if (clean.contains('*')) {
      final parts = clean.split('*');
      return double.parse(parts[0]) * double.parse(parts[1]);
    }
    if (clean.contains('/')) {
      final parts = clean.split('/');
      return double.parse(parts[0]) / double.parse(parts[1]);
    }
    return 0;
  }

  void _clearCode() {
    setState(() {
      _codeController.text = '';
      _outputText = '';
    });
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _codeController.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ الكود إلى الحافظة 📋')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text('المختبر البرمجي', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_s_line, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Remix.information_line, color: Colors.white70),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: AppTheme.surfaceDark,
                  title: const Text('عن المختبر', style: TextStyle(color: Colors.white)),
                  content: const Text(
                    'هذا المختبر يقوم بمحاكاة تنفيذ الأكواد برمجياً لأغراض تعليمية. لا يتم تشغيل الكود على خادم حقيقي حالياً لضمان الأمان والسرعة.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('فهمت'))
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildToolbar(),
          Expanded(
            child: CodeTheme(
              data: CodeThemeData(styles: monokaiSublimeTheme),
              child: SingleChildScrollView(
                child: CodeField(
                  controller: _codeController,
                  textStyle: const TextStyle(fontFamily: 'monospace', fontSize: 16),
                  lineNumberStyle: const LineNumberStyle(
                    textStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              ),
            ),
          ),
          _buildOutputSection(),
          _buildTemplatesSection(),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF252525),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedLanguage,
                dropdownColor: const Color(0xFF2D2D2D),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                items: _languages.keys.map((String lang) {
                  return DropdownMenuItem<String>(
                    value: lang,
                    child: Text(lang),
                  );
                }).toList(),
                onChanged: _onLanguageChanged,
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Remix.play_fill, color: Color(0xFF2ECC71)),
            onPressed: _isRunning ? null : _runCode,
          ),
          IconButton(
            icon: const Icon(Remix.delete_bin_line, color: Colors.white54),
            onPressed: _clearCode,
          ),
          IconButton(
            icon: const Icon(Remix.file_copy_line, color: Color(0xFF3498DB)),
            onPressed: _copyCode,
          ),
          IconButton(
            icon: const Icon(Remix.share_line, color: AppTheme.accentGold),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('مشاركة الكود ستتوفر قريباً! 🔗')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOutputSection() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                const Icon(Remix.terminal_box_line, size: 16, color: Colors.white38),
                const SizedBox(width: 8),
                const Text('المخرجات:', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
                const Spacer(),
                if (_isRunning)
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentGold),
                  ),
              ],
            ),
          ),
          const Divider(color: Colors.white10),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Text(
                _outputText.isEmpty ? (_isRunning ? 'جاري التنفيذ...' : 'اضغط على ▶ لتشغيل الكود...') : _outputText,
                style: TextStyle(
                  color: _outputText.isEmpty ? Colors.white24 : Colors.white70,
                  fontFamily: 'monospace',
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplatesSection() {
    final templates = [
      {'name': 'Hello World', 'code': 'print("Hello, World!")'},
      {'name': 'For Loop', 'code': 'for i in range(5):\n    print(i)'},
      {'name': 'Function', 'code': 'def greet(name):\n    return f"Hello {name}"\n\nprint(greet("Code Master"))'},
      {'name': 'If/Else', 'code': 'x = 10\nif x > 5:\n    print("Large")\nelse:\n    print("Small")'},
      {'name': 'List', 'code': 'fruits = ["Apple", "Banana", "Cherry"]\nfor fruit in fruits:\n    print(fruit)'},
      {'name': 'SQL Select', 'code': 'SELECT name, email FROM users\nWHERE id = 1;'},
    ];

    return Container(
      height: 80,
      width: double.infinity,
      color: const Color(0xFF1E1E1E),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: templates.length,
        itemBuilder: (context, index) {
          final t = templates[index];
          return Container(
            margin: const EdgeInsets.only(left: 12),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              onTap: () {
                setState(() {
                  _codeController.text = t['code']!;
                  _outputText = '';
                });
              },
              child: Center(
                child: Text(t['name']!, style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ),
            ),
          );
        },
      ),
    );
  }
}
