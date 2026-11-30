import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

class FavouritesDb {
  FavouritesDb(this._db);

  final Database _db;

  static const _table = 'favourites';

  static Future<FavouritesDb> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE $_table (
            uuid TEXT PRIMARY KEY,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL,
            city TEXT NOT NULL,
            country TEXT NOT NULL,
            postcode TEXT NOT NULL,
            nat TEXT NOT NULL,
            age INTEGER NOT NULL,
            thumbnail TEXT NOT NULL,
            picture TEXT NOT NULL,
            birthday TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            id_value TEXT,
            saved_at INTEGER NOT NULL
          )'''),
      ),
    );
    return FavouritesDb(db);
  }

  /// [savedAt] lets a test control the order; the app uses now.
  Future<void> add(Person person, {DateTime? savedAt}) => _db.insert(
        _table,
        {
          ...person.toMap(),
          'saved_at': (savedAt ?? DateTime.now()).millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(Person.fromMap).toList();
  }

  Future<List<Person>> search(String text) async {
    final pattern = '%$text%';
    final rows = await _db.query(
      _table,
      where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: 'saved_at DESC',
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<bool> isFavourite(String uuid) async {
    final rows = await _db.query(
      _table,
      columns: ['uuid'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> count() async =>
      Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM $_table')) ?? 0;

  Future<void> remove(String uuid) =>
      _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);

  Future<void> close() => _db.close();
}
