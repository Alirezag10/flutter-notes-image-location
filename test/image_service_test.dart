import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notes_image_location/services/image_service.dart';

void main() {
  test(
    'images persist, prune removes orphans and external files are protected',
    () async {
      final root = await Directory.systemTemp.createTemp('image_test_');
      try {
        final source = File('${root.path}/source.png');
        await source.writeAsBytes([1, 2, 3]);
        final service = ImageService(directory: () async => root);
        final first = await service.importFile(source.path);
        final second = await service.importFile(source.path);
        expect(first, isNot(second));
        expect(await File(first).readAsBytes(), [1, 2, 3]);
        await service.remove(source.path);
        expect(await source.exists(), true);
        await service.prune({second});
        expect(await File(first).exists(), false);
        expect(await File(second).exists(), true);
        await service.remove(second);
        expect(await File(second).exists(), false);
        await service.remove(second);
      } finally {
        await root.delete(recursive: true);
      }
    },
  );
  test('failed import leaves no partial file', () async {
    final root = await Directory.systemTemp.createTemp('image_missing_');
    try {
      final service = ImageService(directory: () async => root);
      await expectLater(
        service.importFile('${root.path}/missing.jpg'),
        throwsA(isA<FileSystemException>()),
      );
      expect(await (await service.folder).list().length, 0);
    } finally {
      await root.delete(recursive: true);
    }
  });
}
