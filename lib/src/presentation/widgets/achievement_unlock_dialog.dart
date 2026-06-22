import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../data/models/achievement_model.dart';
import 'glass_card.dart';

class AchievementUnlockDialog extends StatelessWidget {
  final AchievementModel achievement;

  const AchievementUnlockDialog({super.key, required this.achievement});

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(achievement.colorHex.replaceFirst('#', '0xFF')));

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: GlassCard(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 30, spreadRadius: 5),
                    ],
                  ),
                ).animate(onPlay: (c) => c.repeat()).scale(duration: 2.seconds, begin: const Offset(1, 1), end: const Offset(1.2, 1.2)).then().scale(duration: 2.seconds, begin: const Offset(1.2, 1.2), end: const Offset(1, 1)),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: color,
                  child: Icon(
                    _getIconData(achievement.iconName),
                    color: Colors.black87,
                    size: 40,
                  ),
                ),
              ],
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 24),
            Text(
              achievement.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            const Text(
              'مبروك! لقد حصلت على وسام جديد!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('أحسنت!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'vip_crown_fill': return Remix.vip_crown_fill;
      case 'sword_fill': return Remix.sword_fill;
      case 'book_3_fill': return Remix.book_3_fill;
      case 'flashlight_fill': return Remix.flashlight_fill;
      case 'target_fill': return Remix.crosshair_line;
      case 'medal_fill': return Remix.medal_fill;
      case 'flag_2_fill': return Remix.flag_2_fill;
      case 'user_heart_fill': return Remix.user_heart_fill;
      case 'fire_fill': return Remix.fire_fill;
      case 'sun_fill': return Remix.sun_fill;
      case 'moon_fill': return Remix.moon_fill;
      case 'python_fill': return Remix.code_s_slash_line;
      case 'javascript_fill': return Remix.javascript_fill;
      case 'shield_keyhole_fill': return Remix.shield_keyhole_fill;
      case 'gamepad_fill': return Remix.gamepad_fill;
      case 'briefcase_fill': return Remix.briefcase_fill;
      case 'chat_heart_fill': return Remix.chat_heart_fill;
      case 'user_star_fill': return Remix.user_star_fill;
      case 'share_fill': return Remix.share_fill;
      case 'team_fill': return Remix.team_fill;
      case 'pen_nib_fill': return Remix.pen_nib_fill;
      case 'flag_line': return Remix.flag_line;
      case 'fire_line': return Remix.fire_line;
      case 'award_line': return Remix.award_line;
      case 'medal_line': return Remix.medal_line;
      default: return Remix.medal_fill;
    }
  }
}
