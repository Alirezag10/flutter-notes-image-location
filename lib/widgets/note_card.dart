import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import 'note_image.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.onTap});
  final Note note;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.imagePath != null) ...[
              NoteImage(path: note.imagePath!),
              const SizedBox(height: 16),
            ],
            Text(
              note.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (note.body.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                note.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'یادداشت #${note.id}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const Spacer(),
                if (note.hasLocation)
                  const Tooltip(
                    message: 'دارای موقعیت مکانی',
                    child: Icon(Icons.location_on_outlined, size: 20),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
