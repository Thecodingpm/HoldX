import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Utility to completely reset the database
/// Use this if you're experiencing database migration errors
class DatabaseResetUtility {
  static Future<void> resetDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'holdx.db');
      
      // Close any open database connections
      await deleteDatabase(path);
      
      debugPrint('✅ Database reset successfully');
    } catch (e) {
      debugPrint('❌ Error resetting database: $e');
      rethrow;
    }
  }
  
  /// Check if database exists
  static Future<bool> databaseExists() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'holdx.db');
      return await File(path).exists();
    } catch (e) {
      return false;
    }
  }
}
