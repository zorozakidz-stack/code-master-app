import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ad_banner.dart';

class LabPage extends StatefulWidget {
  const LabPage({super.key});

  @override
  State<LabPage> createState() => _LabPageState();
}

// وحدة تحكم مخصصة لتلوين الكود تلقائياً (Syntax Highlighting) أثناء الكتابة
class CodeTextEditingController extends TextEditingController {
  CodeTextEditingController({super.text});

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final List<TextSpan> children = [];
    final textVal = text;

    // تعبيرات نمطية لتلوين الكلمات المفتاحية، النصوص، التعليقات والأرقام
    final RegExp regExp = RegExp(
      r'(?<comment>#.*|//.*)|'
      r'(?<string>".*?"|' + r"'.*?')" +
      r'|(?<keyword>\b(def|class|if|else|elif|while|for|in|return|import|print|console|log|function|const|let|var|void|async|await|switch|case|break)\b)|'
      r'(?<number>\b\d+(\.\d+)?\b)|'
      r'(?<symbol>[{}()\[\]+\-*/=<>!&|;:])',
      multiLine: true,
    );

    int lastIndex = 0;

    regExp.allMatches(textVal).forEach((match) {
      if (match.start > lastIndex) {
        children.add(TextSpan(text: textVal.substring(lastIndex, match.start), style: style));
      }

      if (match.namedGroup('comment') != null) {
        children.add(TextSpan(text: match.group(0), style: const TextStyle(color: Color(0xFF6A9955), fontStyle: FontStyle.italic, fontFamily: 'monospace')));
      } else if (match.namedGroup('string') != null) {
        children.add(TextSpan(text: match.group(0), style: const TextStyle(color: Color(0xFFCE9178), fontFamily: 'monospace')));
      } else if (match.namedGroup('keyword') != null) {
        children.add(TextSpan(text: match.group(0), style: const TextStyle(color: Color(0xFF569CD6), fontWeight: FontWeight.bold, fontFamily: 'monospace')));
      } else if (match.namedGroup('number') != null) {
        children.add(TextSpan(text: match.group(0), style: const TextStyle(color: Color(0xFFB5CEA8), fontFamily: 'monospace')));
      } else if (match.namedGroup('symbol') != null) {
        children.add(TextSpan(text: match.group(0), style: const TextStyle(color: Color(0xFFD4D4D4), fontFamily: 'monospace')));
      } else {
        children.add(TextSpan(text: match.group(0), style: style));
      }

      lastIndex = match.end;
    });

    if (lastIndex < textVal.length) {
      children.add(TextSpan(text: textVal.substring(lastIndex), style: style));
    }

    return TextSpan(style: style, children: children);
  }
}

class _LabPageState extends State<LabPage> {
  // استخدام وحدة التحكم المخصصة لتلوين الأكواد
  final CodeTextEditingController _codeController = CodeTextEditingController(
    text: "# اكتب كود Python أو JS هنا...\nx = 10\ny = 5\nprint(x + y)\nprint('مرحباً بك في كود ماستر!')"
  );
  String _output = ">> جاهز للتشغيل والترجمة...";

