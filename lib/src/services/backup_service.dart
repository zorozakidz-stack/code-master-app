import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackupService {
  static final BackupService instance = BackupService._internal();
  factory BackupService() => instance;
  BackupService._internal();

  Future<String> _getBackupPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${dir.path}/backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir.path;
  }

  Future<String> createBackup() async {
    final prefs = await SharedPreferences.getInstance();
    final backupDir = await _getBackupPath();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'backup_$timestamp.json';
    final filePath = '$backupDir/$fileName';

    final backupData = <String, dynamic>{
      'version': 2,
      'timestamp': timestamp,
      'data': <String, String>{},
    };

    final keys = prefs.getKeys();
    for (final key in keys) {
      final value = prefs.get(key);
      if (value != null) {
        backupData['data'][key] = value.toString();
      }
    }

    await File(filePath).writeAsString(jsonEncode(backupData));
    return filePath;
  }

  Future<bool> restoreFromBackup(String filePath) async {
    try {
      final content = await File(filePath).readAsString();
      final backupData = jsonDecode(content) as Map<String, dynamic>;

      if (backupData['version'] != 2) return false;

      final prefs = await SharedPreferences.getInstance();
      final data = backupData['data'] as Map<String, dynamic>;
      for (final entry in data.entries) {
        await prefs.setString(entry.key, entry.value.toString());
      }

      return true;
    } catch (e) {
      debugPrint('Backup restore failed: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> listBackups() async {
    final backupDir = await _getBackupPath();
    final dir = Directory(backupDir);
    if (!await dir.exists()) return [];

    final files = await dir.list().toList();
    final backups = <Map<String, dynamic>>[];

    for (final file in files) {
      if (file is File && file.path.endsWith('.json')) {
        final stat = await file.stat();
        final name = file.uri.pathSegments.last;
        backups.add({
          'path': file.path,
          'name': name,
          'size': stat.size,
          'modified': stat.modified,
        });
      }
    }

    backups.sort((a, b) => (b['modified'] as DateTime).compareTo(a['modified'] as DateTime));
    return backups;
  }
}
