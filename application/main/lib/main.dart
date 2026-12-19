import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/subject_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/subject_repository.dart';
import 'repositories/task_repository.dart';
import 'screens/dashboard_screen.dart';
import 'services/hive_service.dart';
import 'services/subject_service.dart';
import 'services/task_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final hive = HiveService();
  await hive.initialize();
  final taskRepository = TaskRepository(TaskService(hive));
  final taskProvider = TaskProvider(taskRepository);
  final subjectProvider = SubjectProvider(
    SubjectRepository(SubjectService(hive), TaskService(hive)),
    onSubjectsChanged: taskProvider.loadTasks,
  );
  final themeProvider = ThemeProvider(hive);
  await Future.wait([
    taskProvider.loadTasks(),
    subjectProvider.loadSubjects(),
    themeProvider.load(),
  ]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: taskProvider),
        ChangeNotifierProvider.value(value: subjectProvider),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const StudifyApp(),
    ),
  );
}

class StudifyApp extends StatelessWidget {
  const StudifyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Studify',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: theme.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 350),
      home: DashboardScreen(
        darkMode: theme.isDark,
        onDarkModeChanged: theme.setDarkMode,
      ),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final night = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff16634d),
          brightness: brightness,
        ).copyWith(
          primary: night ? const Color(0xffbdee89) : const Color(0xff125442),
          onPrimary: night ? const Color(0xff102a22) : Colors.white,
          surface: night ? const Color(0xff101c1a) : const Color(0xfff7f8f3),
          surfaceContainerLow: night ? const Color(0xff192926) : Colors.white,
          outlineVariant: night
              ? const Color(0xff354844)
              : const Color(0xffdce3dc),
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        centerTitle: false,
        elevation: 0,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        height: 72,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
      ),
    );
  }
}