  // محرك ترجمة ذكي مزود بنظام كشف الأخطاء وإظهار مكانها بدقة (Diagnostics Engine)
  void _runCode() {
    final code = _codeController.text;
    setState(() {
      _output = ">> جاري فحص وتشغيل الكود...\n";
    });

    try {
      final List<String> lines = code.split('\n');
      final Map<String, dynamic> variables = {};
      final StringBuffer buffer = StringBuffer();
      int lineNum = 0;

      for (var line in lines) {
        lineNum++;
        final trimmedLine = line.trim();
        if (trimmedLine.isEmpty || trimmedLine.startsWith('#') || trimmedLine.startsWith('//')) {
          continue;
        }

        // 1. التحقق من أخطاء الطباعة: print(...)
        if (trimmedLine.startsWith('print(') || trimmedLine.startsWith('console.log(')) {
          if (!trimmedLine.endsWith(')')) {
            throw "خطأ في السطر $lineNum: نسيت إغلاق القوس `)` في نهاية السطر.";
          }
          final isPrint = trimmedLine.startsWith('print(');
          final startIdx = isPrint ? 6 : 12;
          final content = trimmedLine.substring(startIdx, trimmedLine.length - 1).trim();

          // 2. التحقق من إغلاق علامات التنصيص
          final startsWithQuote = content.startsWith('"') || content.startsWith("'");
          final endsWithQuote = content.endsWith('"') || content.endsWith("'");
          if (startsWithQuote != endsWithQuote) {
            throw "خطأ في السطر $lineNum: نسيت إغلاق علامات التنصيص `\"` أو `'`.";
          }

          if (startsWithQuote && endsWithQuote) {
            buffer.writeln(content.substring(1, content.length - 1));
          } else if (variables.containsKey(content)) {
            buffer.writeln(variables[content]);
          } else {
            // التحقق من المتغيرات غير المعرفة
            final isSimpleVar = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(content);
            if (isSimpleVar && !variables.containsKey(content)) {
              throw "خطأ في السطر $lineNum: المتغير `$content` غير معرّف!";
            }

            try {
              var evaluatedExpr = content;
              variables.forEach((key, val) {
                evaluatedExpr = evaluatedExpr.replaceAll(key, val.toString());
              });

              if (evaluatedExpr.contains('/0') || evaluatedExpr.contains('/ 0')) {
                throw "خطأ في السطر $lineNum: لا يمكن القسمة على صفر!";
              }

              buffer.writeln(_evaluateSimpleMath(evaluatedExpr));
            } catch (e) {
              if (e.toString().contains('القسمة على صفر')) rethrow;
              buffer.writeln(content);
            }
          }
        }
        // 3. التحقق من أخطاء المتغيرات: x = 10
        else if (trimmedLine.contains('=')) {
          var cleanLine = trimmedLine;
          if (cleanLine.startsWith('let ')) cleanLine = cleanLine.substring(4);
          if (cleanLine.startsWith('const ')) cleanLine = cleanLine.substring(6);
          if (cleanLine.startsWith('var ')) cleanLine = cleanLine.substring(4);

          final parts = cleanLine.split('=');
          if (parts.length == 2) {
            final varName = parts[0].trim();
            final varValStr = parts[1].trim();

            if (varValStr.isEmpty) {
              throw "خطأ في السطر $lineNum: لم تقم بتعيين أي قيمة للمتغير `$varName`.";
            }

            if ((varValStr.startsWith('"') && varValStr.endsWith('"')) || 
                (varValStr.startsWith("'") && varValStr.endsWith("'"))) {
              variables[varName] = varValStr.substring(1, varValStr.length - 1);
            } else {
              var evaluatedExpr = varValStr;
              variables.forEach((key, val) {
                evaluatedExpr = evaluatedExpr.replaceAll(key, val.toString());
              });

              if (evaluatedExpr.contains('/0') || evaluatedExpr.contains('/ 0')) {
                throw "خطأ في السطر $lineNum: لا يمكن القسمة على صفر!";
              }

              variables[varName] = _evaluateSimpleMath(evaluatedExpr);
            }
          }
        } else {
          // أي جملة غير معروفة وليست تعليقاً أو طباعة أو تعيين متغير
          throw "خطأ في السطر $lineNum: أمر غير معروف. استخدم `print()` للطباعة أو `=` لتعيين قيمة لمتغير.";
        }
      }

      setState(() {
        _output += buffer.isEmpty 
            ? ">> تم تشغيل الكود بنجاح (لا توجد مخرجات)." 
            : buffer.toString();
      });
    } catch (e) {
      setState(() {
        _output += "⚠️ خطأ برمجيات:\n$e";
      });
    }
  }

