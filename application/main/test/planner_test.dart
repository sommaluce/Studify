import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:main/main.dart';
import 'package:main/providers/task_provider.dart';
import 'package:main/providers/theme_provider.dart';
import 'package:main/providers/subject_provider.dart';
import 'package:main/repositories/task_repository.dart';
import 'package:main/repositories/subject_repository.dart';
import 'package:main/services/hive_service.dart';
import 'package:main/services/subject_service.dart';
import 'package:main/services/task_service.dart';
import 'package:main/models/study_task.dart';

class DemoTasks extends TaskProvider {
  DemoTasks(super.repository);
  @override
  List<StudyTask> get tasks => [
    StudyTask(
      id: '1',
      title: 'Review graph algorithms',
      category: 'Exam',
      dueDate: DateTime.now().add(const Duration(hours: 1)),
      description: 'Binary heaps',
    ),
    StudyTask(
      id: '2',
      title: 'Read chapter four',
      category: 'Reading',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      priority: TaskPriority.low,
    ),
  ];
}

Widget planner() {
  final hive = HiveService();
  final service = TaskService(hive);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<TaskProvider>(
        create: (_) => DemoTasks(TaskRepository(service)),
      ),
      ChangeNotifierProvider(
        create: (_) =>
            SubjectProvider(SubjectRepository(SubjectService(hive), service)),
      ),
      ChangeNotifierProvider(create: (_) => ThemeProvider(hive)),
    ],
    child: const StudifyApp(),
  );
}

void main() {
  for (final width in [375.0, 1200.0]) {
    testWidgets('Agenda, search and focus navigation at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(planner());
      await tester.pumpAndSettle();
      expect(find.text('Start focus'), findsOneWidget);
      await tester.tap(find.text('Start focus'));
      await tester.pump();
      expect(find.text('Pause'), findsOneWidget);
      await tester.tap(find.text('Tasks').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'heaps');
      await tester.pumpAndSettle();
      expect(find.text('Review graph algorithms'), findsOneWidget);
      expect(find.text('Read chapter four'), findsNothing);
      await tester.tap(find.text('Calendar').last);
      await tester.pumpAndSettle();
      expect(find.text('Jump to today'), findsOneWidget);
      await tester.tap(find.text('Today').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();
      expect(find.text('Pause'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }
}
