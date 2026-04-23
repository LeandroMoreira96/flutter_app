import 'package:app/ui/app_ui_settings.dart';
import 'package:flutter/material.dart';

class WeekLearningEntry {
  const WeekLearningEntry({
    required this.weekLabel,
    required this.module,
    required this.tasks,
    required this.explanation,
  });

  final String weekLabel;
  final String module;
  final String tasks;
  final String explanation;
}

class WeeksPage extends StatefulWidget {
  const WeeksPage({super.key});

  @override
  State<WeeksPage> createState() => _WeeksPageState();
}

class _WeeksPageState extends State<WeeksPage> {
  final List<WeekLearningEntry> weekEntries = [
    const WeekLearningEntry(
      weekLabel: 'Woche 1',
      module: 'Flutter Grundlagen',
      tasks: 'Widgets, Layouts, Navigation',
      explanation:
          'Erste App-Struktur aufgebaut, Material UI kennengelernt und erste Screens verbunden.',
    ),
  ];

  Future<void> openAddWeekDialog() async {
    final weekController = TextEditingController();
    final moduleController = TextEditingController();
    final tasksController = TextEditingController();
    final explanationController = TextEditingController();

    final result = await showModalBottomSheet<WeekLearningEntry>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 14,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Neue Woche hinzufügen',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: weekController,
                decoration: const InputDecoration(
                  labelText: 'Woche (z. B. Woche 9)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: moduleController,
                decoration: const InputDecoration(labelText: 'Lernmodul'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tasksController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Aufgaben'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: explanationController,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Erklärungen / Notizen',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    if (weekController.text.trim().isEmpty ||
                        moduleController.text.trim().isEmpty) {
                      return;
                    }
                    Navigator.of(context).pop(
                      WeekLearningEntry(
                        weekLabel: weekController.text.trim(),
                        module: moduleController.text.trim(),
                        tasks: tasksController.text.trim(),
                        explanation: explanationController.text.trim(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Woche speichern'),
                ),
              ),
            ],
          ),
        );
      },
    );

    weekController.dispose();
    moduleController.dispose();
    tasksController.dispose();
    explanationController.dispose();

    if (result == null) {
      return;
    }

    setState(() {
      weekEntries.insert(0, result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wochen'),
        actions: [
          IconButton(
            tooltip: 'Woche hinzufügen',
            onPressed: openAddWeekDialog,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: AppBackgroundLayer(
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: weekEntries.length,
            itemBuilder: (context, index) {
              final entry = weekEntries[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: settings.accent.color.withValues(
                                alpha: 0.18,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              entry.weekLabel,
                              style: TextStyle(
                                color: settings.accent.color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.school_outlined),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        entry.module,
                        style:
                            Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Aufgaben',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.tasks.isEmpty ? 'Keine Angaben.' : entry.tasks,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Erklärungen',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.explanation.isEmpty
                            ? 'Keine Angaben.'
                            : entry.explanation,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
