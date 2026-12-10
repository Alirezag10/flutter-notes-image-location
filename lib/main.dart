import 'package:material_ui/material_ui.dart';

import 'database/database_helper.dart';
import 'repositories/note_repository.dart';
import 'services/image_service.dart';
import 'services/location_service.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    NotesApp(
      repository: NoteRepository(DatabaseHelper()),
      images: ImageService(),
      location: LocationService(),
    ),
  );
}

class NotesApp extends StatefulWidget {
  const NotesApp({
    super.key,
    required this.repository,
    required this.images,
    required this.location,
  });
  final NoteRepository repository;
  final ImageService images;
  final LocationService location;
  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  ThemeMode _mode = ThemeMode.system;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'یادداشت‌ها',
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.build(Brightness.light),
    darkTheme: AppTheme.build(Brightness.dark),
    themeMode: _mode,
    home: HomeScreen(
      repository: widget.repository,
      images: widget.images,
      location: widget.location,
      mode: _mode,
      onTheme: (mode) => setState(() => _mode = mode),
    ),
  );
}
