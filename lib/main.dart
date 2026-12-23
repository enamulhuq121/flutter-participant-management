import 'package:material_ui/material_ui.dart';

import 'name_store.dart';

void main() {
  runApp(NameSaveApp(store: SqliteNameStore()));
}

class NameSaveApp extends StatelessWidget {
  const NameSaveApp({super.key, required this.store});

  final NameStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF07A169)),
      ),
      home: NameSavePage(store: store),
    );
  }
}

class NameSavePage extends StatefulWidget {
  const NameSavePage({super.key, required this.store});

  final NameStore store;

  @override
  State<NameSavePage> createState() => _NameSavePageState();
}

class _NameSavePageState extends State<NameSavePage> {
  final nameController = TextEditingController();
  bool saving = false;

  // Read the input, validate it, and save it in SQLite.
  Future<void> saveName() async {
    if (saving) return;
    final name = nameController.text.trim();
    if (name.isEmpty) {
      showMessage('Enter the name correctly');
      return;
    }

    setState(() => saving = true);
    try {
      await widget.store.saveName(name);
      if (!mounted) return;
      nameController.clear();
      FocusScope.of(context).unfocus();
      showMessage('Name saved');
    } catch (_) {
      if (mounted) showMessage('Could not save the name');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Name Save App')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: nameController,
                enabled: !saving,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: saving ? null : saveName,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
