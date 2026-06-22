import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/models/job_model.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  List<JobModel> _allJobs = [];
  List<JobModel> _filteredJobs = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedType = 'الكل';

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() => _isLoading = true);
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db!.query('jobs', orderBy: 'created_at DESC');
    
    setState(() {
      _allJobs = maps.map((m) => JobModel.fromMap(m)).toList();
      _filterJobs();
      _isLoading = false;
    });
  }

  void _filterJobs() {
    setState(() {
      _filteredJobs = _allJobs.where((job) {
        final matchesSearch = job.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            job.company.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesType = _selectedType == 'الكل' || job.type == _selectedType;
        return matchesSearch && matchesType;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () => context.push('/add-job').then((_) => _loadJobs()),
            backgroundColor: AppTheme.accentGold,
            child: const Icon(Remix.add_line, color: Colors.black, size: 28),
          ).animate(onPlay: (controller) => controller.repeat())
           .shimmer(delay: 4.seconds, duration: 2.seconds),
          body: Container(
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          _buildSearchBar(),
                          _buildFilters(),
                          _isLoading
                              ? const Padding(
                                  padding: EdgeInsets.only(top: 100),
                                  child: CircularProgressIndicator(color: AppTheme.accentGold),
                                )
                              : _buildJobsList(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () => context.pop(),
          ),
          Text('لوحة الوظائف', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            icon: const Icon(Remix.briefcase_4_line, color: AppTheme.accentGold, size: 24),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8), // Mission 1
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: TextField(
          onChanged: (v) {
            _searchQuery = v;
            _filterJobs();
          },
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'ابحث عن وظيفة، شركة...',
            hintStyle: const TextStyle(color: Colors.white38),
            prefixIcon: const Icon(Remix.search_2_line, color: AppTheme.accentGold, size: 20),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final types = ['الكل', 'دوام كامل', 'دوام جزئي', 'عن بعد', 'تطوعي'];
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: types.length,
        itemBuilder: (context, index) {
          final type = types[index];
          final isSelected = _selectedType == type;
          return Padding(
            padding: const EdgeInsets.only(left: 12),
            child: ChoiceChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (v) {
                setState(() {
                  _selectedType = type;
                  _filterJobs();
                });
              },
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              selectedColor: AppTheme.accentGold,
              labelStyle: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              side: BorderSide(color: isSelected ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.05)),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJobsList() {
    if (_filteredJobs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              const Icon(Remix.search_eye_line, size: 64, color: Colors.white10),
              const SizedBox(height: 16),
              Text('لا توجد وظائف تطابق بحثك', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white24)),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24), // Mission 1
      itemCount: _filteredJobs.length,
      itemBuilder: (context, index) {
        final job = _filteredJobs[index];
        return _buildJobCard(job, index);
      },
    );
  }

  Widget _buildJobCard(JobModel job, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        onTap: () => context.push('/job-detail', extra: job.id).then((_) => _loadJobs()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.title, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(job.company, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text(job.type, style: const TextStyle(color: AppTheme.accentGold, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildInfoIcon(Remix.map_pin_2_line, job.location),
                const SizedBox(width: 24),
                _buildInfoIcon(Remix.wallet_3_line, job.salary),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Remix.group_line, size: 16, color: Colors.white38),
                    const SizedBox(width: 6),
                    Text('${job.applicantsCount} متقدم', style: const TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const Row(
                  children: [
                    Text('التفاصيل والتقديم', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                    SizedBox(width: 4),
                    Icon(Remix.arrow_left_s_line, color: Colors.white70, size: 16),
                  ],
                ),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0),
    );
  }

  Widget _buildInfoIcon(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white38),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
      ],
    );
  }
}
