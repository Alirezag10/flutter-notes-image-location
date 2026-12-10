import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:notes_image_location/database/database_helper.dart';
import 'package:notes_image_location/repositories/note_repository.dart';
import 'package:notes_image_location/models/note.dart';

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late DatabaseHelper helper;
  late NoteRepository repo;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('notes_test_');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: '${dir.path}/test.db',
    );
    repo = NoteRepository(helper);
  });
  tearDown(() async {
    await helper.close();
    await dir.delete(recursive: true);
  });
  test('schema exactly matches slide', () async {
    final columns = await (await helper.database).rawQuery(
      'PRAGMA table_info(notes)',
    );
    expect(columns.map((c) => c['name']).toList(), [
      'id',
      'title',
      'body',
      'imagePath',
      'lat',
      'lng',
    ]);
    expect(columns.map((c) => c['type']).toList(), [
      'INTEGER',
      'TEXT',
      'TEXT',
      'TEXT',
      'REAL',
      'REAL',
    ]);
    expect(columns.skip(3).every((c) => c['notnull'] == 0), true);
  });
  test(
    'CRUD, Unicode search, sorting, null clearing and persistence',
    () async {
      final a = await repo.save(
        const Note(
          title: '  سفر  ',
          body: 'تهران',
          imagePath: '/private/a.jpg',
          lat: 35.7,
          lng: 51.4,
        ),
      );
      final b = await repo.save(const Note(title: 'Study', body: 'Flutter'));
      expect((await repo.list()).map((n) => n.id), [b.id, a.id]);
      expect((await repo.list(newestFirst: false)).first.id, a.id);
      expect((await repo.list(query: 'تهران')).single.id, a.id);
      expect((await repo.list(query: 'study')).single.id, b.id);
      expect((await repo.list(query: "' OR 1=1 --")), isEmpty);
      await repo.save(
        a.copyWith(title: 'ویرایش', imagePath: null, lat: null, lng: null),
      );
      await helper.close();
      final updated = await repo.find(a.id!);
      expect(updated!.title, 'ویرایش');
      expect(updated.imagePath, isNull);
      expect(updated.lat, isNull);
      await repo.delete(b.id!);
      expect(await repo.find(b.id!), isNull);
      expect((await repo.list()).length, 1);
    },
  );
  test('invalid input and missing update do not alter database', () async {
    await expectLater(
      repo.save(const Note(title: ' ', body: '')),
      throwsArgumentError,
    );
    await expectLater(
      repo.save(const Note(title: 'A', body: '', lat: 91, lng: 0)),
      throwsArgumentError,
    );
    await expectLater(
      repo.save(const Note(title: 'A', body: '', lat: 2)),
      throwsArgumentError,
    );
    await expectLater(
      repo.save(const Note(id: 900, title: 'A', body: '')),
      throwsStateError,
    );
    expect(await repo.list(), isEmpty);
  });
}
