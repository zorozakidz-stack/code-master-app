import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/datasources/local/database_helper.dart';

class FirebaseService {
  static final FirebaseService instance = FirebaseService._internal();
  factory FirebaseService() => instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> initializeFirebase() async {
    if (kIsWeb) {
      try {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: 'dummy',
            appId: 'dummy',
            messagingSenderId: 'dummy',
            projectId: 'code-master-dummy',
          ),
        );
      } catch (_) {
        debugPrint('Firebase web init skipped (dummy mode)');
      }
      return;
    }
    await Firebase.initializeApp();
  }

  // مزامنة المحتوى (الدروس والتحديات)
  Future<void> syncContent() async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      // 1. مزامنة الدروس الجديدة
      final lessonsSnapshot = await _firestore.collection('lessons').get();
      for (var doc in lessonsSnapshot.docs) {
        final data = doc.data();
        // فحص إذا كان الدرس موجوداً محلياً
        final local = await db!.query('lessons', where: 'id = ?', whereArgs: [doc.id]);
        if (local.isEmpty) {
          await db.insert('lessons', {
            'id': doc.id,
            'title': data['title'] ?? '',
            'description': data['description'] ?? '',
            'content': data['content'] ?? '',
            'code_example': data['code_example'] ?? '',
            'course_id': data['course_id'] ?? '',
            'order_number': data['order_number'] ?? 0,
            'duration_minutes': data['duration_minutes'] ?? 0,
            'xp_reward': data['xp_reward'] ?? 0,
            'is_completed': 0,
            'is_new': 1,
            'created_at': data['created_at'] ?? DateTime.now().toIso8601String(),
          });
        }
      }

      // 2. مزامنة التحديات الجديدة
      final challengesSnapshot = await _firestore.collection('challenges').get();
      for (var doc in challengesSnapshot.docs) {
        final data = doc.data();
        final local = await db!.query('daily_challenges', where: 'id = ?', whereArgs: [doc.id]);
        if (local.isEmpty) {
          await db.insert('daily_challenges', {
            'id': doc.id,
            'title': data['title'],
            'description': data['description'],
            'reward_xp': data['reward_xp'],
            'is_completed': 0,
            'date': data['date'] ?? DateTime.now().toIso8601String(),
          });
        }
      }
    } catch (e) {
      print('Firebase Sync Error: $e');
    }
  }

  // إضافة محتوى جديد من لوحة الإدارة
  Future<void> addContent(String collection, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(data['id']).set(data);
  }
}
