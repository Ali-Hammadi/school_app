import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Database? _database;

  static Future<Database> get instance async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'afak.db');

    final exists = await File(path).exists();

    if (!exists) {
      final data = await rootBundle.load('assets/database/afak.db');
      final bytes = data.buffer.asUint8List();
      await File(path).writeAsBytes(bytes);
    }
    return await openDatabase(path, readOnly: false);
  }
}
