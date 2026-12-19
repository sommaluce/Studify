import "package:provider/provider.dart";

import "../providers/subject_provider.dart";

import 'package:material_ui/material_ui.dart';

import '../models/study_task.dart';
import '../widgets/task_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    required this.tasks,
    required this.onTaskChanged,
    required this.onEditTask,
    required this.onOpenTask,
    required this.onDeleteTask,
    super.key,
  });

  final List<StudyTask> tasks;
  final void Function(StudyTask task, bool completed) onTaskChanged;
  final ValueChanged<StudyTask> onEditTask;
  final ValueChanged<StudyTask> onOpenTask;
  final ValueChanged<StudyTask> onDeleteTask;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String query = '';
  TaskStatus? status;
  bool byPriority = false;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = context.watch<SubjectProvider>();
    final results = widget.tasks.where((t) {
      if (status != null && t.status != status) return false;
      return [
        t.title,
        t.description,
        t.category,
        subjects.findById(t.subjectId)?.name ?? '',
      ].any((s) => s.toLowerCase().contains(query));
    }).toList();
    if (byPriority) {
      results.sort(
        (a, b) => a.priority == b.priority
            ? a.dueDate.compareTo(b.dueDate)
            : a.priority.index.compareTo(b.priority.index),
      );
    }
    const filters = <TaskStatus?, String>{
      null: 'All',
      TaskStatus.toDo: 'To do',
      TaskStatus.inProgress: 'In progress',
      TaskStatus.done: 'Done',
    };
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 108),
      itemCount: 1 + results.length,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Tasks',
                      style: TextStyle(
                        fontSize: 32,
                        letterSpacing: -1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => byPriority = !byPriority),
                    icon: const Icon(Icons.sort_rounded),
                    label: Text(byPriority ? 'Priority' : 'Due date'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: search,
                onChanged: (s) =>
                    setState(() => query = s.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search tasks, notes or subjects',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            search.clear();
                            setState(() => query = '');
                          },
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Wrap(
                  spacing: 6,
                  children: [
                    for (final e in filters.entries)
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(e.value),
                        selected: e.key == status,
                        onSelected: (_) => setState(() => status = e.key),
                      ),
                  ],
                ),
              ),
              if (results.isEmpty)
                Center(
                  child: Text(
                    widget.tasks.isEmpty
                        ? 'Add a task to get started.'
                        : 'No matching tasks. Try another filter.',
                  ),
                ),
            ],
          );
        }
        final t = results[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TaskCard(
            task: t,
            onChanged: (v) => widget.onTaskChanged(t, v ?? false),
            onTap: () => widget.onOpenTask(t),
            onEdit: () => widget.onEditTask(t),
            onDelete: () => widget.onDeleteTask(t),
          ),
        );
      },
    );
  }
}
