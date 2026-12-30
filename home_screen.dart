import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'db.dart';
import 'task_form.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, Object?> user;
  const HomeScreen({super.key, required this.user});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> with WidgetsBindingObserver {
  List<Map<String, Object?>> items = [];
  String query = '';
  int get uid => widget.user['id'] as int;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('Lifecycle: $state');
    if (state == AppLifecycleState.resumed) load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> load() async {
    final r = await DB.tasks(uid, query);
    if (mounted) setState(() => items = r);
  }

  Future<void> openForm([Map<String, Object?>? task]) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => TaskForm(uid: uid, task: task)));
    load();
  }

  Future<void> remove(int id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this task?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    await DB.delete(id);
    load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text("${widget.user['name']}'s Tasks"), actions: [
          IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()))),
        ]),
        floatingActionButton: FloatingActionButton(
            onPressed: openForm, child: const Icon(Icons.add)),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                  hintText: 'Search tasks', prefixIcon: Icon(Icons.search)),
              onChanged: (v) {
                query = v;
                load();
              },
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No tasks found'))
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final t = items[i];
                      final done = t['done'] == 1;
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: Checkbox(
                              value: done,
                              onChanged: (v) async {
                                await DB.save(
                                    {'done': v! ? 1 : 0}, t['id'] as int);
                                load();
                              }),
                          title: Text('${t['title']}',
                              style: TextStyle(
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null)),
                          subtitle: Text(
                              '${t['high'] == 1 ? 'HIGH • ' : ''}${t['description']}'),
                          onTap: () => openForm(t),
                          trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => remove(t['id'] as int)),
                        ),
                      );
                    }),
          ),
        ]),
      );
}
