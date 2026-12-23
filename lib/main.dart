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
  String? latestName;
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    loadLatestName();
  }

  // Read the last saved row when the app opens.
  Future<void> loadLatestName() async {
    try {
      final name = await widget.store.latestName();
      if (mounted) setState(() => latestName = name);
    } catch (_) {
      if (mounted) showMessage('Could not read the saved name');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Save a row, then display the saved value.
  Future<void> saveName() async {
    if (loading || saving) return;
    final name = nameController.text.trim();
    if (name.isEmpty) {
      showMessage('Enter the name correctly');
      return;
    }

    setState(() => saving = true);
    try {
      await widget.store.saveName(name);
      if (!mounted) return;
      setState(() => latestName = name);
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: nameController,
                enabled: !loading && !saving,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: loading || saving ? null : saveName,
                child: const Text('Save'),
              ),
              const SizedBox(height: 24),
              const Text('Last saved name:'),
              const SizedBox(height: 8),
              Text(
                loading ? 'Loading...' : latestName ?? 'No name saved yet',
                key: const Key('latestName'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
