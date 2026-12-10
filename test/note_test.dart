import 'package:flutter_test/flutter_test.dart';
import 'package:notes_image_location/models/note.dart';
import 'package:notes_image_location/utils/validators.dart';

void main() {
  test('nullable attachment fields round trip', () {
    const n = Note(title: 'متن', body: 'بدنه');
    final copy = Note.fromMap(n.toMap());
    expect(copy.toMap(), n.toMap());
    expect(copy.hasLocation, false);
  });
  test('SQLite numeric coordinates are converted to double', () {
    final n = Note.fromMap({
      'id': 2,
      'title': 'A',
      'body': '',
      'lat': 35,
      'lng': 51.4,
    });
    expect(n.lat, 35.0);
    expect(n.hasLocation, true);
  });
  test(
    'copyWith preserves omitted fields and explicitly clears attachments',
    () {
      const n = Note(
        id: 1,
        title: 'A',
        body: 'B',
        imagePath: '/image.jpg',
        lat: 1,
        lng: 2,
      );
      expect(n.copyWith(title: 'C').imagePath, '/image.jpg');
      final copy = n.copyWith(imagePath: null, lat: null, lng: null);
      expect(copy.imagePath, isNull);
      expect(copy.hasLocation, false);
      expect(copy.id, 1);
      expect(n.imagePath, '/image.jpg');
    },
  );
  test('title validation handles whitespace and length', () {
    expect(validateTitle(null), isNotNull);
    expect(validateTitle('   '), isNotNull);
    expect(validateTitle('عنوان'), isNull);
    expect(validateTitle('a' * 161), isNotNull);
  });
}
