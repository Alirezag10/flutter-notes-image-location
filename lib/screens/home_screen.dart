import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../services/image_service.dart';
import '../services/location_service.dart';
import '../widgets/note_card.dart';
import '../widgets/empty_state.dart';
import '../utils/feedback.dart';
import 'add_edit_note_screen.dart';
import 'note_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.images,
    required this.location,
    required this.mode,
    required this.onTheme,
  });
  final NoteRepository repository;
  final ImageService images;
  final LocationService location;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onTheme;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true, _newest = true;
  bool _initializing = true;
  String? _error;
  int _request = 0;
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await _load();
    String? recovered;
    try {
      recovered = await widget.images.recover();
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'بازیابی عکس ممکن نشد. دوباره عکس را انتخاب کنید.',
        );
      }
    }
    try {
      final all = await widget.repository.list();
      await widget.images.prune({
        ...all.map((n) => n.imagePath).whereType<String>(),
        ?recovered,
      });
    } catch (_) {
      /* Retry cleanup at next startup, never risk deleting referenced files. */
    }
    if (mounted) setState(() => _initializing = false);
    if (recovered != null && mounted) {
      showMessage(context, 'عکس انتخاب‌شده بازیابی شد. یادداشت را ذخیره کنید.');
      await _edit(recovered: recovered);
    }
  }

  Future<void> _load() async {
    final request = ++_request;
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final notes = await widget.repository.list(
        query: _search.text,
        newestFirst: _newest,
      );
      if (mounted && request == _request) {
        setState(() {
          _notes = notes;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted && request == _request) {
        setState(() {
          _error = 'خواندن یادداشت‌ها ممکن نشد. دوباره تلاش کنید.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _edit({String? recovered}) async {
    if (_initializing) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditNoteScreen(
          repository: widget.repository,
          images: widget.images,
          location: widget.location,
          recoveredImage: recovered,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _details(Note note) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteDetailsScreen(
          note: note,
          repository: widget.repository,
          images: widget.images,
          location: widget.location,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('یادداشت‌ها'),
      actions: [
        PopupMenuButton<ThemeMode>(
          tooltip: 'رنگ‌بندی برنامه',
          initialValue: widget.mode,
          onSelected: widget.onTheme,
          icon: const Icon(Icons.contrast_rounded),
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: ThemeMode.system,
              child: Text('هماهنگ با دستگاه'),
            ),
            PopupMenuItem(value: ThemeMode.light, child: Text('حالت روشن')),
            PopupMenuItem(value: ThemeMode.dark, child: Text('حالت تیره')),
          ],
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: (_loading || _initializing) ? null : () => _edit(),
      icon: const Icon(Icons.add),
      label: const Text('یادداشت جدید'),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: RefreshIndicator(
            onRefresh: _load,
            child: CustomScrollView(
              key: const PageStorageKey('notes-list'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'هر یادداشت، یک خاطره',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'متن، عکس و مکان؛ همراه شما و روی دستگاه شما.',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _search,
                          onChanged: (_) => _load(),
                          decoration: InputDecoration(
                            hintText: 'جست‌وجو در عنوان و متن',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: IconButton(
                              tooltip: 'پاک کردن جست‌وجو',
                              onPressed: () {
                                _search.clear();
                                _load();
                              },
                              icon: const Icon(Icons.close),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              Text(
                                '${_notes.length} یادداشت',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  _newest = !_newest;
                                  _load();
                                },
                                icon: const Icon(Icons.swap_vert),
                                label: Text(
                                  _newest
                                      ? 'جدیدترین ابتدا'
                                      : 'قدیمی‌ترین ابتدا',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_loading || _initializing)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _load,
                              child: const Text('تلاش مجدد'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else if (_notes.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      searching: _search.text.trim().isNotEmpty,
                      onCreate: () => _edit(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 104),
                    sliver: SliverList.separated(
                      itemCount: _notes.length,
                      separatorBuilder: (_, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (_, index) => NoteCard(
                        note: _notes[index],
                        onTap: () => _details(_notes[index]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
