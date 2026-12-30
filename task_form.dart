import 'package:flutter/material.dart';
import 'db.dart';

class TaskForm extends StatefulWidget {
  final int uid;
  final Map<String, Object?>? task;
  const TaskForm({super.key, required this.uid, this.task});
  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final form = GlobalKey<FormState>();
  late final title =
      TextEditingController(text: widget.task?['title'] as String?);
  late final desc =
      TextEditingController(text: widget.task?['description'] as String?);
  late bool high = widget.task?['high'] == 1;

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    await DB.save({
      'user_id': widget.uid,
      'title': title.text.trim(),
      'description': desc.text.trim(),
      'high': high ? 1 : 0,
    }, widget.task?['id'] as int?);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(widget.task == null ? 'Add Task' : 'Edit Task')),
        body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TextFormField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Title is required' : null),
            const SizedBox(height: 12),
            TextFormField(
                controller: desc,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description')),
            SwitchListTile(
                title: const Text('High priority'),
                value: high,
                onChanged: (v) => setState(() => high = v)),
            FilledButton(onPressed: save, child: const Text('Save')),
          ]),
        ),
      );
}
