import '../database/database_helper.dart';
import '../models/note.dart';
import '../utils/validators.dart';

class NoteRepository {
  NoteRepository(this.helper);
  final DatabaseHelper helper;
  Future<List<Note>> list({String query = '', bool newestFirst = true}) async {
    final db = await helper.database;
    final rows = await db.query(
      'notes',
      orderBy: 'id ${newestFirst ? 'DESC' : 'ASC'}',
    );
    // Dart matching is Unicode-aware; SQLite's default LIKE is ASCII-only.
    final needle = query.trim().toLowerCase();
    return rows
        .map(Note.fromMap)
        .where(
          (n) =>
              needle.isEmpty ||
              n.title.toLowerCase().contains(needle) ||
              n.body.toLowerCase().contains(needle),
        )
        .toList();
  }

  Future<Note?> find(int id) async {
    final rows = await (await helper.database).query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Note.fromMap(rows.first);
  }

  Future<Note> save(Note note) async {
    final error = validateTitle(note.title);
    if (error != null) throw ArgumentError(error);
    if ((note.lat == null) != (note.lng == null) ||
        (note.lat != null && (!note.lat!.isFinite || note.lat!.abs() > 90)) ||
        (note.lng != null && (!note.lng!.isFinite || note.lng!.abs() > 180))) {
      throw ArgumentError('مختصات معتبر نیست.');
    }
    final db = await helper.database;
    final clean = note.copyWith(
      title: note.title.trim(),
      body: note.body.trim(),
    );
    final values = clean.toMap()..remove('id');
    if (clean.id == null) {
      return clean.copyWith(id: await db.insert('notes', values));
    }
    final count = await db.update(
      'notes',
      values,
      where: 'id = ?',
      whereArgs: [clean.id],
    );
    if (count != 1) throw StateError('یادداشت دیگر موجود نیست.');
    return clean;
  }

  Future<void> delete(int id) async {
    await (await helper.database).delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
