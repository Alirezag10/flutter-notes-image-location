import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../services/image_service.dart';
import '../services/location_service.dart';
import '../widgets/note_image.dart';
import '../utils/feedback.dart';
import 'add_edit_note_screen.dart';

class NoteDetailsScreen extends StatefulWidget {
  const NoteDetailsScreen({
    super.key,
    required this.note,
    required this.repository,
    required this.images,
    required this.location,
  });
  final Note note;
  final NoteRepository repository;
  final ImageService images;
  final LocationService location;
  @override
  State<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  late Note _note;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _note = widget.note;
  }

  Future<void> _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AddEditNoteScreen(
          note: _note,
          repository: widget.repository,
          images: widget.images,
          location: widget.location,
        ),
      ),
    );
    try {
      final note = await widget.repository.find(_note.id!);
      if (mounted) {
        if (note == null) {
          Navigator.pop(context);
        } else {
          setState(() => _note = note);
        }
      }
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'خواندن تغییرات ممکن نشد. به فهرست برگردید و دوباره تلاش کنید.',
        );
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف یادداشت؟'),
        content: const Text(
          'یادداشت و عکس همراه آن حذف می‌شوند. این کار قابل بازگشت نیست.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف یادداشت'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.repository.delete(_note.id!);
      try {
        await widget.images.remove(_note.imagePath);
      } catch (_) {
        /* Startup prune retries file cleanup after committed deletion. */
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, 'حذف یادداشت انجام نشد. دوباره تلاش کنید.');
      }
    }
  }

  Future<void> _map() async {
    try {
      await widget.location.openMap(_note.lat!, _note.lng!);
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'نقشه باز نشد. برنامه نقشه یا مرورگر را بررسی کنید.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('جزئیات یادداشت'),
        actions: [
          IconButton(
            tooltip: 'ویرایش یادداشت',
            onPressed: _busy ? null : _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'حذف یادداشت',
            onPressed: _busy ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                SelectableText(
                  _note.title,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                if (_note.imagePath != null) ...[
                  NoteImage(
                    path: _note.imagePath!,
                    height: 300,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 24),
                ],
                SelectableText(
                  _note.body.isEmpty ? 'این یادداشت متنی ندارد.' : _note.body,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(height: 1.8),
                ),
                if (_note.hasLocation) ...[
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    'مکان ثبت‌شده',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    'Latitude: ${_note.lat!.toStringAsFixed(6)}\nLongitude: ${_note.lng!.toStringAsFixed(6)}',
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _map,
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('نمایش روی نقشه'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'با باز کردن نقشه، مختصات به برنامه نقشه انتخابی شما داده می‌شود.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (_busy) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
