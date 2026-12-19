import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/study_task.dart';
import '../providers/subject_provider.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onChanged,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });
  final StudyTask task;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onTap, onEdit, onDelete;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final subject = context.watch<SubjectProvider>().findById(task.subjectId);
    final now = DateTime.now(), due = task.dueDate;
    final overdue = !task.completed && due.isBefore(now);
    final date = DateUtils.isSameDay(now, due)
        ? 'Today'
        : MaterialLocalizations.of(context).formatMediumDate(due);
    final priority = [
      c.error,
      c.brightness == Brightness.dark ? Colors.amber : const Color(0xff995400),
      c.primary,
    ][task.priority.index];
    final info = [
      if (subject != null) subject.name,
      if (task.category.isNotEmpty) task.category,
      if (task.status == TaskStatus.inProgress) 'In progress',
    ];
    return Material(
      color: c.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: c.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Checkbox(
              semanticLabel: 'Complete ${task.title}',
              value: task.completed,
              onChanged: onChanged,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (info.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          info.join('  ·  '),
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 5,
                      children: [
                        Text(
                          '$date  ${TimeOfDay.fromDateTime(due).format(context)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: overdue ? c.error : c.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!task.completed)
                          Text(
                            '⚑ ${task.priority.name}',
                            style: TextStyle(
                              fontSize: 12,
                              color: priority,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Task options',
              onSelected: (s) => s == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
