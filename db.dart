import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DB {
  static Future<Database>? _db;
  static Future<Database> get db => _db ??= _open();

  static Future<Database> _open() async => openDatabase(
        join(await getDatabasesPath(), 'tasks.db'),
        version: 1,
        onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
        onCreate: (d, v) async {
          await d.execute('CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT,'
              'name TEXT NOT NULL, email TEXT NOT NULL UNIQUE, password TEXT NOT NULL)');
          await d.execute('CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT,'
              'user_id INTEGER NOT NULL REFERENCES users(id), title TEXT NOT NULL,'
              'description TEXT, high INTEGER DEFAULT 0, done INTEGER DEFAULT 0)');
        },
      );

  static String _hash(String p) => sha256.convert(utf8.encode(p)).toString();

  static Future<void> signUp(String name, String email, String pass) async =>
      (await db).insert('users',
          {'name': name, 'email': email, 'password': _hash(pass)});

  static Future<Map<String, Object?>?> login(String email, String pass) async {
    final r = await (await db).query('users',
        where: 'email = ? AND password = ?', whereArgs: [email, _hash(pass)]);
    return r.isEmpty ? null : r.first;
  }

  static Future<List<Map<String, Object?>>> tasks(int uid, String q) async =>
      (await db).query('tasks',
          where: 'user_id = ? AND (title LIKE ? OR description LIKE ?)',
          whereArgs: [uid, '%$q%', '%$q%'],
          orderBy: 'done, high DESC, id DESC');

  static Future<void> save(Map<String, Object?> t, [int? id]) async {
    final d = await db;
    id == null
        ? await d.insert('tasks', t)
        : await d.update('tasks', t, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> delete(int id) async =>
      (await db).delete('tasks', where: 'id = ?', whereArgs: [id]);
}
