import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'photo_editor_entity.dart';

class PhotoEditorDB extends GetxService {
  Database? _database;

  Future<PhotoEditorDB> init() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'photo_editor.db');

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE works (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            image BLOB NOT NULL,
            type TEXT NOT NULL,
            created_at TEXT NOT NULL,
            title TEXT,
            tags TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE templates (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            thumbnail_url TEXT NOT NULL,
            template_data TEXT NOT NULL,
            usage_count INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE template_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            template_id INTEGER NOT NULL,
            used_at TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS works');
          await db.execute('''
            CREATE TABLE works (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              image BLOB NOT NULL,
              type TEXT NOT NULL,
              created_at TEXT NOT NULL,
              title TEXT,
              tags TEXT
            )
          ''');
        }
      },
    );
    return this;
  }

  Future<List<WorkEntity>> getWorks() async {
    try {
      final List<Map<String, dynamic>> maps = await _database!.query(
        'works',
        orderBy: 'created_at DESC, id DESC',
      );
      return maps.map((map) => WorkEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<int> insertWork(WorkEntity work) async {
    try {
      return await _database!.insert('works', work.toMap());
    } catch (e) {
      return 0;
    }
  }

  Future<int> deleteWork(int id) async {
    try {
      return await _database!.delete('works', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      return 0;
    }
  }

  Future<List<TemplateEntity>> getTemplates({String? category}) async {
    try {
      final List<Map<String, dynamic>> maps = await _database!.query(
        'templates',
        where: category != null ? 'category = ?' : null,
        whereArgs: category != null ? [category] : null,
        orderBy: 'usage_count DESC',
      );
      return maps.map((map) => TemplateEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateTemplateUsage(int templateId) async {
    try {
      await _database!.rawUpdate(
        'UPDATE templates SET usage_count = usage_count + 1 WHERE id = ?',
        [templateId],
      );
      await _database!.insert('template_history', {
        'template_id': templateId,
        'used_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
    }
  }

  Future<List<int>> getTemplateHistory() async {
    try {
      final List<Map<String, dynamic>> maps = await _database!.query(
        'template_history',
        orderBy: 'used_at DESC',
        limit: 20,
      );
      return maps.map((map) => map['template_id'] as int).toList();
    } catch (e) {
      return [];
    }
  }
}