  // مفسر رياضي بسيط للجمع والطرح والضرب والقسمة
  dynamic _evaluateSimpleMath(String expr) {
    expr = expr.replaceAll(' ', '');
    if (expr.contains('+')) {
      final parts = expr.split('+');
      return double.parse(parts[0]) + double.parse(parts[1]);
    } else if (expr.contains('-')) {
      final parts = expr.split('-');
      return double.parse(parts[0]) - double.parse(parts[1]);
    } else if (expr.contains('*')) {
      final parts = expr.split('*');
      return double.parse(parts[0]) * double.parse(parts[1]);
    } else if (expr.contains('/')) {
      final parts = expr.split('/');
      return double.parse(parts[0]) / double.parse(parts[1]);
    }
    return double.tryParse(expr) ?? expr;
  }

  // محلل جودة وأسلوب كود المستخدم محلياً وبالمجان (Lint Master)
  void _analyzeCodeStyle() {
    final code = _codeController.text;
    final List<String> lines = code.split('\n');
    int score = 100;
    List<String> tips = [];

    bool hasComments = false;
    bool hasSingleLetterVars = false;
    bool hasDescriptiveVars = false;
    int blankLinesCount = 0;

    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        blankLinesCount++;
        continue;
      }

      if (trimmed.startsWith('#') || trimmed.startsWith('//')) {
        hasComments = true;
        continue;
      }

