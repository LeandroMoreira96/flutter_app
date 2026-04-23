import 'dart:async';
import 'dart:ui';

import 'package:app/ui/app_ui_settings.dart';
import 'package:app/calendar/calendar_project_page.dart';
import 'package:app/counter/counter_project_page.dart';
import 'package:app/profile/profile_page.dart';
import 'package:app/projects/projects_page.dart';
import 'package:app/dice/roll_the_dice.dart';
import 'package:app/settings/settings_page.dart';
import 'package:app/tasks/training_plan.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum _TopMenuAction { apps, profile, settings }
enum _WeekDetailAddAction { task, dayEntry, theme }

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with WidgetsBindingObserver {
  static const String _collapsedMonthMarker = '__collapsed__';
  static const String _quickAccessAppIdKey = 'dashboard.quick_access_app_id';
  int selectedBottomIndex = 0;
  String quickAccessAppId = 'calendar';
  String? expandedTasksMonthKey;
  String? expandedWeekKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadQuickAccessPreference();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(flushAllPersistenceToDisk());
    }
  }

  Future<void> flushAllPersistenceToDisk() async {
    if (!mounted) {
      return;
    }
    try {
      final settings = AppUiScope.of(context);
      final plan = TrainingPlanScope.of(context);
      await settings.flushPendingPersistence();
      await plan.flushPendingPersistence();
    } catch (_) {}
  }

  Future<void> loadQuickAccessPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final storedId = prefs.getString(_quickAccessAppIdKey);
    if (!mounted || storedId == null) {
      return;
    }
    final exists = projects.any((project) => project.id == storedId);
    if (!exists) {
      return;
    }
    setState(() => quickAccessAppId = storedId);
  }

  Future<void> persistQuickAccessPreference(String appId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_quickAccessAppIdKey, appId);
  }

  final List<ProjectListItem> projects = const [
    ProjectListItem(
      id: 'dice',
      title: 'Würfel-Spiel',
      subtitle: 'Animation + Zufallszahlen',
      icon: Icons.casino_outlined,
    ),
    ProjectListItem(
      id: 'counter',
      title: 'Counter',
      subtitle: 'Mathe-Buttons + State',
      icon: Icons.exposure_plus_1_outlined,
    ),
    ProjectListItem(
      id: 'calendar',
      title: 'Kalender',
      subtitle: 'Monate, Einträge, Suche',
      icon: Icons.calendar_month_outlined,
    ),
  ];

  ProjectListItem getProjectById(String id) {
    return projects.firstWhere(
      (project) => project.id == id,
      orElse: () => projects.first,
    );
  }

  Future<void> goToProjectById(String projectId) async {
    if (projectId == 'dice') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const RollTheDicePage()));
      return;
    }
    if (projectId == 'counter') {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const CounterProjectPage()),
      );
      return;
    }
    if (projectId == 'calendar') {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const CalendarProjectPage()),
      );
    }
  }

  void openAppsPage() {
    setState(() => selectedBottomIndex = 1);
  }

  Future<void> openProfilePage() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const ProfilePage()));
  }

  Future<void> openSettingsPage() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const SettingsPage()));
  }

  Future<void> handleTopMenuSelection(_TopMenuAction action) async {
    switch (action) {
      case _TopMenuAction.apps:
        openAppsPage();
      case _TopMenuAction.profile:
        await openProfilePage();
      case _TopMenuAction.settings:
        await openSettingsPage();
    }
  }

  Future<void> openQuickAccessApp() async {
    await goToProjectById(quickAccessAppId);
  }

  Future<void> openQuickAccessSettingsSheet() async {
    var temporarySelection = quickAccessAppId;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  const SizedBox(height: 8),
                  Text(
                    'Schnellzugriff Einstellungen',
                    style:
                        Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welche App unten rechts als Schnellzugriff angezeigt wird.',
                  ),
                  const SizedBox(height: 12),
                  ...projects.map((project) {
                    final selected = temporarySelection == project.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        onTap: () => setModalState(() {
                          temporarySelection = project.id;
                        }),
                        leading: Icon(project.icon),
                        title: Text(project.title),
                        subtitle: Text(project.subtitle),
                        trailing: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                        ),
                      ),
                    );
                  }),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        setState(() => quickAccessAppId = temporarySelection);
                        persistQuickAccessPreference(temporarySelection);
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Speichern'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String monthName(int month) {
    const names = [
      '',
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember',
    ];
    return names[month];
  }

  String taskElementTypeLabel(TaskElementType type) {
    switch (type) {
      case TaskElementType.pdf:
        return 'PDF';
      case TaskElementType.step:
        return 'Step';
      case TaskElementType.learningContent:
        return 'Lerninhalt';
      case TaskElementType.note:
        return 'Notiz';
      case TaskElementType.video:
        return 'Video';
    }
  }

  String videoSourceLabel(VideoSourceType source) {
    switch (source) {
      case VideoSourceType.carrier:
        return 'Träger Video';
      case VideoSourceType.youtube:
        return 'YouTube Video';
      case VideoSourceType.url:
        return 'Video URL';
    }
  }

  TrainingWeekday _trainingWeekdayForLocalDate(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
        return TrainingWeekday.monday;
      case DateTime.tuesday:
        return TrainingWeekday.tuesday;
      case DateTime.wednesday:
        return TrainingWeekday.wednesday;
      case DateTime.thursday:
        return TrainingWeekday.thursday;
      case DateTime.friday:
        return TrainingWeekday.friday;
      case DateTime.saturday:
        return TrainingWeekday.saturday;
      case DateTime.sunday:
        return TrainingWeekday.sunday;
      default:
        return TrainingWeekday.monday;
    }
  }

  TrainingWeekData getReferenceWeek(List<TrainingWeekData> weeks) {
    final now = DateTime.now();
    for (final week in weeks) {
      if (!now.isBefore(week.startDate) && !now.isAfter(week.endDate)) {
        return week;
      }
    }
    final pastWeeks = weeks
        .where((week) => !week.startDate.isAfter(now))
        .toList();
    if (pastWeeks.isNotEmpty) {
      return pastWeeks.last;
    }
    return weeks.first;
  }

  List<TrainingWeekData> getVisibleWeeks(TrainingPlanController plan) {
    final allWeeks = plan.buildWeeks();
    if (allWeeks.isEmpty) {
      return [];
    }
    final referenceWeek = getReferenceWeek(allWeeks);
    return allWeeks
        .where((week) => !week.startDate.isAfter(referenceWeek.startDate))
        .toList();
  }

  Future<void> openAddTaskEntryDialog(
    TrainingPlanController plan, {
    String? initialWeekKey,
    DateTime? fixedWeekStart,
  }) async {
    final weeks = getVisibleWeeks(plan);
    if (weeks.isEmpty) {
      return;
    }
    final currentWeek = weeks.firstWhere(
      (week) => week.isCurrentWeek,
      orElse: () => weeks.first,
    );
    final fixedWeekKey = fixedWeekStart == null
        ? null
        : TrainingPlanController.weekKey(fixedWeekStart);
    var selectedWeekKey =
        fixedWeekKey ??
        initialWeekKey ??
        TrainingPlanController.weekKey(currentWeek.startDate);
    var selectedWeekday = TrainingWeekday.monday;
    final titleController = TextEditingController();
    final tagsController = TextEditingController();
    final learningContentController = TextEditingController();
    final appliedController = TextEditingController();
    final learnedController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Text(
                    'Wochenaufgabe hinzufügen',
                    style:
                        Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (fixedWeekStart == null)
                    DropdownButtonFormField<String>(
                      initialValue: selectedWeekKey,
                      decoration: const InputDecoration(
                        labelText: 'Woche wählen',
                      ),
                      items: weeks.map((week) {
                        final key = TrainingPlanController.weekKey(
                          week.startDate,
                        );
                        return DropdownMenuItem(
                          value: key,
                          child: Text(
                            'Ausbildungswoche ${week.indexFromStart} | KW ${week.isoWeek} (${formatDate(week.startDate)} - ${formatDate(week.endDate)})',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => selectedWeekKey = value);
                      },
                    ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TrainingWeekday>(
                    initialValue: selectedWeekday,
                    decoration: const InputDecoration(
                      labelText: 'Tag (Mo-Fr)',
                    ),
                    items: TrainingWeekday.values.take(5).map((weekday) {
                      return DropdownMenuItem(
                        value: weekday,
                        child: Text(TrainingPlanController.weekdayLabel(weekday)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedWeekday = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Aufgabe'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: tagsController,
                    decoration: const InputDecoration(
                      labelText: 'Tags (z. B. HTML, GitHub, Teams)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: learningContentController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Lerninhalte / Themen',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: appliedController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Was angewendet wurde',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: learnedController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Was ich gelernt habe',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) {
                          return;
                        }
                        final selectedWeek = weeks.firstWhere(
                          (week) =>
                              TrainingPlanController.weekKey(week.startDate) ==
                              selectedWeekKey,
                          orElse: () => currentWeek,
                        );
                        plan.addTaskEntry(
                          weekStart: selectedWeek.startDate,
                          weekday: selectedWeekday,
                          title: title,
                          tags: tagsController.text
                              .split(RegExp(r'[,;\n]'))
                              .map((tag) => tag.trim())
                              .where((tag) => tag.isNotEmpty)
                              .toList(),
                          learningContent: learningContentController.text,
                          applied: appliedController.text,
                          learned: learnedController.text,
                        );
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Task speichern'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    tagsController.dispose();
    learningContentController.dispose();
    appliedController.dispose();
    learnedController.dispose();
  }

  Future<void> openAddWeekThemeDialog(
    TrainingPlanController plan,
    TrainingWeekData week,
  ) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thema zur Woche hinzufügen'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Thema'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () {
                plan.addThemeToWeek(
                  weekStart: week.startDate,
                  theme: controller.text,
                );
                Navigator.of(context).pop();
              },
              child: const Text('Hinzufügen'),
            ),
          ],
        );
      },
    );
    controller.dispose();
  }

  Future<void> openCurrentTaskPicker(TrainingPlanController plan) async {
    final titles = plan.getSelectableTaskTitles();
    if (titles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Füge zuerst unter Tasks mindestens eine Aufgabe hinzu.',
          ),
        ),
      );
      return;
    }

    var selected = plan.currentDailyTask ?? titles.first;
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aktuelle Tagesaufgabe',
                    style:
                        Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  ...titles.map((title) {
                    final isSelected = title == selected;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(title),
                      trailing: Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                      ),
                      onTap: () => setModalState(() => selected = title),
                    );
                  }),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        plan.setCurrentDailyTask(selected);
                        Navigator.of(context).pop();
                      },
                      child: const Text('Übernehmen'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> openWeekDetailsPage(
    TrainingWeekData week,
    TrainingPlanController plan,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WeekDetailsPage(
          weekStart: week.startDate,
          indexFromStart: week.indexFromStart,
          isoWeek: week.isoWeek,
          onAddTheme: () => openAddWeekThemeDialog(plan, week),
          onAddTask: () => openAddTaskEntryDialog(
            plan,
            fixedWeekStart: week.startDate,
          ),
          onAddElement: (taskId) => openAddTaskElementDialog(
            plan: plan,
            weekStart: week.startDate,
            taskId: taskId,
          ),
          onAddDayEntry: () => openAddDayEntryDialog(
            plan: plan,
            weekStart: week.startDate,
          ),
          onEditDayEntry: (entry) => openEditDayEntryDialog(
            plan: plan,
            weekStart: week.startDate,
            entry: entry,
          ),
          onDeleteDayEntry: (entryId) async {
            final confirmed = await confirmDelete(
              title: 'Tageseintrag löschen?',
              message: 'Dieser Tageseintrag wird dauerhaft entfernt.',
            );
            if (!confirmed) {
              return;
            }
            plan.deleteDayEntry(weekStart: week.startDate, entryId: entryId);
          },
          onEditTask: (task) => openEditTaskDialog(
            plan: plan,
            weekStart: week.startDate,
            task: task,
          ),
          onDeleteTask: (taskId) async {
            final confirmed = await confirmDelete(
              title: 'Wochenaufgabe löschen?',
              message: 'Die Aufgabe und alle Elemente werden entfernt.',
            );
            if (!confirmed) {
              return;
            }
            plan.deleteTaskEntry(weekStart: week.startDate, taskId: taskId);
          },
          onEditTaskElement: (taskId, element) => openEditTaskElementDialog(
            plan: plan,
            weekStart: week.startDate,
            taskId: taskId,
            element: element,
          ),
          onDeleteTaskElement: (taskId, elementId) async {
            final confirmed = await confirmDelete(
              title: 'Element löschen?',
              message: 'Dieses Element wird dauerhaft entfernt.',
            );
            if (!confirmed) {
              return;
            }
            plan.deleteTaskElement(
              weekStart: week.startDate,
              taskId: taskId,
              elementId: elementId,
            );
          },
        ),
      ),
    );
  }

  Future<void> openAddTaskElementDialog({
    required TrainingPlanController plan,
    required DateTime weekStart,
    required String taskId,
  }) async {
    var selectedType = TaskElementType.step;
    var selectedVideoSource = VideoSourceType.youtube;
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final videoUrlController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Text(
                    'Element zur Aufgabe hinzufügen',
                    style:
                        Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TaskElementType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Element-Typ'),
                    items: TaskElementType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(taskElementTypeLabel(type)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedType = value);
                    },
                  ),
                  if (selectedType == TaskElementType.video) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<VideoSourceType>(
                      initialValue: selectedVideoSource,
                      decoration: const InputDecoration(
                        labelText: 'Video-Quelle',
                      ),
                      items: VideoSourceType.values.map((source) {
                        return DropdownMenuItem(
                          value: source,
                          child: Text(videoSourceLabel(source)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => selectedVideoSource = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: videoUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Video-Link (optional)',
                        hintText: 'https://...',
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Titel',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentController,
                    minLines: 3,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Inhalt / Beschreibung',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (titleController.text.trim().isEmpty &&
                            contentController.text.trim().isEmpty) {
                          return;
                        }
                        plan.addTaskElement(
                          weekStart: weekStart,
                          taskId: taskId,
                          type: selectedType,
                          title: titleController.text,
                          content: contentController.text,
                          videoSource: selectedType == TaskElementType.video
                              ? selectedVideoSource
                              : null,
                          videoUrl: selectedType == TaskElementType.video
                              ? videoUrlController.text
                              : null,
                        );
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Element speichern'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    contentController.dispose();
    videoUrlController.dispose();
  }

  Future<void> openEditTaskElementDialog({
    required TrainingPlanController plan,
    required DateTime weekStart,
    required String taskId,
    required TaskElementEntry element,
  }) async {
    var selectedType = element.type;
    var selectedVideoSource = element.videoSource ?? VideoSourceType.youtube;
    final titleController = TextEditingController(text: element.title);
    final contentController = TextEditingController(text: element.content);
    final videoUrlController = TextEditingController(
      text: element.videoUrl ?? '',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Text(
                    'Element bearbeiten',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TaskElementType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Element-Typ'),
                    items: TaskElementType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(taskElementTypeLabel(type)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedType = value);
                    },
                  ),
                  if (selectedType == TaskElementType.video) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<VideoSourceType>(
                      initialValue: selectedVideoSource,
                      decoration: const InputDecoration(
                        labelText: 'Video-Quelle',
                      ),
                      items: VideoSourceType.values.map((source) {
                        return DropdownMenuItem(
                          value: source,
                          child: Text(videoSourceLabel(source)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => selectedVideoSource = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: videoUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Video-Link (optional)',
                        hintText: 'https://...',
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titel'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentController,
                    minLines: 3,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Inhalt / Beschreibung',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        plan.updateTaskElement(
                          weekStart: weekStart,
                          taskId: taskId,
                          elementId: element.id,
                          type: selectedType,
                          title: titleController.text,
                          content: contentController.text,
                          videoSource: selectedType == TaskElementType.video
                              ? selectedVideoSource
                              : null,
                          videoUrl: selectedType == TaskElementType.video
                              ? videoUrlController.text
                              : null,
                        );
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Änderungen speichern'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    contentController.dispose();
    videoUrlController.dispose();
  }

  Future<void> openAddDayEntryDialog({
    required TrainingPlanController plan,
    required DateTime weekStart,
  }) async {
    var selectedWeekday = _trainingWeekdayForLocalDate(DateTime.now());
    var selectedType = TaskElementType.learningContent;
    var selectedVideoSource = VideoSourceType.youtube;
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final learnedController = TextEditingController();
    final videoUrlController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Text(
                    'Tageseintrag hinzufügen',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TrainingWeekday>(
                    initialValue: selectedWeekday,
                    decoration: const InputDecoration(labelText: 'Tag der Woche'),
                    items: TrainingWeekday.values.map((weekday) {
                      return DropdownMenuItem(
                        value: weekday,
                        child: Text(TrainingPlanController.weekdayLabel(weekday)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedWeekday = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TaskElementType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Typ'),
                    items: const [
                      DropdownMenuItem(
                        value: TaskElementType.pdf,
                        child: Text('PDF'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.step,
                        child: Text('Step'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.learningContent,
                        child: Text('Lerninhalt'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.note,
                        child: Text('Notiz'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.video,
                        child: Text('Video'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedType = value);
                    },
                  ),
                  if (selectedType == TaskElementType.video) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<VideoSourceType>(
                      initialValue: selectedVideoSource,
                      decoration: const InputDecoration(
                        labelText: 'Video-Quelle',
                      ),
                      items: VideoSourceType.values.map((source) {
                        return DropdownMenuItem(
                          value: source,
                          child: Text(videoSourceLabel(source)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => selectedVideoSource = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: videoUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Video-Link (optional)',
                        hintText: 'https://...',
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titel'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentController,
                    minLines: 3,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Beschreibung',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: learnedController,
                    minLines: 2,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Was ich gelernt habe',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (titleController.text.trim().isEmpty &&
                            contentController.text.trim().isEmpty &&
                            learnedController.text.trim().isEmpty) {
                          return;
                        }
                        plan.addDayEntry(
                          weekStart: weekStart,
                          weekday: selectedWeekday,
                          type: selectedType,
                          title: titleController.text,
                          content: contentController.text,
                          learned: learnedController.text,
                          videoSource: selectedType == TaskElementType.video
                              ? selectedVideoSource
                              : null,
                          videoUrl: selectedType == TaskElementType.video
                              ? videoUrlController.text
                              : null,
                        );
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tageseintrag speichern'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    contentController.dispose();
    learnedController.dispose();
    videoUrlController.dispose();
  }

  Future<bool> confirmDelete({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> openEditDayEntryDialog({
    required TrainingPlanController plan,
    required DateTime weekStart,
    required TrainingDayEntry entry,
  }) async {
    var selectedWeekday = entry.weekday;
    var selectedType = entry.type;
    var selectedVideoSource = entry.videoSource ?? VideoSourceType.youtube;
    final titleController = TextEditingController(text: entry.title);
    final contentController = TextEditingController(text: entry.content);
    final learnedController = TextEditingController(text: entry.learned);
    final videoUrlController = TextEditingController(text: entry.videoUrl ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Text(
                    'Tageseintrag bearbeiten',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TrainingWeekday>(
                    initialValue: selectedWeekday,
                    decoration: const InputDecoration(labelText: 'Tag der Woche'),
                    items: TrainingWeekday.values.map((weekday) {
                      return DropdownMenuItem(
                        value: weekday,
                        child: Text(TrainingPlanController.weekdayLabel(weekday)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedWeekday = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TaskElementType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Typ'),
                    items: const [
                      DropdownMenuItem(
                        value: TaskElementType.pdf,
                        child: Text('PDF'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.step,
                        child: Text('Step'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.learningContent,
                        child: Text('Lerninhalt'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.note,
                        child: Text('Notiz'),
                      ),
                      DropdownMenuItem(
                        value: TaskElementType.video,
                        child: Text('Video'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedType = value);
                    },
                  ),
                  if (selectedType == TaskElementType.video) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<VideoSourceType>(
                      initialValue: selectedVideoSource,
                      decoration: const InputDecoration(
                        labelText: 'Video-Quelle',
                      ),
                      items: VideoSourceType.values.map((source) {
                        return DropdownMenuItem(
                          value: source,
                          child: Text(videoSourceLabel(source)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => selectedVideoSource = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: videoUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Video-Link (optional)',
                        hintText: 'https://...',
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titel'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentController,
                    minLines: 3,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Beschreibung',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: learnedController,
                    minLines: 2,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Was ich gelernt habe',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        plan.updateDayEntry(
                          weekStart: weekStart,
                          entryId: entry.id,
                          weekday: selectedWeekday,
                          type: selectedType,
                          title: titleController.text,
                          content: contentController.text,
                          learned: learnedController.text,
                          videoSource: selectedType == TaskElementType.video
                              ? selectedVideoSource
                              : null,
                          videoUrl: selectedType == TaskElementType.video
                              ? videoUrlController.text
                              : null,
                        );
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Änderungen speichern'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    contentController.dispose();
    learnedController.dispose();
    videoUrlController.dispose();
  }

  Future<void> openEditTaskDialog({
    required TrainingPlanController plan,
    required DateTime weekStart,
    required TrainingTaskEntry task,
  }) async {
    var selectedWeekday = task.weekday;
    final themes = plan.themesForWeek(weekStart);
    final initiallyLinkedThemes = plan.linkedThemesForTask(
      weekStart: weekStart,
      taskId: task.id,
    );
    final selectedLinkedThemes = <String>{...initiallyLinkedThemes};
    final titleController = TextEditingController(text: task.title);
    final tagsController = TextEditingController(text: task.tags.join(', '));
    final learningContentController = TextEditingController(
      text: task.learningContent,
    );
    final appliedController = TextEditingController(text: task.applied);
    final learnedController = TextEditingController(text: task.learned);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Text(
                    'Wochenaufgabe bearbeiten',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TrainingWeekday>(
                    initialValue: selectedWeekday,
                    decoration: const InputDecoration(labelText: 'Tag (Mo-Fr)'),
                    items: TrainingWeekday.values.take(5).map((weekday) {
                      return DropdownMenuItem(
                        value: weekday,
                        child: Text(TrainingPlanController.weekdayLabel(weekday)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() => selectedWeekday = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Aufgabe'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: tagsController,
                    decoration: const InputDecoration(labelText: 'Tags'),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Themen verknüpfen',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  if (themes.isEmpty)
                    const Text('Noch keine Themen vorhanden.')
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: themes.map((theme) {
                        final isSelected = selectedLinkedThemes.contains(theme);
                        return FilterChip(
                          selected: isSelected,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            theme,
                            style: const TextStyle(fontSize: 11),
                          ),
                          onSelected: (_) {
                            setModalState(() {
                              if (selectedLinkedThemes.contains(theme)) {
                                selectedLinkedThemes.remove(theme);
                              } else {
                                selectedLinkedThemes.add(theme);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: learningContentController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Lerninhalte'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: appliedController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Angewendet'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: learnedController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Gelernt'),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        plan.updateTaskEntry(
                          weekStart: weekStart,
                          updatedTask: task.copyWith(
                            weekday: selectedWeekday,
                            title: titleController.text.trim(),
                            tags: tagsController.text
                                .split(RegExp(r'[,;\n]'))
                                .map((tag) => tag.trim())
                                .where((tag) => tag.isNotEmpty)
                                .toList(),
                            learningContent: learningContentController.text.trim(),
                            applied: appliedController.text.trim(),
                            learned: learnedController.text.trim(),
                          ),
                        );
                        final allThemes = <String>{
                          ...initiallyLinkedThemes,
                          ...selectedLinkedThemes,
                        };
                        for (final theme in allThemes) {
                          final wasLinked = initiallyLinkedThemes.contains(theme);
                          final shouldBeLinked = selectedLinkedThemes.contains(
                            theme,
                          );
                          if (wasLinked != shouldBeLinked) {
                            plan.toggleThemeForTask(
                              weekStart: weekStart,
                              taskId: task.id,
                              theme: theme,
                            );
                          }
                        }
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Änderungen speichern'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    tagsController.dispose();
    learningContentController.dispose();
    appliedController.dispose();
    learnedController.dispose();
  }

  Future<void> onBottomNavTap(int index) async {
    setState(() => selectedBottomIndex = index);
    if (index == 3) {
      await openQuickAccessApp();
    }
  }

  Widget buildDashboardCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(12),
  }) {
    return Card(
      child: Padding(padding: padding, child: child),
    );
  }

  Widget buildTopHeader() {
    return buildDashboardCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hallo!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Verwalte deine Apps, Tasks und den Schnellzugriff direkt unten in der Navigation.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget buildCurrentWeekAndTaskCard(
    AppUiSettings settings,
    TrainingPlanController plan,
  ) {
    final weeks = getVisibleWeeks(plan);
    final currentWeek = getReferenceWeek(weeks);
    return GestureDetector(
      onDoubleTap: () => openCurrentTaskPicker(plan),
      child: buildDashboardCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  color: settings.accent.color,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Aktuelle Woche: ${currentWeek.indexFromStart} | KW ${currentWeek.isoWeek}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${formatDate(currentWeek.startDate)} - ${formatDate(currentWeek.endDate)}',
            ),
            const SizedBox(height: 10),
            const Text(
              'Aktuelle Tagesaufgabe (Doppelklick)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              plan.currentDailyTask ?? 'Noch keine Tagesaufgabe ausgewählt.',
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> buildDashboardSection(
    AppUiSettings settings,
    TrainingPlanController plan,
  ) {
    return [
      buildTopHeader(),
      const SizedBox(height: 12),
      buildCurrentWeekAndTaskCard(settings, plan),
      const SizedBox(height: 12),
      Text(
        'Projekte',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      buildProjectsGrid(),
    ];
  }

  List<Widget> buildAppsSection(AppUiSettings settings) {
    return [
      Text(
        'Alle erstellten Apps',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      ...projects.map((project) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: settings.accent.color.withValues(alpha: 0.2),
              child: Icon(project.icon, color: settings.accent.color),
            ),
            title: Text(project.title),
            subtitle: Text(project.subtitle),
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: () => goToProjectById(project.id),
          ),
        );
      }),
    ];
  }

  List<Widget> buildTasksSection(
    AppUiSettings settings,
    TrainingPlanController plan,
  ) {
    final weeks = getVisibleWeeks(plan);
    if (weeks.isEmpty) {
      return const [Text('Noch keine Wochen verfügbar.')];
    }
    final referenceWeek = getReferenceWeek(weeks);
    final currentMonthKey =
        '${referenceWeek.startDate.year}-${referenceWeek.startDate.month}';

    final monthOrder = <String>[];
    final grouped = <String, List<TrainingWeekData>>{};
    for (final week in weeks) {
      final key = '${week.startDate.year}-${week.startDate.month}';
      grouped.putIfAbsent(key, () {
        monthOrder.add(key);
        return [];
      });
      grouped[key]!.add(week);
    }

    String? expandedKey;
    if (expandedTasksMonthKey == _collapsedMonthMarker) {
      expandedKey = null;
    } else if (expandedTasksMonthKey != null &&
        grouped.containsKey(expandedTasksMonthKey)) {
      expandedKey = expandedTasksMonthKey!;
    } else {
      expandedKey = currentMonthKey;
    }

    final widgets = <Widget>[];
    for (final key in monthOrder) {
      final monthWeeks = grouped[key]!;
      final label =
          '${monthName(monthWeeks.first.startDate.month)} ${monthWeeks.first.startDate.year}';
      final isExpanded = key == expandedKey;
      widgets.add(
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            setState(() {
              expandedTasksMonthKey = isExpanded ? _collapsedMonthMarker : key;
            });
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      label,
                      style:
                          Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  if (isExpanded)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: settings.accent.color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Aktiv',
                        style: TextStyle(
                          color: settings.accent.color,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );

      if (!isExpanded) {
        continue;
      }

      for (final week in monthWeeks) {
        final weekKey = TrainingPlanController.weekKey(week.startDate);
        final weekIsExpanded = expandedWeekKey == weekKey;
        final hasTasks = week.tasks.isNotEmpty;
        final weekThemes = plan.themesForWeek(week.startDate);
        final borderColor = week.isCurrentWeek
            ? settings.accent.color
            : hasTasks
            ? const Color(0xFF43A047)
            : Theme.of(context).dividerColor;
        widgets.add(
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              openWeekDetailsPage(week, plan);
            },
            child: Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: borderColor,
                    width: week.isCurrentWeek ? 2 : 1,
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Ausbildungswoche ${week.indexFromStart} | KW ${week.isoWeek}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        IconButton(
                          tooltip: weekIsExpanded ? 'Einklappen' : 'Aufklappen',
                          onPressed: () {
                            setState(() {
                              expandedWeekKey = weekIsExpanded ? null : weekKey;
                            });
                          },
                          icon: Icon(
                            weekIsExpanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                          ),
                        ),
                        if (week.isCurrentWeek)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: settings.accent.color.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Diese Woche',
                              style: TextStyle(
                                color: settings.accent.color,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatDate(week.startDate)} - ${formatDate(week.endDate)}',
                    ),
                    const SizedBox(height: 8),
                    if (!weekIsExpanded)
                      Text(
                        hasTasks
                            ? '${week.tasks.length} Aufgaben vorhanden'
                            : 'Tippen für Wocheninhalte',
                      )
                    else ...[
                      const Text(
                        'Themen der Woche',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (weekThemes.isEmpty)
                        const Text('Noch keine Themen für diese Woche.')
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: weekThemes.map((theme) {
                            return Chip(label: Text(theme));
                          }).toList(),
                        ),
                      const SizedBox(height: 10),
                      const Text(
                        'Wochenaufgaben',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (!hasTasks)
                        const Text('Noch keine Tasks für diese Woche.')
                      else
                        ...week.tasks.map((task) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: settings.accent.color.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (task.tags.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: task.tags.map((tag) {
                                        return Chip(
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                          label: Text(tag),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Text(
                                    'Lerninhalte: ${task.learningContent.isEmpty ? '-' : task.learningContent}',
                                  ),
                                  Text(
                                    'Angewendet: ${task.applied.isEmpty ? '-' : task.applied}',
                                  ),
                                  Text(
                                    'Gelernt: ${task.learned.isEmpty ? '-' : task.learned}',
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  Widget buildProjectsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 3 : 2;
        return GridView.builder(
          itemCount: projects.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final project = projects[index];
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => goToProjectById(project.id),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(project.icon, size: 30),
                      const Spacer(),
                      Text(
                        project.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(project.subtitle),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildBottomBar(AppUiSettings settings) {
    final quickProject = getProjectById(quickAccessAppId);
    final items = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.apps_rounded, label: 'Apps'),
      (icon: Icons.checklist_rounded, label: 'Tasks'),
      (icon: quickProject.icon, label: quickProject.title),
    ];

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset + 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            decoration: BoxDecoration(
              color: settings.isDarkMode
                  ? const Color(0x6012171E)
                  : const Color(0x5CFFFFFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: settings.isDarkMode
                    ? const Color(0x2FFFFFFF)
                    : const Color(0x30FFFFFF),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x16000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = selectedBottomIndex == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onBottomNavTap(index),
                    onLongPress: index == 3
                        ? openQuickAccessSettingsSheet
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        color: isSelected
                            ? settings.accent.color.withValues(alpha: 0.18)
                            : Colors.transparent,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 19,
                            color: isSelected
                                ? settings.accent.color
                                : Theme.of(context).iconTheme.color,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? settings.accent.color
                                  : Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);
    final plan = TrainingPlanScope.of(context);

    return AnimatedBuilder(
      animation: plan,
      builder: (context, _) {
        final appBarTitle = switch (selectedBottomIndex) {
          1 => 'Apps',
          2 => 'Tasks',
          _ => 'Dashboard',
        };
        final bodyWidgets = switch (selectedBottomIndex) {
          1 => buildAppsSection(settings),
          2 => buildTasksSection(settings, plan),
          _ => buildDashboardSection(settings, plan),
        };

        return Scaffold(
          extendBody: true,
          appBar: AppBar(
            title: Text(appBarTitle),
            actions: [
              if (selectedBottomIndex == 2)
                IconButton(
                  tooltip: 'Wochenaufgabe hinzufügen',
                  onPressed: () {
                    final weeks = getVisibleWeeks(plan);
                    if (weeks.isEmpty) {
                      return;
                    }
                    openWeekDetailsPage(getReferenceWeek(weeks), plan);
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              PopupMenuButton<_TopMenuAction>(
                tooltip: 'Menü',
                onSelected: handleTopMenuSelection,
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _TopMenuAction.apps,
                    child: ListTile(
                      leading: Icon(Icons.apps_rounded),
                      title: Text('Apps'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _TopMenuAction.profile,
                    child: ListTile(
                      leading: Icon(Icons.person_outline_rounded),
                      title: Text('Profil'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem(
                    value: _TopMenuAction.settings,
                    child: ListTile(
                      leading: Icon(Icons.settings_outlined),
                      title: Text('Einstellungen'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: AppBackgroundLayer(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                children: bodyWidgets,
              ),
            ),
          ),
          bottomNavigationBar: buildBottomBar(settings),
        );
      },
    );
  }
}

class WeekDetailsPage extends StatefulWidget {
  const WeekDetailsPage({
    super.key,
    required this.weekStart,
    required this.indexFromStart,
    required this.isoWeek,
    required this.onAddTheme,
    required this.onAddTask,
    required this.onAddElement,
    required this.onAddDayEntry,
    required this.onEditDayEntry,
    required this.onDeleteDayEntry,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onEditTaskElement,
    required this.onDeleteTaskElement,
  });

  final DateTime weekStart;
  final int indexFromStart;
  final int isoWeek;
  final Future<void> Function() onAddTheme;
  final Future<void> Function() onAddTask;
  final Future<void> Function(String taskId) onAddElement;
  final Future<void> Function() onAddDayEntry;
  final Future<void> Function(TrainingDayEntry entry) onEditDayEntry;
  final Future<void> Function(String entryId) onDeleteDayEntry;
  final Future<void> Function(TrainingTaskEntry task) onEditTask;
  final Future<void> Function(String taskId) onDeleteTask;
  final Future<void> Function(String taskId, TaskElementEntry element)
  onEditTaskElement;
  final Future<void> Function(String taskId, String elementId)
  onDeleteTaskElement;

  @override
  State<WeekDetailsPage> createState() => _WeekDetailsPageState();
}

class _WeekDetailsPageState extends State<WeekDetailsPage> {
  final Set<String> selectedThemes = <String>{};
  String? expandedTaskId;

  Future<void> handleWeekAddAction(_WeekDetailAddAction action) async {
    switch (action) {
      case _WeekDetailAddAction.task:
        await widget.onAddTask();
        return;
      case _WeekDetailAddAction.dayEntry:
        await widget.onAddDayEntry();
        return;
      case _WeekDetailAddAction.theme:
        await widget.onAddTheme();
        return;
    }
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String buildHeadline({
    required TaskElementType type,
    required String title,
  }) {
    final typeLabel = switch (type) {
      TaskElementType.pdf => 'PDF',
      TaskElementType.step => 'Step',
      TaskElementType.learningContent => 'Lerninhalt',
      TaskElementType.note => 'Notiz',
      TaskElementType.video => 'Video',
    };
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return typeLabel;
    }
    if (trimmed.toLowerCase().startsWith(typeLabel.toLowerCase())) {
      return trimmed;
    }
    return '$typeLabel - $trimmed';
  }

  String videoSourceLabel(VideoSourceType source) {
    switch (source) {
      case VideoSourceType.carrier:
        return 'Träger Video';
      case VideoSourceType.youtube:
        return 'YouTube Video';
      case VideoSourceType.url:
        return 'Video URL';
    }
  }

  Future<void> openAddThemeDialogLocal(TrainingPlanController plan) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Neues Thema'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Thema'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () {
              plan.addThemeToWeek(
                weekStart: widget.weekStart,
                theme: controller.text,
              );
              Navigator.of(context).pop();
            },
            child: const Text('Hinzufügen'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> openRenameThemeDialogLocal(
    TrainingPlanController plan,
    String oldTheme,
  ) async {
    final controller = TextEditingController(text: oldTheme);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thema umbenennen'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Neuer Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () {
              final newTheme = controller.text.trim();
              if (newTheme.isEmpty) {
                return;
              }
              plan.renameThemeInWeek(
                weekStart: widget.weekStart,
                oldTheme: oldTheme,
                newTheme: newTheme,
              );
              setState(() {
                if (selectedThemes.remove(oldTheme)) {
                  selectedThemes.add(newTheme);
                }
              });
              Navigator.of(context).pop();
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> deleteThemeLocal(TrainingPlanController plan, String theme) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thema löschen?'),
        content: Text('„$theme“ wird gelöscht und von allen Aufgaben entknüpft.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    plan.deleteThemeFromWeek(weekStart: widget.weekStart, theme: theme);
    setState(() => selectedThemes.remove(theme));
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);
    final plan = TrainingPlanScope.of(context);
    final weekKey = TrainingPlanController.weekKey(widget.weekStart);

    return AnimatedBuilder(
      animation: plan,
      builder: (context, _) {
        final currentWeek = plan.buildWeeks().firstWhere(
          (week) => TrainingPlanController.weekKey(week.startDate) == weekKey,
          orElse: () => TrainingWeekData(
            startDate: widget.weekStart,
            endDate: widget.weekStart.add(const Duration(days: 6)),
            indexFromStart: widget.indexFromStart,
            isoWeek: widget.isoWeek,
            tasks: const [],
            isCurrentWeek: false,
          ),
        );
        final themes = plan.themesForWeek(widget.weekStart);
        final dayEntries = plan.dayEntriesForWeek(widget.weekStart);
        final effectiveSelectedThemes = selectedThemes
            .where((theme) => themes.contains(theme))
            .toSet();
        final tasksToShow = effectiveSelectedThemes.isEmpty
            ? currentWeek.tasks
            : currentWeek.tasks.where((task) {
                final taskThemes = plan.linkedThemesForTask(
                  weekStart: widget.weekStart,
                  taskId: task.id,
                );
                return taskThemes.any(effectiveSelectedThemes.contains);
              }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text('Woche ${currentWeek.indexFromStart}'),
            actions: [
              PopupMenuButton<_WeekDetailAddAction>(
                tooltip: 'Hinzufügen',
                icon: const Icon(Icons.add_circle_outline_rounded),
                onSelected: handleWeekAddAction,
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _WeekDetailAddAction.task,
                    child: Text('Wochenaufgabe hinzufügen'),
                  ),
                  PopupMenuItem(
                    value: _WeekDetailAddAction.dayEntry,
                    child: Text('Tageseintrag hinzufügen'),
                  ),
                  PopupMenuItem(
                    value: _WeekDetailAddAction.theme,
                    child: Text('Thema hinzufügen'),
                  ),
                ],
              ),
            ],
          ),
          body: AppBackgroundLayer(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Woche ${currentWeek.indexFromStart} | KW ${currentWeek.isoWeek}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${formatDate(currentWeek.startDate)} - ${formatDate(currentWeek.endDate)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Themen der Woche',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (themes.isEmpty)
                            const Text('Noch keine Themen hinterlegt.')
                          else
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: themes.map((theme) {
                                final isSelected = effectiveSelectedThemes
                                    .contains(theme);
                                return GestureDetector(
                                  onLongPress: () async {
                                    await showModalBottomSheet<void>(
                                      context: context,
                                      builder: (context) {
                                        return SafeArea(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              ListTile(
                                                leading: const Icon(
                                                  Icons.edit_outlined,
                                                ),
                                                title: const Text('Umbenennen'),
                                                onTap: () async {
                                                  Navigator.of(context).pop();
                                                  await openRenameThemeDialogLocal(
                                                    plan,
                                                    theme,
                                                  );
                                                },
                                              ),
                                              ListTile(
                                                leading: const Icon(
                                                  Icons.delete_outline_rounded,
                                                ),
                                                title: const Text('Löschen'),
                                                onTap: () async {
                                                  Navigator.of(context).pop();
                                                  await deleteThemeLocal(
                                                    plan,
                                                    theme,
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: FilterChip(
                                    selected: isSelected,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    side: BorderSide(
                                      color: isSelected
                                          ? settings.accent.color
                                          : Theme.of(context).dividerColor,
                                    ),
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.surface.withValues(alpha: 0.72),
                                    selectedColor: settings.accent.color.withValues(
                                      alpha: 0.18,
                                    ),
                                    label: Text(
                                      theme,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    onSelected: (_) {
                                      setState(() {
                                        if (selectedThemes.contains(theme)) {
                                          selectedThemes.remove(theme);
                                        } else {
                                          selectedThemes.add(theme);
                                        }
                                      });
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          if (themes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              effectiveSelectedThemes.isEmpty
                                  ? 'Tippe ein Thema an, um zugehörige Aufgaben zu filtern.'
                                  : 'Filter aktiv: ${effectiveSelectedThemes.join(', ')}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _WeekDayEntriesCard(
                    entries: dayEntries,
                    onAddDayEntry: widget.onAddDayEntry,
                    onEditDayEntry: widget.onEditDayEntry,
                    onDeleteDayEntry: widget.onDeleteDayEntry,
                    buildHeadline: buildHeadline,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Wochenaufgaben',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          if (tasksToShow.isEmpty)
                            const Text('Noch keine Wochenaufgaben hinterlegt.')
                          else
                            ...tasksToShow.map((task) {
                              final subtitle = TrainingPlanController.weekdayLabel(
                                task.weekday,
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  color: settings.accent.color.withValues(
                                    alpha: 0.06,
                                  ),
                                  child: ExpansionTile(
                                    key: ValueKey(
                                      'task_${task.id}_${expandedTaskId == task.id}',
                                    ),
                                    initiallyExpanded: expandedTaskId == task.id,
                                    onExpansionChanged: (isExpanded) {
                                      setState(() {
                                        if (isExpanded) {
                                          expandedTaskId = task.id;
                                        } else if (expandedTaskId == task.id) {
                                          expandedTaskId = null;
                                        }
                                      });
                                    },
                                    tilePadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    childrenPadding: const EdgeInsets.fromLTRB(
                                      12,
                                      0,
                                      12,
                                      12,
                                    ),
                                    title: Text(
                                      task.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(subtitle),
                                    trailing: PopupMenuButton<String>(
                                      tooltip: 'Aktionen',
                                      onSelected: (value) async {
                                        if (value == 'add_element') {
                                          await widget.onAddElement(task.id);
                                          return;
                                        }
                                        if (value == 'edit') {
                                          await widget.onEditTask(task);
                                          return;
                                        }
                                        if (value == 'delete') {
                                          await widget.onDeleteTask(task.id);
                                        }
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: 'add_element',
                                          child: Text('Element hinzufügen'),
                                        ),
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Bearbeiten'),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Löschen'),
                                        ),
                                      ],
                                    ),
                                    children: [
                                      const Text(
                                        'Tags',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      if (task.tags.isEmpty)
                                        const Text('-')
                                      else
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: task.tags.map((tag) {
                                            return Chip(
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              label: Text(
                                                tag,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Lerninhalte: ${task.learningContent.isEmpty ? '-' : task.learningContent}',
                                      ),
                                      Text(
                                        'Angewendet: ${task.applied.isEmpty ? '-' : task.applied}',
                                      ),
                                      Text(
                                        'Gelernt: ${task.learned.isEmpty ? '-' : task.learned}',
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Elemente / Steps',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      if (task.elements.isEmpty)
                                        const Text('Keine Elemente vorhanden.')
                                      else
                                        ...task.elements.map((element) {
                                          return Container(
                                            margin: const EdgeInsets.only(
                                              bottom: 6,
                                            ),
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: settings.accent.color
                                                  .withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        buildHeadline(
                                                          type: element.type,
                                                          title: element.title,
                                                        ),
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                    PopupMenuButton<String>(
                                                      onSelected: (value) async {
                                                        if (value == 'edit') {
                                                          await widget.onEditTaskElement(
                                                            task.id,
                                                            element,
                                                          );
                                                          return;
                                                        }
                                                        if (value ==
                                                            'delete') {
                                                          await widget.onDeleteTaskElement(
                                                            task.id,
                                                            element.id,
                                                          );
                                                        }
                                                      },
                                                      itemBuilder: (context) =>
                                                          const [
                                                            PopupMenuItem(
                                                              value: 'edit',
                                                              child: Text(
                                                                'Bearbeiten',
                                                              ),
                                                            ),
                                                            PopupMenuItem(
                                                              value: 'delete',
                                                              child: Text(
                                                                'Löschen',
                                                              ),
                                                            ),
                                                          ],
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 3),
                                                if (element.type ==
                                                        TaskElementType.video &&
                                                    element.videoSource != null)
                                                  Text(
                                                    'Quelle: ${videoSourceLabel(element.videoSource!)}',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                if (element.type ==
                                                        TaskElementType.video &&
                                                    (element.videoUrl ?? '')
                                                        .trim()
                                                        .isNotEmpty)
                                                  Text(
                                                    'Link: ${element.videoUrl}',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                Text(
                                                  element.content.isEmpty
                                                      ? '-'
                                                      : element.content,
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                    ],
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeekDayEntriesCard extends StatelessWidget {
  const _WeekDayEntriesCard({
    required this.entries,
    required this.onAddDayEntry,
    required this.onEditDayEntry,
    required this.onDeleteDayEntry,
    required this.buildHeadline,
  });

  final List<TrainingDayEntry> entries;
  final Future<void> Function() onAddDayEntry;
  final Future<void> Function(TrainingDayEntry entry) onEditDayEntry;
  final Future<void> Function(String entryId) onDeleteDayEntry;
  final String Function({
    required TaskElementType type,
    required String title,
  })
  buildHeadline;

  String buildVideoSourceLabel(VideoSourceType source) {
    switch (source) {
      case VideoSourceType.carrier:
        return 'Träger Video';
      case VideoSourceType.youtube:
        return 'YouTube Video';
      case VideoSourceType.url:
        return 'Video URL';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tagesdokumentation',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: onAddDayEntry,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tageseintrag'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: const Text('Montag bis Freitag'),
              subtitle: Text('${entries.length} Einträge'),
              children: [
            ...TrainingWeekday.values.take(5).map((weekday) {
              final dayEntries = entries
                  .where((entry) => entry.weekday == weekday)
                  .toList();
              final dayLabel = TrainingPlanController.weekdayLabel(weekday);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  collapsedShape: const Border(),
                  shape: const Border(),
                  title: Text(
                    dayLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${dayEntries.length} Einträge'),
                  children: [
                    if (dayEntries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: Text(
                          'Keine Einträge.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      )
                    else
                      ...dayEntries.map((entry) {
                        return Container(
                          margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: settings.accent.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      buildHeadline(
                                        type: entry.type,
                                        title: entry.title,
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'edit') {
                                        await onEditDayEntry(entry);
                                        return;
                                      }
                                      if (value == 'delete') {
                                        await onDeleteDayEntry(entry.id);
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Bearbeiten'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Löschen'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Beschreibung: ${entry.content.isEmpty ? '-' : entry.content}',
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Gelernt: ${entry.learned.isEmpty ? '-' : entry.learned}',
                              ),
                              if (entry.type == TaskElementType.video &&
                                  entry.videoSource != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Quelle: ${buildVideoSourceLabel(entry.videoSource!)}',
                                ),
                                if ((entry.videoUrl ?? '').trim().isNotEmpty)
                                  Text('Link: ${entry.videoUrl!.trim()}'),
                              ],
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              );
            }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
