import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/study_task.dart';
import '../providers/task_provider.dart';
import '../widgets/focus_panel.dart';
import '../widgets/task_card.dart';
import 'calendar_screen.dart';
import 'task_form_screen.dart';
import 'task_list_screen.dart';
import 'task_detail_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.darkMode,
    required this.onDarkModeChanged,
    super.key,
  });

  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? refresh;
  @override
  void initState() {
    super.initState();
    refresh = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    refresh?.cancel();
    super.dispose();
  }

  int page = 0;
  static const labels = ['Today', 'Tasks', 'Calendar', 'Settings'];
  static const icons = [
    Icons.space_dashboard_outlined,
    Icons.checklist_rounded,
    Icons.calendar_month_outlined,
    Icons.tune_rounded,
  ];
  @override
  Widget build(BuildContext context) {
    final data = context.watch<TaskProvider>();
    final tasks = [...data.tasks]
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final wide = MediaQuery.sizeOf(context).width >= 840;
    void select(int i) => setState(() => page = i);
    final screens = [
      _Today(
        tasks: tasks,
        open: _showTaskDetail,
        edit: _showTaskForm,
        delete: _confirmDeleteTask,
        check: _setTaskCompleted,
        showAll: () => select(1),
        create: () => _showTaskForm(),
      ),
      TaskListScreen(
        tasks: tasks,
        onTaskChanged: _setTaskCompleted,
        onEditTask: _showTaskForm,
        onOpenTask: _showTaskDetail,
        onDeleteTask: _confirmDeleteTask,
      ),
      CalendarScreen(
        tasks: tasks,
        onTaskChanged: _setTaskCompleted,
        onEditTask: _showTaskForm,
        onOpenTask: _showTaskDetail,
        onDeleteTask: _confirmDeleteTask,
      ),
      SettingsScreen(
        darkMode: widget.darkMode,
        onDarkModeChanged: widget.onDarkModeChanged,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              NavigationRail(
                extended: true,
                minExtendedWidth: 186,
                scrollable: true,
                trailing: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: FilledButton.icon(
                    onPressed: () => _showTaskForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('New task'),
                  ),
                ),
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: _Wordmark(),
                ),
                selectedIndex: page,
                onDestinationSelected: select,
                destinations: [
                  for (int i = 0; i < 4; i++)
                    NavigationRailDestination(
                      icon: Icon(icons[i]),
                      label: Text(labels[i]),
                    ),
                ],
              ),
            if (wide) const VerticalDivider(width: 1),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: page == 0 ? 1120 : 760),
                  child: Column(
                    children: [
                      if (data.errorMessage != null)
                        ListTile(
                          title: Text(data.errorMessage!),
                          trailing: TextButton(
                            onPressed: data.loadTasks,
                            child: const Text('Retry'),
                          ),
                        ),
                      Expanded(
                        child: IndexedStack(index: page, children: screens),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: wide || page == 3
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showTaskForm(),
              label: const Text('New task'),
              icon: const Icon(Icons.add),
            ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: page,
              onDestinationSelected: select,
              destinations: [
                for (int i = 0; i < 4; i++)
                  NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
              ],
            ),
    );
  }

  Future<StudyTask?> _showTaskForm([StudyTask? existingTask]) async {
    final savedTask = await Navigator.push<StudyTask>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(task: existingTask),
        fullscreenDialog: true,
      ),
    );
    if (savedTask == null || !mounted) return null;

    final provider = context.read<TaskProvider>();
    final success = existingTask == null
        ? await provider.addTask(
            title: savedTask.title,
            subjectId: savedTask.subjectId,
            description: savedTask.description,
            dueDateTime: savedTask.dueDateTime,
            priority: savedTask.priority,
            status: savedTask.status,
            category: savedTask.category,
          )
        : await provider.updateTask(savedTask);
    if (!success || !mounted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Could not save task.'),
          ),
        );
      }
      return null;
    }
    return existingTask == null
        ? provider.tasks.last
        : provider.tasks.firstWhere((t) => t.id == savedTask.id);
  }

  Future<void> _showTaskDetail(StudyTask task) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(
          task: task,
          onEdit: (currentTask) => _showTaskForm(currentTask),
          onDelete: _deleteTask,
          onCompletedChanged: _setTaskCompleted,
        ),
      ),
    );
  }

  void _deleteTask(StudyTask task) {
    context.read<TaskProvider>().deleteTask(task.id);
  }

  Future<void> _confirmDeleteTask(StudyTask task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true && mounted) _deleteTask(task);
  }

  Future<StudyTask?> _setTaskCompleted(StudyTask task, bool completed) async {
    final provider = context.read<TaskProvider>();
    final success = await provider.updateStatus(
      task.id,
      completed ? TaskStatus.done : TaskStatus.toDo,
    );
    if (!success || !mounted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Could not update task status.',
            ),
          ),
        );
      }
      return null;
    }
    return provider.tasks.firstWhere((item) => item.id == task.id);
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.layers_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 29,
      ),
      const SizedBox(width: 6),
      const Text(
        'Studify',
        style: TextStyle(
          fontSize: 22,
          letterSpacing: -1,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

class _Today extends StatelessWidget {
  const _Today({
    required this.tasks,
    required this.open,
    required this.edit,
    required this.delete,
    required this.check,
    required this.showAll,
    required this.create,
  });
  final List<StudyTask> tasks;
  final ValueChanged<StudyTask> open, edit, delete;
  final void Function(StudyTask, bool) check;
  final VoidCallback showAll, create;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = tasks
        .where((t) => DateUtils.isSameDay(t.dueDate, now))
        .toList();
    final done = today.where((t) => t.completed).length;
    final pending = tasks.where((t) => !t.completed);
    final late = pending.where((t) => t.dueDate.isBefore(now));
    final next = pending.where((t) => !t.dueDate.isBefore(now));
    final due = next.where((t) => DateUtils.isSameDay(now, t.dueDate));
    final later = next.where((t) => !DateUtils.isSameDay(now, t.dueDate));
    final sections = {'Overdue': late, 'Due today': due, 'Coming up': later};
    final agenda = <Widget>[
      Row(
        children: [
          const Expanded(
            child: Text(
              'Agenda',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -.7,
              ),
            ),
          ),
          TextButton(onPressed: showAll, child: const Text('All tasks')),
        ],
      ),
      if (pending.isEmpty)
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: c.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(
                tasks.isEmpty
                    ? Icons.auto_stories_outlined
                    : Icons.task_alt_rounded,
                size: 36,
                color: c.primary,
              ),
              const SizedBox(height: 12),
              Text(
                tasks.isEmpty
                    ? 'Plan your first study session'
                    : 'All caught up',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                tasks.isEmpty
                    ? 'Start with an assignment or exam date.'
                    : 'Your completed work is in All tasks.',
                textAlign: TextAlign.center,
              ),
              TextButton(onPressed: create, child: const Text('Add a task')),
            ],
          ),
        ),
      for (final entry in sections.entries)
        if (entry.value.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '${entry.key.toUpperCase()}   ${entry.value.length}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
                color: entry.key == 'Overdue' ? c.error : c.onSurfaceVariant,
              ),
            ),
          ),
          for (final t in entry.value.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TaskCard(
                task: t,
                onTap: () => open(t),
                onEdit: () => edit(t),
                onDelete: () => delete(t),
                onChanged: (v) => check(t, v ?? false),
              ),
            ),
          if (entry.value.length > 4)
            TextButton(
              onPressed: showAll,
              child: Text('View all ${entry.value.length} tasks in list'),
            ),
        ],
    ];
    final progress = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        border: Border.all(color: c.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily progress',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text('$done / ${today.length} done'),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: today.isEmpty ? 0 : done / today.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${context.watch<TaskProvider>().completedThisWeekCount} completed this week',
              style: TextStyle(color: c.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        final split = bounds.maxWidth > 790;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            split ? 36 : 20,
            22,
            split ? 36 : 20,
            110,
          ),
          children: [
            if (MediaQuery.sizeOf(context).width < 840)
              const Padding(
                padding: EdgeInsets.only(bottom: 22),
                child: _Wordmark(),
              ),
            Text(
              MaterialLocalizations.of(context).formatFullDate(now),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: c.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Today',
              style: TextStyle(
                fontSize: 42,
                letterSpacing: -2,
                fontWeight: FontWeight.w800,
                height: 1.12,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const FocusPanel(),
                      const SizedBox(height: 14),
                      progress,
                    ],
                  ),
                ),
                if (split) ...[
                  const SizedBox(width: 32),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: agenda,
                    ),
                  ),
                ],
              ],
            ),
            if (!split) ...[const SizedBox(height: 20), ...agenda],
          ],
        );
      },
    );
  }
}
