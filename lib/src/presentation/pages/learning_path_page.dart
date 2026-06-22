import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';

class LearningPathPage extends StatelessWidget {
  const LearningPathPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Remix.map_2_line, color: AppTheme.accentGold),
            SizedBox(width: 10),
            Text('خريطة التعلم'),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: InteractiveViewer(
          constrained: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 100),
            child: Column(
              children: [
                _buildNode('البداية', 'أساسيات البرمجة', true, false),
                _buildConnector(true),
                _buildNode('المرحلة 1', 'HTML & CSS', true, false),
                _buildConnector(true),
                _buildNode('المرحلة 2', 'JavaScript', true, true), // Current
                _buildConnector(false),
                _buildNode('المرحلة 3', 'Python & SQL', false, false),
                _buildConnector(false),
                _buildNode('المرحلة 4', 'React & Node.js', false, false),
                _buildConnector(false),
                _buildNode('المرحلة 5', 'الذكاء الاصطناعي', false, false),
                _buildConnector(false),
                _buildNode('النهاية', 'الاحتراف الكامل', false, false),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNode(String title, String subtitle, bool isDone, bool isCurrent) {
    Color color = isDone ? AppTheme.successGreen : Colors.white24;
    if (isCurrent) color = AppTheme.accentGold;

    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
            boxShadow: isCurrent ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 20, spreadRadius: 5)] : null,
          ),
          child: Icon(
            isDone ? Remix.check_line : (isCurrent ? Remix.flashlight_fill : Remix.lock_line),
            color: color,
            size: 40,
          ),
        ).animate(onPlay: (c) => isCurrent ? c.repeat() : null).scale(duration: 1000.ms, begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1)),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white54)),
      ],
    );
  }

  Widget _buildConnector(bool isDone) {
    return Container(
      width: 4,
      height: 60,
      color: isDone ? AppTheme.successGreen : Colors.white10,
    );
  }
}
