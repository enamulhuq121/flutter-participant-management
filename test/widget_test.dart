import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_management_app/main.dart';
import 'package:participant_management_app/name_store.dart';

class FakeStore implements NameStore {
  final names = <String>[];
  bool failSave = false;

  @override
  Future<void> saveName(String name) async {
    if (failSave) throw StateError('test failure');
    names.add(name);
  }
}

void main() {
  testWidgets('Only name and Save; empty input is rejected', (tester) async {
    final store = FakeStore();
    await tester.pumpWidget(NameSaveApp(store: store));
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Last saved name'), findsNothing);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the name correctly'), findsOneWidget);
    expect(store.names, isEmpty);
  });

  testWidgets('Each valid name is inserted, cleared and not displayed', (
    tester,
  ) async {
    final store = FakeStore()..names.add('Old name');
    await tester.pumpWidget(NameSaveApp(store: store));
    expect(find.text('Old name'), findsNothing);
    await tester.enterText(find.byType(TextField), '  Rima  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.names, ['Old name', 'Rima']);
    expect(find.text('Name saved'), findsOneWidget);
    expect(find.text('Rima'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    await tester.enterText(find.byType(TextField), 'Tanim');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.names, ['Old name', 'Rima', 'Tanim']);
    expect(find.text('Tanim'), findsNothing);
  });

  testWidgets('Failed save keeps input for retry', (tester) async {
    final store = FakeStore()..failSave = true;
    await tester.pumpWidget(NameSaveApp(store: store));
    await tester.enterText(find.byType(TextField), 'Tanim');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.names, isEmpty);
    expect(find.text('Tanim'), findsOneWidget);
    expect(find.text('Could not save the name'), findsOneWidget);
  });
}
