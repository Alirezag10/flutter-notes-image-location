import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_image_location/main.dart';
import 'package:notes_image_location/database/database_helper.dart';
import 'package:notes_image_location/models/note.dart';
import 'package:notes_image_location/repositories/note_repository.dart';
import 'package:notes_image_location/services/image_service.dart';
import 'package:notes_image_location/services/location_service.dart';

class MemoryRepository extends NoteRepository {
  MemoryRepository() : super(DatabaseHelper(factory: databaseFactoryFfi));
  final notes = <Note>[];
  int nextId = 1;
  @override
  Future<List<Note>> list({String query = '', bool newestFirst = true}) async {
    final result =
        notes
            .where((n) => n.title.contains(query) || n.body.contains(query))
            .toList()
          ..sort(
            (a, b) =>
                newestFirst ? b.id!.compareTo(a.id!) : a.id!.compareTo(b.id!),
          );
    return result;
  }

  @override
  Future<Note> save(Note note) async {
    final result = note.id == null ? note.copyWith(id: nextId++) : note;
    notes.removeWhere((n) => n.id == result.id);
    notes.add(result);
    return result;
  }

  @override
  Future<Note?> find(int id) async =>
      notes.where((n) => n.id == id).firstOrNull;
  @override
  Future<void> delete(int id) async {
    notes.removeWhere((n) => n.id == id);
  }
}

class TestImages extends ImageService {
  @override
  Future<String?> recover() async => null;
  @override
  Future<void> prune(Set<String> used) async {}
}

void main() {
  testWidgets(
    'empty state, validation, create, details, edit, search and confirmed deletion',
    (tester) async {
      final repo = MemoryRepository();
      await tester.pumpWidget(
        NotesApp(
          repository: repo,
          images: TestImages(),
          location: LocationService(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('اولین یادداشت شما'), findsOneWidget);
      await tester.tap(find.text('نوشتن یادداشت'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('ذخیره یادداشت'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('ذخیره یادداشت'));
      await tester.pumpAndSettle();
      expect(find.text('عنوان یادداشت را وارد کنید.'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(TextFormField).first,
        -300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.enterText(find.byType(TextFormField).at(0), 'آزمایش');
      await tester.enterText(find.byType(TextFormField).at(1), 'متن آزمایش');
      await tester.scrollUntilVisible(
        find.text('ذخیره یادداشت'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('ذخیره یادداشت'));
      await tester.pumpAndSettle();
      expect(repo.notes.length, 1);
      await tester.tap(find.text('آزمایش'));
      await tester.pumpAndSettle();
      expect(find.text('جزئیات یادداشت'), findsOneWidget);
      await tester.tap(find.byTooltip('ویرایش یادداشت'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'ویرایش');
      await tester.scrollUntilVisible(
        find.text('ذخیره یادداشت'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('ذخیره یادداشت'));
      await tester.pumpAndSettle();
      expect(find.text('ویرایش'), findsOneWidget);
      await tester.tap(find.byTooltip('حذف یادداشت'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('انصراف'));
      await tester.pumpAndSettle();
      expect(repo.notes.length, 1);
      await tester.tap(find.byTooltip('حذف یادداشت'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'حذف یادداشت'));
      await tester.pumpAndSettle();
      expect(repo.notes, isEmpty);
      await tester.enterText(find.byType(TextField), 'بدون نتیجه');
      await tester.pumpAndSettle();
      expect(find.text('یادداشتی پیدا نشد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final landscape in [false, true]) {
    testWidgets('dark RTL layout with large text, landscape=$landscape', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = landscape
          ? const Size(844, 390)
          : const Size(390, 844);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(
        NotesApp(
          repository: MemoryRepository(),
          images: TestImages(),
          location: LocationService(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        Directionality.of(tester.element(find.byType(TextField))),
        TextDirection.rtl,
      );
      if (landscape) {
        tester.view.viewInsets = const FakeViewPadding(bottom: 220);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'جست‌وجو');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
