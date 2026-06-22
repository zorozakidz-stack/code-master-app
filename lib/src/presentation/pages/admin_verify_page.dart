import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../widgets/glass_card.dart';

class AdminVerifyPage extends StatefulWidget {
  const AdminVerifyPage({super.key});

  @override
  State<AdminVerifyPage> createState() => _AdminVerifyPageState();
}

class _AdminVerifyPageState extends State<AdminVerifyPage> {
  List<Map<String, dynamic>> _pendingRequests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingRequests();
  }

  Future<void> _loadPendingRequests() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db!.query('follow_requests', where: 'status = ?', whereArgs: ['pending']);
    setState(() {
      _pendingRequests = maps;
      _isLoading = false;
    });
  }

  Future<void> _handleRequest(String requestId, bool approve, int coins) async {
    final db = await DatabaseHelper.instance.database;
    
    if (approve) {
      await db!.update('follow_requests', {'status': 'confirmed'}, where: 'id = ?', whereArgs: [requestId]);
      await db.rawUpdate('UPDATE users SET coins = coins + ? WHERE id = ?', [coins, 'user_default']);
      if (mounted) _showStatusSnackBar('تم تأكيد المكافأة (+ $coins كوينز)', AppTheme.successGreen);
    } else {
      await db!.delete('follow_requests', where: 'id = ?', whereArgs: [requestId]);
      if (mounted) _showStatusSnackBar('تم رفض الطلب بنجاح', AppTheme.errorRed);
    }

    _loadPendingRequests();
  }

  void _showStatusSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGold))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context)
                            .animate().fadeIn(duration: 800.ms).slideY(begin: -0.1, end: 0),
                        const SizedBox(height: 32),
                        Expanded(
                          child: _pendingRequests.isEmpty 
                            ? _buildEmptyState(context)
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8), // Mission 1
                                itemCount: _pendingRequests.length,
                                itemBuilder: (context, index) {
                                  final req = _pendingRequests[index];
                                  return _buildRequestCard(context, req, index);
                                },
                              ),
                        ),
                      ],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () => context.pop(),
          ),
          Text('طلبات التحقق', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مراجعة الطلبات 🔍', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('تحقق من متابعات المستخدمين وقم بتأكيد المكافآت المستحقة.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Remix.checkbox_circle_line, size: 64, color: Colors.white10),
          const SizedBox(height: 16),
          const Text('لا توجد طلبات معلقة حالياً', style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, Map<String, dynamic> req, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(req['platform'].toString().toUpperCase(), style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                Text(req['created_at'].toString().split(' ')[0], style: const TextStyle(color: Colors.white24, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 20),
            Text(req['platform_username'], style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Remix.coins_line, color: AppTheme.successGreen, size: 16),
                const SizedBox(width: 8),
                Text('المكافأة: ${req['reward_coins']} كوينز', style: const TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.bold)),
              ],
            ),
            Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Divider(color: Colors.white.withValues(alpha: 0.05), height: 1)),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _handleRequest(req['id'], true, req['reward_coins']),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successGreen,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('تأكيد المتابعة', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => _handleRequest(req['id'], false, 0),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.errorRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.errorRed.withValues(alpha: 0.2)),
                    ),
                    child: const Icon(Remix.close_line, color: AppTheme.errorRed),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0);
  }
}
