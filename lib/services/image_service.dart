import 'dart:io';
import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageService {
  ImageService({ImagePicker? picker, Future<Directory> Function()? directory})
    : _picker = picker ?? ImagePicker(),
      _directory = directory ?? getApplicationDocumentsDirectory;
  final ImagePicker _picker;
  final Future<Directory> Function() _directory;
  Future<Directory> get folder async =>
      Directory(p.join((await _directory()).path, 'note_images'))
          .create(recursive: true);
  Future<String?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 88,
    );
    return file == null ? null : importFile(file.path);
  }

  Future<String> importFile(String source) async {
    final dir = await folder;
    final ext = p.extension(source).toLowerCase();
    final safeExt = RegExp(r'^\.[a-z0-9]{1,6}$').hasMatch(ext) ? ext : '.jpg';
    final target = p.join(
      dir.path,
      '${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}$safeExt',
    );
    try {
      await File(source).copy(target);
      return target;
    } catch (_) {
      await remove(target);
      rethrow;
    }
  }

  Future<String?> recover() async {
    final result = await _picker.retrieveLostData();
    if (result.exception != null) throw result.exception!;
    final files = result.files;
    return files == null || files.isEmpty ? null : importFile(files.first.path);
  }

  Future<void> remove(String? path) async {
    if (path == null) return;
    final dir = await folder;
    // Never delete files outside this application's managed image directory.
    if (!p.isWithin(dir.path, p.normalize(p.absolute(path)))) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  Future<void> prune(Set<String> used) async {
    final dir = await folder;
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File && !used.contains(entity.path)) await entity.delete();
    }
  }
}