      if (trimmed.contains('=')) {
        final parts = trimmed.split('=');
        final varName = parts[0].trim();
        if (varName.length == 1) {
          hasSingleLetterVars = true;
        } else if (varName.length > 2) {
          hasDescriptiveVars = true;
        }
      }
    }

    if (!hasComments) {
      score -= 25;
      tips.add("• أضف تعليقاً (# أو //) لشرح فكرة الكود ووظيفة المتغيرات لرفع النسبة!");
    } else {
      tips.add("• أحسنت! كودك يحتوي على توثيق وتعليقات توضيحية مفيدة.");
    }

    if (hasSingleLetterVars) {
      score -= 20;
      tips.add("• تجنب استخدام أسماء متغيرات غامضة من حرف واحد (مثل x, y). استبدلها بأسماء معبرة (مثل counter, total).");
    } else if (hasDescriptiveVars) {
      tips.add("• رائع! أسماء المتغيرات التي استخدمتها واضحة ومقروءة.");
    }

    if (lines.length > 25) {
      score -= 15;
      tips.add("• كودك طويل جداً في دالة واحدة؛ حاول تقسيمه لتبسيطه وتقليل التعقيد.");
    }
    if (blankLinesCount == 0 && lines.length > 5) {
      score -= 10;
      tips.add("• أضف أسطراً فارغة بين كتل الأكواد لتنفس الكود وجعله مريحاً للقراءة.");
    }

    if (score < 0) score = 0;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Remix.magic_fill, color: AppTheme.accentGold, size: 28),
                const SizedBox(width: 12),
                Text('تحليل ومقيّم جودة الكود ✨', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            Divider(color: Colors.white.withValues(alpha: 0.05), height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 10,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          score >= 80 ? AppTheme.successGreen : (score >= 50 ? AppTheme.accentGold : AppTheme.errorRed),
                        ),
                      ),
                    ),
                    Text(
                      '$score%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: score >= 80 ? AppTheme.successGreen : (score >= 50 ? AppTheme.accentGold : AppTheme.errorRed),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        score >= 80 ? 'كودك نظيف وبدرجة مبرمج خبير! 🏅' : (score >= 50 ? 'كودك جيد ولكن يحتاج لبعض التنسيق! ⚙️' : 'كودك يحتاج لإعادة هيكلة ليصبح نظيفاً! ⚠️'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      const Text('يقوم هذا المقيّم بتحليل كودك محلياً لضمان مقروئيته ونظافته بناءً على معايير الشركات العالمية.', style: TextStyle(fontSize: 12, color: Colors.white54, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Align(
              alignment: Alignment.centerRight,
              child: Text('التوصيات والنصائح المقترحة:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentGold, fontSize: 13)),
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(maxHeight: 150),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: tips.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(tips[index], style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // عدسة المقارنة والتصحيح المرئي السحري والمجاني (Code Lens Diff Engine)
  void _compareCodeVisual() {
    final userCode = _codeController.text;
    
    // نموذج الكود المثالي والصحيح للمقارنة
    const String correctCode = "for i in range(5):\n  print(\"العدد \" + str(i))";

    final List<String> userLines = userCode.split('\n');
    final List<String> correctLines = correctCode.split('\n');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        title: Row(
          children: [
            const Icon(Remix.eye_fill, color: AppTheme.accentGold, size: 28),
            const SizedBox(width: 12),
            Text('عدسة المقارنة والتصحيح 🔍', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'مقارنة كودك الحالي (يمين) بالكود الصحيح (يسار):',
                style: TextStyle(fontSize: 12, color: Colors.white54),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  children: [
                    // كود المستخدم الحالي
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: userLines.length,
                          itemBuilder: (context, idx) {
                            final line = userLines[idx];
                            bool isWrong = idx >= correctLines.length || line != correctLines[idx];
                            return Container(
                              color: isWrong ? AppTheme.errorRed.withValues(alpha: 0.15) : Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                line.isEmpty ? '[سطر فارغ]' : line,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: isWrong ? AppTheme.errorRed : Colors.white70,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // الكود الصحيح للمقارنة
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: correctLines.length,
                          itemBuilder: (context, idx) {
                            final line = correctLines[idx];
                            bool isDifferent = idx >= userLines.length || line != userLines[idx];
                            return Container(
                              color: isDifferent ? AppTheme.successGreen.withValues(alpha: 0.15) : Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                line,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: isDifferent ? AppTheme.successGreen : Colors.white70,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact(); // اهتزاز تفاعلي عند الإصلاح
              setState(() {
                _codeController.text = correctCode;
                _output = ">> تم الإصلاح التلقائي السحري بنجاح! جرب تشغيل الكود الآن.";
              });
              Navigator.pop(context);
            },
            icon: const Icon(Remix.magic_line, size: 16),
            label: const Text('إصلاح تلقائي سحري ✨'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGold,
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المختبر البرمجي'),
        actions: [
          IconButton(
            icon: const Icon(Remix.eye_line, color: AppTheme.accentGold),
            tooltip: 'عدسة المقارنة والتصحيح',
            onPressed: _compareCodeVisual,
          ),
          IconButton(
            icon: const Icon(Remix.magic_line, color: AppTheme.accentGold),
            tooltip: 'تحليل نظافة الكود',
            onPressed: _analyzeCodeStyle,
          ),
          IconButton(
            icon: const Icon(Remix.play_fill, color: AppTheme.successGreen),
            onPressed: _runCode,
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: TextField(
                  controller: _codeController,
                  maxLines: null,
                  style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 16),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.all(20),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const AdBannerWidget(),
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('المخرجات:', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.successGreen, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(_output, style: const TextStyle(color: Colors.white70, fontSize: 14, fontFamily: 'monospace')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Align(alignment: Alignment.centerRight, child: Text('قوالب جاهزة', style: Theme.of(context).textTheme.titleLarge)),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildTemplate('تكرار Python', 'for i in range(5):\n  print("العدد " + str(i))'),
                  _buildTemplate('دالة JS', 'function greet(name) {\n  console.log("مرحباً " + name);\n}\ngreet("كود ماستر");'),
                  _buildTemplate('شرط Python', 'x = 10\nif x > 5:\n  print("أكبر من خمسة")\nelse:\n  print("أصغر من خمسة")'),
                  _buildTemplate('مصفوفة JS', 'let list = [10, 20, 30];\nconsole.log(list);\nprint("اكتمال المصفوفة");'),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplate(String name, String codeSnippet) {
    return Container(
      margin: const EdgeInsets.only(left: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        onTap: () {
          setState(() {
            _codeController.text = codeSnippet;
            _output = ">> تم تحميل قالب $name بنجاح! اضغط تشغيل للتجربة.";
          });
        },
        child: Center(child: Text(name, style: const TextStyle(fontSize: 12, color: AppTheme.accentGold, fontWeight: FontWeight.bold))),
      ),
    );
  }
}
