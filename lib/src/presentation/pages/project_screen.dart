import 'package:flutter/material.dart';
import '../../data/models/project.dart';
import '../../services/project_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProjectScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  const ProjectScreen({super.key, required this.courseId, required this.courseTitle});

  @override
  State<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends State<ProjectScreen> {
  List<Project> _projects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final projects = await ProjectService().getProjects(widget.courseId);
    setState(() {
      _projects = projects;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('مشاريع - ${widget.courseTitle}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _projects.isEmpty
              ? const Center(child: Text('لا توجد مشاريع متاحة بعد'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _projects.length,
                  itemBuilder: (_, i) => _ProjectCard(project: _projects[i]),
                ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;
  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(project.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                _DifficultyBadge(difficulty: project.difficulty),
              ],
            ),
            const SizedBox(height: 8),
            Text(project.description, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${project.estimatedMinutes} دقيقة', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showProjectDetail(context),
                icon: const Icon(Icons.code),
                label: const Text('عرض المشروع'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProjectDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ProjectDetailScreen(project: project),
      ),
    );
  }
}

class _DifficultyBadge extends StatelessWidget {
  final int difficulty;
  const _DifficultyBadge({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final colors = [Colors.green, Colors.orange, Colors.red];
    final labels = ['مبتدئ', 'متوسط', 'متقدم'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors[difficulty - 1].withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        labels[difficulty - 1],
        style: TextStyle(color: colors[difficulty - 1], fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _ProjectDetailScreen extends StatefulWidget {
  final Project project;
  const _ProjectDetailScreen({required this.project});

  @override
  State<_ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<_ProjectDetailScreen> {
  bool _showSolution = false;
  bool _completed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    return Scaffold(
      appBar: AppBar(title: Text(p.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الوصف', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(p.description, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 20),
            Text('الخطوات', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...List.generate(p.steps.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(p.steps[i], style: const TextStyle(fontSize: 14))),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
            Text('المخرجات المتوقعة', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                p.expectedOutput,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.greenAccent),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => setState(() => _showSolution = !_showSolution),
                  icon: Icon(_showSolution ? Icons.visibility_off : Icons.visibility),
                  label: Text(_showSolution ? 'إخفاء الحل' : 'عرض الحل'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (!_completed) {
                      final prefs = await SharedPreferences.getInstance();
                      final key = 'completed_projects';
                      final list = prefs.getStringList(key) ?? [];
                      if (!list.contains(p.id)) {
                        list.add(p.id);
                        await prefs.setStringList(key, list);
                      }
                    }
                    setState(() => _completed = !_completed);
                  },
                  icon: Icon(_completed ? Icons.check_circle : Icons.radio_button_unchecked),
                  label: Text(_completed ? 'تم الإكمال ✓' : 'تحديد كمكتمل'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _completed ? Colors.green : null,
                  ),
                ),
              ],
            ),
            if (_showSolution) ...[
              const SizedBox(height: 16),
              Text('الكود البرمجي', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  p.solutionCode,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.greenAccent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
