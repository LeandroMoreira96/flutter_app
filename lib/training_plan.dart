import 'dart:async';
import 'dart:convert';

import 'package:app/storage/training_plan_isar.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TaskElementType { pdf, step, learningContent, note, video }

enum VideoSourceType { carrier, youtube, url }

enum TrainingWeekday {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday,
}

class TrainingDayEntry {
  const TrainingDayEntry({
    required this.id,
    required this.weekday,
    required this.type,
    required this.title,
    required this.content,
    this.learned = '',
    this.videoSource,
    this.videoUrl,
  });

  final String id;
  final TrainingWeekday weekday;
  final TaskElementType type;
  final String title;
  final String content;
  final String learned;
  final VideoSourceType? videoSource;
  final String? videoUrl;
}

class TaskElementEntry {
  const TaskElementEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    this.videoSource,
    this.videoUrl,
  });

  final String id;
  final TaskElementType type;
  final String title;
  final String content;
  final VideoSourceType? videoSource;
  final String? videoUrl;
}

class TrainingTaskEntry {
  const TrainingTaskEntry({
    required this.id,
    required this.weekday,
    required this.title,
    required this.tags,
    required this.learningContent,
    required this.applied,
    required this.learned,
    this.elements = const [],
  });

  final String id;
  final TrainingWeekday weekday;
  final String title;
  final List<String> tags;
  final String learningContent;
  final String applied;
  final String learned;
  final List<TaskElementEntry> elements;

  TrainingTaskEntry copyWith({
    String? id,
    TrainingWeekday? weekday,
    String? title,
    List<String>? tags,
    String? learningContent,
    String? applied,
    String? learned,
    List<TaskElementEntry>? elements,
  }) {
    return TrainingTaskEntry(
      id: id ?? this.id,
      weekday: weekday ?? this.weekday,
      title: title ?? this.title,
      tags: tags ?? this.tags,
      learningContent: learningContent ?? this.learningContent,
      applied: applied ?? this.applied,
      learned: learned ?? this.learned,
      elements: elements ?? this.elements,
    );
  }
}

class TrainingWeekData {
  const TrainingWeekData({
    required this.startDate,
    required this.endDate,
    required this.indexFromStart,
    required this.isoWeek,
    required this.tasks,
    required this.isCurrentWeek,
  });

  final DateTime startDate;
  final DateTime endDate;
  final int indexFromStart;
  final int isoWeek;
  final List<TrainingTaskEntry> tasks;
  final bool isCurrentWeek;
}

class TrainingPlanController extends ChangeNotifier {
  static const String _legacyPrefsStorageKey = 'training_plan.v1';
  Isar? _isar;
  DateTime _trainingStartDate = DateTime(2026, 2, 9);
  int _durationMonths = 24;
  String? _currentDailyTask;
  final Map<String, List<TrainingTaskEntry>> _tasksByWeekStart = {};
  final Map<String, List<String>> _themesByWeekStart = {};
  final Map<String, List<TrainingDayEntry>> _dayEntriesByWeekStart = {};
  final Map<String, Map<String, Set<String>>> _taskThemeLinksByWeekStart = {};

  TrainingPlanController();

  Future<void> _persistInFlight = Future.value();

