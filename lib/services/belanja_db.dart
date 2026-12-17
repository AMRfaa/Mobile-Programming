import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/belanja.dart';

class BelanjaDb {
  static final BelanjaDb instance = BelanjaDb._();
  BelanjaDb._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'belanja.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE belanja('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'nama TEXT NOT NULL, '
        'sudahDibeli INTEGER NOT NULL DEFAULT 0, '
        'fotoPath TEXT, lat REAL, lng REAL)',
      ),
    );
  }

  // CREATE
  Future<int> insert(Belanja b) async =>
      (await database).insert('belanja', b.toMap());

  Future<void> insertSemua(List<Belanja> daftar) async {
    final batch = (await database).batch();
    for (final b in daftar) {
      batch.insert('belanja', b.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // READ
  Future<List<Belanja>> getAll() async {
    final rows = await (await database).query('belanja', orderBy: 'id DESC');
    return rows.map(Belanja.fromMap).toList();
  }

  // UPDATE
  Future<int> update(Belanja b) async => (await database)
      .update('belanja', b.toMap(), where: 'id = ?', whereArgs: [b.id]);

  // DELETE
  Future<int> delete(int id) async =>
      (await database).delete('belanja', where: 'id = ?', whereArgs: [id]);
}
