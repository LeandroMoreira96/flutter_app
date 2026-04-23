import 'package:app/storage/training_plan_isar.dart';
import 'package:app/ui/app_ui_settings.dart';
import 'package:app/dashboard/dashboard_page.dart';
import 'package:app/tasks/training_plan.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isar = await openTrainingPlanIsar();
  final settings = AppUiSettings();
  await settings.loadPersistedSettings();
  final trainingPlan = TrainingPlanController();
  await trainingPlan.initialize(isar);
  runApp(
    AppUiScope(
      settings: settings,
      child: TrainingPlanScope(
        controller: trainingPlan,
        child: MyApp(settings: settings),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.settings});

  final AppUiSettings settings;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Meine App',
          theme: settings.buildTheme(),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(settings.fontScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const DashboardPage(),
        );
      },
    );
  }
}
