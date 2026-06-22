import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../data/models/lesson_data.dart';

class LessonMapPage extends StatefulWidget {
  final String courseId;
  final String courseName;
  final List<LessonData> lessons;

  const LessonMapPage({
    super.key,
    required this.courseId,
    required this.courseName,
    required this.lessons,
  });

  @override
  State<LessonMapPage> createState() => _LessonMapPageState();
}

class _LessonMapPageState extends State<LessonMapPage> {
  final ScrollController _scrollController = ScrollController();

  late List<_MapNode> _nodes;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _buildNodes();
  }

  void _buildNodes() {
    _nodes = [];
    for (int i = 0; i < widget.lessons.length; i++) {
      final lesson = widget.lessons[i];
      final col = i % 4;
      final row = i ~/ 4;
      _nodes.add(_MapNode(
        index: i,
        lesson: lesson,
        x: col * 120.0 + 60.0,
        y: row * 140.0 + 80.0,
        isCompleted: lesson.isCompleted,
        isUnlocked: i == 0 || widget.lessons[i - 1].isCompleted,
      ));
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalHeight = (widget.lessons.length / 4).ceil() * 140.0 + 120.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Remix.arrow_right_line, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.courseName,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Remix.layout_grid_line, color: Colors.white),
            tooltip: 'العودة إلى القائمة',
            onPressed: () => context.pop(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        child: SizedBox(
          height: totalHeight,
          child: Stack(
            children: [
              CustomPaint(
                size: Size(MediaQuery.of(context).size.width, totalHeight),
                painter: _MapPathPainter(nodes: _nodes),
              ),
              ..._nodes.map((node) => _buildNode(node)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNode(_MapNode node) {
    final isSelected = _selectedIndex == node.index;
    final x = node.x - 24;
    final y = node.y - 24;

    return Positioned(
      left: x,
      top: y,
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedIndex = node.index);
          _openLesson(node);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: node.isCompleted
                ? const LinearGradient(colors: [AppTheme.successGreen, Color(0xFF00E676)])
                : node.isUnlocked
                    ? const LinearGradient(colors: [AppTheme.accentGold, Color(0xFFFFD700)])
                    : const LinearGradient(colors: [Colors.grey, Colors.grey]),
            boxShadow: isSelected
                ? [BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.6), blurRadius: 12, spreadRadius: 2)]
                : node.isCompleted
                    ? [BoxShadow(color: AppTheme.successGreen.withValues(alpha: 0.3), blurRadius: 6)]
                    : [],
            border: isSelected
                ? Border.all(color: Colors.white, width: 2)
                : null,
          ),
          child: Center(
            child: node.isCompleted
                ? const Icon(Remix.check_line, color: Colors.white, size: 22)
                : Text(
                    '${node.index + 1}',
                    style: TextStyle(
                      color: node.isUnlocked ? Colors.black : Colors.white38,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  void _openLesson(_MapNode node) {
    final lesson = node.lesson;
    context.push('/lesson/${lesson.id}', extra: {'courseId': widget.courseId});
  }
}

class _MapNode {
  final int index;
  final LessonData lesson;
  final double x;
  final double y;
  final bool isCompleted;
  final bool isUnlocked;

  _MapNode({
    required this.index,
    required this.lesson,
    required this.x,
    required this.y,
    required this.isCompleted,
    required this.isUnlocked,
  });
}

class _MapPathPainter extends CustomPainter {
  final List<_MapNode> nodes;

  _MapPathPainter({required this.nodes});

  @override
  void paint(Canvas canvas, Size size) {
    if (nodes.isEmpty) return;

    final paint = Paint()
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < nodes.length - 1; i++) {
      final from = nodes[i];
      final to = nodes[i + 1];

      final bothCompleted = from.isCompleted && to.isCompleted;
      final oneIncomplete = !from.isCompleted || !to.isCompleted;

      paint.color = bothCompleted
          ? AppTheme.successGreen.withValues(alpha: 0.7)
          : oneIncomplete
              ? Colors.white.withValues(alpha: 0.15)
              : AppTheme.accentGold.withValues(alpha: 0.5);

      final path = Path();
      path.moveTo(from.x, from.y);
      final midX = (from.x + to.x) / 2;
      final midY = (from.y + to.y) / 2;

      if (from.index ~/ 4 == to.index ~/ 4) {
        path.cubicTo(midX, from.y, midX, to.y, to.x, to.y);
      } else {
        path.cubicTo(from.x, from.y + 40, to.x, to.y - 40, to.x, to.y);
      }

      canvas.drawPath(path, paint);

      if (to.isUnlocked && !to.isCompleted) {
        final dotPaint = Paint()
          ..color = AppTheme.accentGold.withValues(alpha: 0.4)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(midX, midY), 3, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPathPainter oldDelegate) => true;
}