  Future<void> initialize(Isar isar) async {
    _isar = isar;
    final fromIsar = await readTrainingPlanJson(isar);
    if (fromIsar != null && fromIsar.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(fromIsar);
        if (decoded is Map) {
          final map = Map<dynamic, dynamic>.from(decoded);
          final data = map.map(
            (k, v) => MapEntry<String, dynamic>(k.toString(), v),
          );
          _loadFromJson(data);
          notifyListeners();
          return;
        }
      } catch (_) {}
    }
    if (await _tryMigrateFromSharedPreferences()) {
      notifyListeners();
      await _persistData();
      return;
    }
    _clearInMemoryData();
    _seedWeekOneContent();
    notifyListeners();
    await _persistData();
  }

  Future<bool> _tryMigrateFromSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_legacyPrefsStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return false;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return false;
      }
      final map = Map<dynamic, dynamic>.from(decoded);
      final data = map.map(
        (k, v) => MapEntry<String, dynamic>(k.toString(), v),
      );
      _loadFromJson(data);
      await prefs.remove(_legacyPrefsStorageKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  void _clearInMemoryData() {
    _tasksByWeekStart.clear();
    _themesByWeekStart.clear();
    _dayEntriesByWeekStart.clear();
    _taskThemeLinksByWeekStart.clear();
  }

  Future<void> flushPendingPersistence() => _persistInFlight;

  DateTime get trainingStartDate => _trainingStartDate;
  int get durationMonths => _durationMonths;
  String? get currentDailyTask => _currentDailyTask;

  DateTime get firstLearningWeekStart {
    return DateTime(
      _trainingStartDate.year,
      _trainingStartDate.month,
      _trainingStartDate.day,
    );
  }

  DateTime get planEndDate {
    return DateTime(
      _trainingStartDate.year,
      _trainingStartDate.month + _durationMonths,
      _trainingStartDate.day,
    );
  }

  bool setTrainingStartDate(DateTime date) {
    if (date.weekday != DateTime.monday) {
      return false;
    }
    _trainingStartDate = DateTime(date.year, date.month, date.day);
    _notifyAndPersist();
    return true;
  }

  void setDurationMonths(int months) {
    _durationMonths = months.clamp(1, 60);
    _notifyAndPersist();
  }

  void setCurrentDailyTask(String task) {
    _currentDailyTask = task;
    _notifyAndPersist();
  }

  void addTaskEntry({
    required DateTime weekStart,
    required TrainingWeekday weekday,
    required String title,
    required List<String> tags,
    required String learningContent,
    required String applied,
    required String learned,
  }) {
    final key = weekKey(weekStart);
    final list = _tasksByWeekStart.putIfAbsent(key, () => []);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    list.add(
      TrainingTaskEntry(
        id: id,
        weekday: weekday,
        title: title.trim(),
        tags: tags
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList(),
        learningContent: learningContent.trim(),
        applied: applied.trim(),
        learned: learned.trim(),
        elements: [
          if (learningContent.trim().isNotEmpty)
            TaskElementEntry(
              id: '$id-learning',
              type: TaskElementType.learningContent,
              title: 'Lerninhalte',
              content: learningContent.trim(),
            ),
          if (applied.trim().isNotEmpty)
            TaskElementEntry(
              id: '$id-applied',
              type: TaskElementType.step,
              title: 'Angewendet',
              content: applied.trim(),
            ),
          if (learned.trim().isNotEmpty)
            TaskElementEntry(
              id: '$id-learned',
              type: TaskElementType.note,
              title: 'Gelernt',
              content: learned.trim(),
            ),
        ],
      ),
    );
    _notifyAndPersist();
  }

  void addTaskElement({
    required DateTime weekStart,
    required String taskId,
    required TaskElementType type,
    required String title,
    required String content,
    VideoSourceType? videoSource,
    String? videoUrl,
  }) {
    final key = weekKey(weekStart);
    final existingTasks = _tasksByWeekStart[key];
    if (existingTasks == null) {
      return;
    }
    final element = TaskElementEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      title: title.trim(),
      content: content.trim(),
      videoSource: videoSource,
      videoUrl: videoUrl?.trim().isEmpty == true ? null : videoUrl?.trim(),
    );
    _tasksByWeekStart[key] = existingTasks.map((task) {
      if (task.id != taskId) {
        return task;
      }
      return task.copyWith(
        elements: [...task.elements, element],
      );
    }).toList();
    _notifyAndPersist();
  }

  void updateTaskElement({
    required DateTime weekStart,
    required String taskId,
    required String elementId,
    required TaskElementType type,
    required String title,
    required String content,
    VideoSourceType? videoSource,
    String? videoUrl,
  }) {
    final key = weekKey(weekStart);
    final existingTasks = _tasksByWeekStart[key];
    if (existingTasks == null) {
      return;
    }
    _tasksByWeekStart[key] = existingTasks.map((task) {
      if (task.id != taskId) {
        return task;
      }
      final updatedElements = task.elements.map((element) {
        if (element.id != elementId) {
          return element;
        }
        return TaskElementEntry(
          id: element.id,
          type: type,
          title: title.trim(),
          content: content.trim(),
          videoSource: videoSource,
          videoUrl: videoUrl?.trim().isEmpty == true ? null : videoUrl?.trim(),
        );
      }).toList();
      return task.copyWith(elements: updatedElements);
    }).toList();
    _notifyAndPersist();
  }

  void deleteTaskElement({
    required DateTime weekStart,
    required String taskId,
    required String elementId,
  }) {
    final key = weekKey(weekStart);
    final existingTasks = _tasksByWeekStart[key];
    if (existingTasks == null) {
      return;
    }
    _tasksByWeekStart[key] = existingTasks.map((task) {
      if (task.id != taskId) {
        return task;
      }
      return task.copyWith(
        elements: task.elements
            .where((element) => element.id != elementId)
            .toList(),
      );
    }).toList();
    _notifyAndPersist();
  }

  List<String> themesForWeek(DateTime weekStart) {
    final key = weekKey(weekStart);
    return List<String>.from(_themesByWeekStart[key] ?? const <String>[]);
  }

  void addThemeToWeek({
    required DateTime weekStart,
    required String theme,
  }) {
    final trimmed = theme.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final key = weekKey(weekStart);
    final list = _themesByWeekStart.putIfAbsent(key, () => []);
    list.add(trimmed);
    _notifyAndPersist();
  }

  void renameThemeInWeek({
    required DateTime weekStart,
    required String oldTheme,
    required String newTheme,
  }) {
    final oldTrimmed = oldTheme.trim();
    final newTrimmed = newTheme.trim();
    if (oldTrimmed.isEmpty || newTrimmed.isEmpty) {
      return;
    }
    final key = weekKey(weekStart);
    final list = _themesByWeekStart[key];
    if (list == null || list.isEmpty) {
      return;
    }
    final index = list.indexOf(oldTrimmed);
    if (index == -1) {
      return;
    }
    if (list.contains(newTrimmed) && newTrimmed != oldTrimmed) {
      return;
    }
    list[index] = newTrimmed;

    final taskMap = _taskThemeLinksByWeekStart[key];
    if (taskMap != null) {
      for (final entry in taskMap.entries) {
        if (entry.value.remove(oldTrimmed)) {
          entry.value.add(newTrimmed);
        }
      }
    }
    _notifyAndPersist();
  }

  void deleteThemeFromWeek({
    required DateTime weekStart,
    required String theme,
  }) {
    final trimmed = theme.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final key = weekKey(weekStart);
    final list = _themesByWeekStart[key];
    if (list == null || list.isEmpty) {
      return;
    }
    list.removeWhere((item) => item == trimmed);

    final taskMap = _taskThemeLinksByWeekStart[key];
    if (taskMap != null) {
      for (final entry in taskMap.entries) {
        entry.value.remove(trimmed);
      }
    }
    _notifyAndPersist();
  }

  Set<String> linkedThemesForTask({
    required DateTime weekStart,
    required String taskId,
  }) {
    final key = weekKey(weekStart);
    final taskMap = _taskThemeLinksByWeekStart[key];
    if (taskMap == null) {
      return <String>{};
    }
    return Set<String>.from(taskMap[taskId] ?? <String>{});
  }

  void toggleThemeForTask({
    required DateTime weekStart,
    required String taskId,
    required String theme,
  }) {
    final trimmedTheme = theme.trim();
    if (trimmedTheme.isEmpty) {
      return;
    }
    final key = weekKey(weekStart);
    final taskMap = _taskThemeLinksByWeekStart.putIfAbsent(key, () => {});
    final themeSet = taskMap.putIfAbsent(taskId, () => <String>{});
    if (themeSet.contains(trimmedTheme)) {
      themeSet.remove(trimmedTheme);
    } else {
      themeSet.add(trimmedTheme);
    }
    _notifyAndPersist();
  }

  List<TrainingDayEntry> dayEntriesForWeek(DateTime weekStart) {
    final key = weekKey(weekStart);
    return List<TrainingDayEntry>.from(_dayEntriesByWeekStart[key] ?? const []);
  }

  void addDayEntry({
    required DateTime weekStart,
    required TrainingWeekday weekday,
    required TaskElementType type,
    required String title,
    required String content,
    String learned = '',
    VideoSourceType? videoSource,
    String? videoUrl,
  }) {
    final key = weekKey(weekStart);
    final list = _dayEntriesByWeekStart.putIfAbsent(key, () => []);
    list.add(
      TrainingDayEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        weekday: weekday,
        type: type,
        title: title.trim(),
        content: content.trim(),
        learned: learned.trim(),
        videoSource: type == TaskElementType.video ? videoSource : null,
        videoUrl: type == TaskElementType.video ? videoUrl?.trim() : null,
      ),
    );
    _notifyAndPersist();
  }

  void updateDayEntry({
    required DateTime weekStart,
    required String entryId,
    required TrainingWeekday weekday,
    required TaskElementType type,
    required String title,
    required String content,
    String learned = '',
    VideoSourceType? videoSource,
    String? videoUrl,
  }) {
    final key = weekKey(weekStart);
    final existing = _dayEntriesByWeekStart[key];
    if (existing == null) {
      return;
    }
    _dayEntriesByWeekStart[key] = existing.map((entry) {
      if (entry.id != entryId) {
        return entry;
      }
      return TrainingDayEntry(
        id: entry.id,
        weekday: weekday,
        type: type,
        title: title.trim(),
        content: content.trim(),
        learned: learned.trim(),
        videoSource: type == TaskElementType.video ? videoSource : null,
        videoUrl: type == TaskElementType.video ? videoUrl?.trim() : null,
      );
    }).toList();
    _notifyAndPersist();
  }

  void deleteDayEntry({
    required DateTime weekStart,
    required String entryId,
  }) {
    final key = weekKey(weekStart);
    final existing = _dayEntriesByWeekStart[key];
    if (existing == null) {
      return;
    }
    _dayEntriesByWeekStart[key] = existing
        .where((entry) => entry.id != entryId)
        .toList();
    _notifyAndPersist();
  }

  void updateTaskEntry({
    required DateTime weekStart,
    required TrainingTaskEntry updatedTask,
  }) {
    final key = weekKey(weekStart);
    final existingTasks = _tasksByWeekStart[key];
    if (existingTasks == null) {
      return;
    }
    _tasksByWeekStart[key] = existingTasks.map((task) {
      if (task.id != updatedTask.id) {
        return task;
      }
      return updatedTask;
    }).toList();
    _notifyAndPersist();
  }

  void deleteTaskEntry({
    required DateTime weekStart,
    required String taskId,
  }) {
    final key = weekKey(weekStart);
    final existingTasks = _tasksByWeekStart[key];
    if (existingTasks == null) {
      return;
    }
    _tasksByWeekStart[key] = existingTasks
        .where((task) => task.id != taskId)
        .toList();
    _taskThemeLinksByWeekStart[key]?.remove(taskId);
    _notifyAndPersist();
  }

  void _notifyAndPersist() {
    notifyListeners();
    _persistInFlight = _persistInFlight.then((_) {
      return _persistData();
    }).catchError((Object e) {});
  }

  Future<void> _persistData() async {
    if (_isar == null) {
      return;
    }
    await writeTrainingPlanJson(_isar!, jsonEncode(_toJson()));
  }

  Map<String, dynamic> _toJson() {
    return {
      'trainingStartDate': _trainingStartDate.toIso8601String(),
      'durationMonths': _durationMonths,
      'currentDailyTask': _currentDailyTask,
      'tasksByWeekStart': _tasksByWeekStart.map(
        (weekKey, tasks) => MapEntry(
          weekKey,
          tasks
              .map(
                (task) => {
                  'id': task.id,
                  'weekday': task.weekday.name,
                  'title': task.title,
                  'tags': task.tags,
                  'learningContent': task.learningContent,
                  'applied': task.applied,
                  'learned': task.learned,
                  'elements': task.elements
                      .map(
                        (element) => {
                          'id': element.id,
                          'type': element.type.name,
                          'title': element.title,
                          'content': element.content,
                          'videoSource': element.videoSource?.name,
                          'videoUrl': element.videoUrl,
                        },
                      )
                      .toList(),
                },
              )
              .toList(),
        ),
      ),
      'themesByWeekStart': _themesByWeekStart,
      'dayEntriesByWeekStart': _dayEntriesByWeekStart.map(
        (weekKey, entries) => MapEntry(
          weekKey,
          entries
              .map(
                (entry) => {
                  'id': entry.id,
                  'weekday': entry.weekday.name,
                  'type': entry.type.name,
                  'title': entry.title,
                  'content': entry.content,
                  'learned': entry.learned,
                  'videoSource': entry.videoSource?.name,
                  'videoUrl': entry.videoUrl,
                },
              )
              .toList(),
        ),
      ),
      'taskThemeLinksByWeekStart': _taskThemeLinksByWeekStart.map(
        (weekKey, taskThemeMap) => MapEntry(
          weekKey,
          taskThemeMap.map(
            (taskId, themeSet) => MapEntry(taskId, themeSet.toList()),
          ),
        ),
      ),
    };
  }

  void _loadFromJson(Map<String, dynamic> data) {
    _trainingStartDate = DateTime.tryParse(
          data['trainingStartDate']?.toString() ?? '',
        ) ??
        _trainingStartDate;
    _durationMonths =
        (data['durationMonths'] as num?)?.toInt().clamp(1, 60) ??
        _durationMonths;
    _currentDailyTask = data['currentDailyTask']?.toString();

    _tasksByWeekStart.clear();
    final rawTasksByWeek = data['tasksByWeekStart'];
    if (rawTasksByWeek is Map) {
      rawTasksByWeek.forEach((weekKey, rawTasks) {
        final tasks = <TrainingTaskEntry>[];
        if (rawTasks is List) {
          for (final rawTask in rawTasks) {
            if (rawTask is! Map) {
              continue;
            }
            final rawElements = rawTask['elements'];
            final elements = <TaskElementEntry>[];
            if (rawElements is List) {
              for (final rawElement in rawElements) {
                if (rawElement is! Map) {
                  continue;
                }
                elements.add(
                  TaskElementEntry(
                    id: rawElement['id']?.toString() ?? '',
                    type: _taskElementTypeFromString(
                      rawElement['type']?.toString(),
                    ),
                    title: rawElement['title']?.toString() ?? '',
                    content: rawElement['content']?.toString() ?? '',
                    videoSource: _videoSourceFromString(
                      rawElement['videoSource']?.toString(),
                    ),
                    videoUrl: rawElement['videoUrl']?.toString(),
                  ),
                );
              }
            }

            tasks.add(
              TrainingTaskEntry(
                id: rawTask['id']?.toString() ?? '',
                weekday: _weekdayFromString(rawTask['weekday']?.toString()),
                title: rawTask['title']?.toString() ?? '',
                tags: (rawTask['tags'] as List?)
                        ?.map((tag) => tag.toString())
                        .toList() ??
                    const [],
                learningContent: rawTask['learningContent']?.toString() ?? '',
                applied: rawTask['applied']?.toString() ?? '',
                learned: rawTask['learned']?.toString() ?? '',
                elements: elements,
              ),
            );
          }
        }
        _tasksByWeekStart[weekKey.toString()] = tasks;
      });
    }

    _themesByWeekStart.clear();
    final rawThemesByWeek = data['themesByWeekStart'];
    if (rawThemesByWeek is Map) {
      rawThemesByWeek.forEach((weekKey, rawThemes) {
        _themesByWeekStart[weekKey.toString()] =
            (rawThemes as List?)?.map((theme) => theme.toString()).toList() ??
            <String>[];
      });
    }

    _dayEntriesByWeekStart.clear();
    final rawDayEntriesByWeek = data['dayEntriesByWeekStart'];
    if (rawDayEntriesByWeek is Map) {
      rawDayEntriesByWeek.forEach((weekKey, rawEntries) {
        final entries = <TrainingDayEntry>[];
        if (rawEntries is List) {
          for (final rawEntry in rawEntries) {
            if (rawEntry is! Map) {
              continue;
            }
            entries.add(
              TrainingDayEntry(
                id: rawEntry['id']?.toString() ?? '',
                weekday: _weekdayFromString(rawEntry['weekday']?.toString()),
                type: _taskElementTypeFromString(rawEntry['type']?.toString()),
                title: rawEntry['title']?.toString() ?? '',
                content: rawEntry['content']?.toString() ?? '',
                learned: rawEntry['learned']?.toString() ?? '',
                videoSource: _videoSourceFromString(
                  rawEntry['videoSource']?.toString(),
                ),
                videoUrl: rawEntry['videoUrl']?.toString(),
              ),
            );
          }
        }
        _dayEntriesByWeekStart[weekKey.toString()] = entries;
      });
    }

    _taskThemeLinksByWeekStart.clear();
    final rawTaskThemeLinksByWeek = data['taskThemeLinksByWeekStart'];
    if (rawTaskThemeLinksByWeek is Map) {
      rawTaskThemeLinksByWeek.forEach((weekKey, rawTaskMap) {
        final taskMap = <String, Set<String>>{};
        if (rawTaskMap is Map) {
          rawTaskMap.forEach((taskId, rawThemes) {
            taskMap[taskId.toString()] =
                (rawThemes as List?)
                        ?.map((theme) => theme.toString())
                        .toSet() ??
                    <String>{};
          });
        }
        _taskThemeLinksByWeekStart[weekKey.toString()] = taskMap;
      });
    }
  }

  TrainingWeekday _weekdayFromString(String? value) {
    return TrainingWeekday.values.firstWhere(
      (weekday) => weekday.name == value,
      orElse: () => TrainingWeekday.monday,
    );
  }

  TaskElementType _taskElementTypeFromString(String? value) {
    return TaskElementType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => TaskElementType.learningContent,
    );
  }

  VideoSourceType? _videoSourceFromString(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return VideoSourceType.values.firstWhere(
      (source) => source.name == value,
      orElse: () => VideoSourceType.youtube,
    );
  }

  static String weekdayLabel(TrainingWeekday weekday) {
    switch (weekday) {
      case TrainingWeekday.monday:
        return 'Montag';
      case TrainingWeekday.tuesday:
        return 'Dienstag';
      case TrainingWeekday.wednesday:
        return 'Mittwoch';
      case TrainingWeekday.thursday:
        return 'Donnerstag';
      case TrainingWeekday.friday:
        return 'Freitag';
      case TrainingWeekday.saturday:
        return 'Samstag';
      case TrainingWeekday.sunday:
        return 'Sonntag';
    }
  }

  void _seedWeekOneContent() {
    final weekStart = firstLearningWeekStart;
    final key = weekKey(weekStart);
    if ((_tasksByWeekStart[key] ?? const []).isNotEmpty) {
      return;
    }

    _themesByWeekStart[key] = [
      'VSCode Integration',
      'GitHub',
      'Teams',
      'HTML Grundlagen',
    ];

    _tasksByWeekStart[key] = [
      TrainingTaskEntry(
        id: 'w1-installation',
        weekday: TrainingWeekday.monday,
        title: 'Installation',
        tags: const ['Setup', 'Accounts', 'Tools', 'Teams'],
        learningContent:
            'Arbeitsgerät eingerichtet, Office/Teams/GitHub/VS Code vorbereitet.',
        applied:
            'Login mit Account, Teams getestet, Screen sharing, Live Share/Code Together ausprobiert.',
        learned:
            'Kommunikations- und Entwicklungsumgebung sauber aufzusetzen und gemeinsam zu nutzen.',
        elements: const [
          TaskElementEntry(
            id: 'w1-installation-pdf1',
            type: TaskElementType.pdf,
            title: 'PDF 1 - Installation',
            content:
                'Herausforderungen 1-8: Login, Office/Teams, GitHub-Account, Software (Git/VS Code/Chrome), Teams-Call, Screen sharing, Live Share/Code Together.',
          ),
          TaskElementEntry(
            id: 'w1-installation-step1',
            type: TaskElementType.step,
            title: 'Step - Kommunikationssetup',
            content:
                'Teams lokal installiert, Testanruf + Videokonferenz durchgeführt, Headset/Webcam geprüft.',
          ),
          TaskElementEntry(
            id: 'w1-installation-step2',
            type: TaskElementType.step,
            title: 'Step - Entwicklungssetup',
            content:
                'Git, VS Code, Chrome installiert und in VS Code Live Share + Code Together Cloud getestet.',
          ),
        ],
      ),
      TrainingTaskEntry(
        id: 'w1-html-kalender',
        weekday: TrainingWeekday.monday,
        title: 'HTML-Kalender',
        tags: const ['HTML', 'Projekt', 'GitHub', 'index.html'],
        learningContent:
            'Aufbau eines HTML-Kalenderblatts nur mit HTML, ohne Design-Fokus.',
        applied:
            'Public GitHub-Repository erstellt, index.html strukturiert, Kalenderblatt im Browser lauffähig.',
        learned:
            'Projektstruktur mit HTML-Basistags aufzubauen und korrekt einzurücken.',
        elements: const [
          TaskElementEntry(
            id: 'w1-html-kalender-pdf2',
            type: TaskElementType.pdf,
            title: 'PDF 2 - Projekt HTML-Kalender',
            content:
                'Repo anlegen, index.html mit korrekter Struktur, Kalenderblatt nach Muster darstellen, ausschließlich HTML.',
          ),
          TaskElementEntry(
            id: 'w1-html-kalender-tags',
            type: TaskElementType.step,
            title: 'Verwendete HTML-Tags',
            content:
                'html, head, title, body, h1, p, ul, li, table (+ nötige Untertags).',
          ),
        ],
      ),
      TrainingTaskEntry(
        id: 'w1-html-struktur',
        weekday: TrainingWeekday.monday,
        title: 'Einführung in HTML - Struktur statt Stil',
        tags: const ['HTML', 'Semantik', 'Struktur'],
        learningContent:
            'HTML als Auszeichnungssprache für Struktur und Bedeutung, nicht für Design.',
        applied:
            'Überschriften, Absätze, Listen, Links und semantische Bereiche bewusst eingesetzt.',
        learned:
            'Inhalte klar zu gliedern, korrekt zu verschachteln und lesbar einzurücken.',
        elements: const [
          TaskElementEntry(
            id: 'w1-html-structure-pdf3',
            type: TaskElementType.pdf,
            title: 'PDF 3 - Einführung in HTML',
            content:
                'Grundidee HTML, Dateistruktur, Tags, Einrückung, semantische HTML5-Tags, Links und Medien.',
          ),
          TaskElementEntry(
            id: 'w1-html-structure-bullets',
            type: TaskElementType.note,
            title: 'Wichtige Merksätze',
            content:
                '• „Das hier ist eine Überschrift.“\n• „Das ist ein Absatz.“\n• „Das ist eine Liste.“\n• „Das ist ein Link.“',
          ),
        ],
      ),
      TrainingTaskEntry(
        id: 'w1-html-factsheet',
        weekday: TrainingWeekday.monday,
        title: 'HTML Factsheet - Häufige Tags',
        tags: const ['HTML Tags', 'Referenz', 'Formulare', 'Tabellen'],
        learningContent:
            'Wichtigste Tags in Dokumentstruktur, Text, Listen, Links, Medien, Tabellen und Formulare.',
        applied:
            'Tag-Kategorien als Nachschlagewerk beim Schreiben der ersten HTML-Dateien genutzt.',
        learned:
            'Schneller das passende HTML-Element auszuwählen und korrekt einzuordnen.',
        elements: const [
          TaskElementEntry(
            id: 'w1-html-factsheet-pdf4',
            type: TaskElementType.pdf,
            title: 'PDF 4 - HTML Factsheet',
            content:
                'Übersicht über <!DOCTYPE>, html/head/body, h1-h6, p, ul/ol/li, a, img/video/audio, table, form, header/nav/main/section/article/footer.',
          ),
        ],
      ),
    ];

    _dayEntriesByWeekStart[key] = const [
      TrainingDayEntry(
        id: 'w1-monday-pdf1',
        weekday: TrainingWeekday.monday,
        type: TaskElementType.pdf,
        title: 'PDF - Installation',
        content:
            'Arbeitsgerät eingerichtet, Accounts vorbereitet, Teams/GitHub/VS Code Grundlagen.',
      ),
      TrainingDayEntry(
        id: 'w1-monday-pdf2',
        weekday: TrainingWeekday.monday,
        type: TaskElementType.pdf,
        title: 'PDF - Projekt HTML-Kalender',
        content:
            'Repo anlegen, index.html erstellen, HTML-Kalenderblatt mit Basis-Tags umsetzen.',
      ),
      TrainingDayEntry(
        id: 'w1-monday-pdf3',
        weekday: TrainingWeekday.monday,
        type: TaskElementType.pdf,
        title: 'PDF - Einführung in HTML',
        content:
            'Struktur statt Stil, Tags, Einrückung, semantische HTML5-Elemente.',
      ),
      TrainingDayEntry(
        id: 'w1-monday-pdf4',
        weekday: TrainingWeekday.monday,
        type: TaskElementType.pdf,
        title: 'PDF - HTML Factsheet',
        content:
            'Tag-Referenz: Dokumentstruktur, Listen, Links, Medien, Tabellen, Formulare.',
      ),
      TrainingDayEntry(
        id: 'w1-tuesday-pdf1',
        weekday: TrainingWeekday.tuesday,
        type: TaskElementType.pdf,
        title: 'PDF - IDE',
        content:
            'IDE-Grundlagen, VS Code Funktionen, Shortcuts, Projektstruktur, Debugging, Git-Integration.',
      ),
      TrainingDayEntry(
        id: 'w1-tuesday-pdf2',
        weekday: TrainingWeekday.tuesday,
        type: TaskElementType.pdf,
        title: 'PDF - Git mit VS Code starten',
        content:
            'Repo klonen/initialisieren, committen, push/pull, Arbeiten an verschiedenen Orten.',
      ),
      TrainingDayEntry(
        id: 'w1-wednesday-pdf',
        weekday: TrainingWeekday.wednesday,
        type: TaskElementType.pdf,
        title: 'PDF - Versionsverwaltung',
        content:
            'Git-Grundlagen, Repositories, Commits, Branching-Konzepte, GitHub-Kollaboration und Best Practices.',
      ),
      TrainingDayEntry(
        id: 'w1-thursday-pdf',
        weekday: TrainingWeekday.thursday,
        type: TaskElementType.pdf,
        title: 'PDF - Projektmanagement',
        content:
            'Projekte in Teilschritte zerlegen, MVP-Denken, Struktur, sauberer Code, Kommunikation und Lernpraxis.',
      ),
    ];

    _taskThemeLinksByWeekStart[key] = {
      'w1-installation': {'VSCode Integration', 'Teams'},
      'w1-html-kalender': {'HTML Grundlagen'},
      'w1-html-struktur': {'HTML Grundlagen'},
      'w1-html-factsheet': {'HTML Grundlagen'},
    };
  }

  List<String> getSelectableTaskTitles() {
    final titles = <String>{};
    for (final weekTasks in _tasksByWeekStart.values) {
      for (final task in weekTasks) {
        if (task.title.trim().isNotEmpty) {
          titles.add(task.title.trim());
        }
      }
    }
    final sorted = titles.toList()..sort();
    return sorted;
  }

  List<TrainingWeekData> buildWeeks() {
    final result = <TrainingWeekData>[];
    var cursor = firstLearningWeekStart;
    var index = 1;
    final now = DateTime.now();
    while (!cursor.isAfter(planEndDate)) {
      final end = cursor.add(const Duration(days: 6));
      final key = weekKey(cursor);
      final tasks = _tasksByWeekStart[key] ?? const <TrainingTaskEntry>[];
      final isCurrent = !now.isBefore(cursor) && !now.isAfter(end);
      result.add(
        TrainingWeekData(
          startDate: cursor,
          endDate: end,
          indexFromStart: index,
          isoWeek: isoWeekNumber(cursor),
          tasks: List<TrainingTaskEntry>.from(tasks),
          isCurrentWeek: isCurrent,
        ),
      );
      cursor = cursor.add(const Duration(days: 7));
      index++;
    }
    return result;
  }

  int isoWeekNumber(DateTime date) {
    // UTC verhindert Sommerzeit-Verschiebungen bei inDays.
    final normalized = DateTime.utc(date.year, date.month, date.day);
    final thursday = normalized.add(
      Duration(days: DateTime.thursday - normalized.weekday),
    );
    final jan4 = DateTime.utc(thursday.year, 1, 4);
    final firstThursdayOfIsoYear = jan4.add(
      Duration(
        days: DateTime.thursday - jan4.weekday,
      ),
    );
    return 1 + thursday.difference(firstThursdayOfIsoYear).inDays ~/ 7;
  }

  static String weekKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class TrainingPlanScope extends InheritedNotifier<TrainingPlanController> {
  const TrainingPlanScope({
    super.key,
    required TrainingPlanController controller,
    required super.child,
  }) : super(notifier: controller);

  static TrainingPlanController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<TrainingPlanScope>();
    assert(scope != null, 'TrainingPlanScope wurde nicht gefunden.');
    return scope!.notifier!;
  }
}
