import 'dart:io';

import 'package:material_ui/material_ui.dart';

class NoteImage extends StatelessWidget {
  const NoteImage({
    super.key,
    required this.path,
    this.height = 180,
    this.fit = BoxFit.cover,
  });
  final String path;
  final double height;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Image.file(
      File(path),
      height: height,
      width: double.infinity,
      fit: fit,
      errorBuilder: (context, error, stack) => Container(
        height: 100,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_outlined),
            SizedBox(width: 8),
            Flexible(child: Text('فایل تصویر در دسترس نیست')),
          ],
        ),
      ),
    ),
  );
}
