import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sql;

class DBHelper {
  static Future<void> createTables(sql.Database database) async {
    await database.execute("""
        CREATE TABLE items(
          id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
          title TEXT,
          description TEXT,
          createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      """);
  }

  //METHOD OPEN CONECTION KE DATABASE
  static Future<sql.Database> db() async {
    final databasePath = kIsWeb
        ? 'app.db'
        : path.join(await sql.getDatabasesPath(), 'app.db');
    return sql.openDatabase(
      databasePath,
      version: 1,
      onCreate: (sql.Database database, int version) async {
        await createTables(database);
      },
    );
  }

  //fungsi untuk menambahkan data ke database
  static Future<int> createItem(String title, String? description) async {
    final db = await DBHelper.db();
    final data = {'title': title, 'description': description};

    return await db.insert(
      'items', //=> nama table
      data, // data yang akan di insert
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  //funsi get al
  static Future<List<Map<String, dynamic>>> getItems() async {
    final db = await DBHelper.db();
    return db.query('items', orderBy: "id");
  }

  //fungsi untuk get by id
  static Future<List<Map<String, dynamic>>> getItem(int id) async {
    final db = await DBHelper.db();
    return db.query('items', where: "id = ?", whereArgs: [id], limit: 1);
  }

  //fungsi untuk update data
  static Future<int> updateItem(int id, String title, String? description) async {
    final db = await DBHelper.db();
    final data = {
      'title': title,
      'description': description,
      'createdAt': DateTime.now().toString()
    };
    return await db.update('items', data, where: "id = ?", whereArgs: [id]);
  }

  //fungsi untuk delete data
  static Future<int> deleteItem(int id) async {
    final db = await DBHelper.db();
    return db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}
