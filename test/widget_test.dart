import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_management_app/main.dart';
import 'package:participant_management_app/name_store.dart';

class FakeStore implements NameStore {
  final names = <String>[];
  bool failSave = false;

  @override
  Future<String?> latestName() async => names.isEmpty ? null : names.last;

  @override
  Future<void> saveName(String name) async {
    if (failSave) throw StateError('test failure');
    names.add(name);
  }
}

void main() {
  testWidgets('Empty input is rejected without changing the saved name', (
    tester,
  ) async {
    final store = FakeStore();
    await tester.pumpWidget(NameSaveApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('No name saved yet'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the name correctly'), findsOneWidget);
    expect(store.names, isEmpty);
    expect(find.text('No name saved yet'), findsOneWidget);
  });

  testWidgets('Existing row shown; valid saves insert and update latest', (
    tester,
  ) async {
    final store = FakeStore()..names.add('Old name');
    await tester.pumpWidget(NameSaveApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Old name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  Rima  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.names, ['Old name', 'Rima']);
    expect(find.text('Rima'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    await tester.enterText(find.byType(TextField), 'Tanim');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.names, ['Old name', 'Rima', 'Tanim']);
    expect(find.text('Tanim'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(NameSaveApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Tanim'), findsOneWidget);
  });

  testWidgets('Failed save preserves old display and input', (tester) async {
    final store = FakeStore()
      ..names.add('Rima')
      ..failSave = true;
    await tester.pumpWidget(NameSaveApp(store: store));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tanim');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.names, ['Rima']);
    expect(find.text('Rima'), findsOneWidget);
    expect(find.text('Tanim'), findsOneWidget);
    expect(find.text('Could not save the name'), findsOneWidget);
  });
}
