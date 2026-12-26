import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'task.dart';

void main() => runApp(const TaskLaneApp());

class TaskLaneApp extends StatelessWidget {
  const TaskLaneApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TaskLane',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff176e65)),
      scaffoldBackgroundColor: const Color(0xfff3f6f5),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: const TaskHome(),
  );
}

class TaskHome extends StatefulWidget {
  const TaskHome({super.key});
  @override
  State<TaskHome> createState() => _TaskHomeState();
}

class _TaskHomeState extends State<TaskHome> {
  List<Task> tasks = [];
  String filter = 'All';
  bool loading = true;
  String? error;
  static const storageKey = 'tasklane.tasks.v1';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(storageKey);
      if (!mounted) return;
      setState(() {
        tasks = value == null ? [] : decodeTasks(value);
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Could not read saved tasks.';
        });
      }
    }
  }

  Future<void> _save(List<Task> next) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(storageKey, encodeTasks(next))) {
        throw Exception();
      }
      if (mounted) {
        setState(() {
          tasks = next;
          error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Could not save changes. Please try again.';
        });
      }
    }
  }

  Future<void> _edit([Task? existing]) async {
    final result = await showDialog<Task>(
      context: context,
      builder: (_) => TaskEditor(existing: existing),
    );
    if (result == null || !mounted) return;
    await _save(
      existing == null
          ? [result, ...tasks]
          : tasks.map((t) => t.id == result.id ? result : t).toList(),
    );
  }

  Future<void> _toggle(Task task) => _save(
    tasks.map((t) => t.id == task.id ? t.copyWith(done: !t.done) : t).toList(),
  );
  Future<void> _remove(Task task) async {
    final previous = List<Task>.of(tasks);
    await _save(tasks.where((t) => t.id != task.id).toList());
    if (!mounted || error != null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task removed'),
        action: SnackBarAction(label: 'Undo', onPressed: () => _save(previous)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((t) => t.done).length;
    final visible =
        tasks
            .where(
              (t) => filter == 'All' || (filter == 'Done' ? t.done : !t.done),
            )
            .toList();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.view_kanban_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'TaskLane',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                const Text(
                  'YOUR WORKSPACE',
                  style: TextStyle(
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Plan your tasks',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1.5,
                  ),
                ),
                const Text('Organize your work and track your progress.'),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$completed of ${tasks.length} completed',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: tasks.isEmpty ? 0 : completed / tasks.length,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final f in ['All', 'Open', 'Done'])
                      ChoiceChip(
                        label: Text(f),
                        selected: filter == f,
                        onSelected: (_) => setState(() => filter = f),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (loading)
                  const Center(child: CircularProgressIndicator())
                else if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'No tasks here yet. Add a task to get started.',
                      ),
                    ),
                  )
                else
                  for (final task in visible)
                    Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: task.done,
                          onChanged: (_) => _toggle(task),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration:
                                task.done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(
                          '${task.priority.name.toUpperCase()}${task.notes.isEmpty ? '' : ' · ${task.notes}'}',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _edit(task);
                            } else {
                              _remove(task);
                            }
                          },
                          itemBuilder:
                              (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: loading ? null : () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
    );
  }
}

class TaskEditor extends StatefulWidget {
  const TaskEditor({super.key, this.existing});
  final Task? existing;
  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController title = TextEditingController(
    text: widget.existing?.title ?? '',
  );
  late final TextEditingController notes = TextEditingController(
    text: widget.existing?.notes ?? '',
  );
  late Priority priority = widget.existing?.priority ?? Priority.medium;
  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.existing == null ? 'New task' : 'Edit task'),
    content: SingleChildScrollView(
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: title,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Task title'),
              validator:
                  (v) => v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: notes,
              maxLength: 500,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            DropdownButtonFormField<Priority>(
              value: priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: [
                for (final p in Priority.values)
                  DropdownMenuItem(value: p, child: Text(p.name)),
              ],
              onChanged: (p) {
                if (p != null) setState(() => priority = p);
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) return;
          final old = widget.existing;
          Navigator.pop(
            context,
            Task(
              id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
              title: title.text.trim(),
              notes: notes.text.trim(),
              priority: priority,
              done: old?.done ?? false,
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}
