import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper({DatabaseFactory? factory, this._path})
    : _factory = factory ?? databaseFactory;
  final DatabaseFactory _factory;
  final String? _path;
  Future<Database>? _opening;
  static const schema = """CREATE TABLE notes(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT,
    body TEXT,
    imagePath TEXT,
    lat REAL,
    lng REAL
  )""";
  Future<Database> get database => _opening ??= _open();
  Future<Database> _open() async {
    try {
      final path =
          _path ?? p.join(await _factory.getDatabasesPath(), 'notes.db');
      return await _factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute(schema);
          },
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final pending = _opening;
    _opening = null;
    if (pending != null) {
      await (await pending).close();
    }
  }
}
