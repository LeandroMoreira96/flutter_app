import 'package:app/ui/app_ui_settings.dart';
import 'package:flutter/material.dart';

enum CalendarEntryType { event, reminder, appointment }

class CalendarEntry {
  const CalendarEntry({
    required this.id,
    required this.title,
    required this.notes,
    required this.dateTime,
    required this.type,
    required this.isUrgent,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime dateTime;
  final CalendarEntryType type;
  final bool isUrgent;
}

class CalendarProjectPage extends StatefulWidget {
  const CalendarProjectPage({super.key});

  @override
  State<CalendarProjectPage> createState() {
    return _CalendarProjectPageState();
  }
}

class _CalendarProjectPageState extends State<CalendarProjectPage> {
  DateTime shownMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDate = DateTime.now();
  int selectedPhoneArea = 0;
  bool isMonthChooserOpen = true;
  late Future<List<String>> historyFuture;
  final List<CalendarEntry> savedEntries = [];
  final ScrollController monthChooserScrollController = ScrollController();
  late final List<MonthTimelineItem> monthTimelineItems;
  final Map<String, List<CalendarEntry>> entriesByDateKey = {};
  final Map<String, DayEntrySummary> daySummaryByDateKey = {};

  late final int monthTimelineStartYear;
  late final int monthTimelineEndYear;
  static const double widthForMonthButton = 62;
  static const double widthForYearMarker = 50;

  final List<String> weekdayShortNames = const [
    'Mo',
    'Di',
    'Mi',
    'Do',
    'Fr',
    'Sa',
    'So',
  ];

  final List<String> monthNames = const [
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

  final List<String> monthShortNames = const [
    'Jan.',
    'Feb.',
    'Mär.',
    'Apr.',
    'Mai',
    'Jun.',
    'Jul.',
    'Aug.',
    'Sep.',
    'Okt.',
    'Nov.',
    'Dez.',
  ];

  final Map<String, List<String>> historicalEvents = const {
    '01-01': [
      'Neujahr in vielen Ländern.',
      'Ein guter Moment für neue Vorsätze.',
    ],
    '03-10': [
      'Tag der Deutschen Einheit.',
      'Deutschland erinnert an die Wiedervereinigung.',
    ],
    '24-12': [
      'Heiligabend.',
      'Viele Familien feiern heute gemeinsam.',
    ],
  };

  @override
  void initState() {
    super.initState();
    final currentYear = DateTime.now().year;
    // Kleinere Timeline reduziert die Initial-Renderzeit deutlich.
    monthTimelineStartYear = currentYear - 8;
    monthTimelineEndYear = currentYear + 8;
    monthTimelineItems = buildMonthTimelineItems(
      startYear: monthTimelineStartYear,
      endYear: monthTimelineEndYear,
    );
    savedEntries.addAll([
      CalendarEntry(
        id: '1',
        title: 'Sport am Abend',
        notes: 'Laufschuhe mitnehmen',
        dateTime: DateTime(
          DateTime.now().year,
          DateTime.now().month,
          23,
          18,
          0,
        ),
        type: CalendarEntryType.appointment,
        isUrgent: false,
      ),
      CalendarEntry(
        id: '2',
        title: 'Mamas Geburtstag',
        notes: 'Anruf nicht vergessen',
        dateTime: DateTime(DateTime.now().year, DateTime.now().month, 24, 9, 0),
        type: CalendarEntryType.reminder,
        isUrgent: true,
      ),
    ]);
    rebuildEntryCaches();
    historyFuture = loadHistoryForSelectedDate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollOpenedMonthToStart(animated: false);
    });
  }

  // Schnell laden, damit der Kalender ohne künstliche Verzögerung öffnet.
  Future<List<String>> loadHistoryForSelectedDate() async {
    final key = keyFromDate(selectedDate);
    final events = historicalEvents[key];
    if (events == null || events.isEmpty) {
      return ['Für dieses Datum sind aktuell keine Einträge hinterlegt.'];
    }
    return events;
  }

  // Hilfsformat für die Event-Map.
  String keyFromDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$month-$day';
  }

  // Ermittelt z. B. "3. Montag".
  int nthWeekdayInMonth(DateTime date) {
    return ((date.day - 1) ~/ 7) + 1;
  }

  // Datum ohne Uhrzeit vergleichen.
  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // Start bei Montag und fülle 6 Zeilen.
  List<DateTime> daysForCalendarGrid(DateTime monthDate) {
    final firstDayInMonth = DateTime(monthDate.year, monthDate.month, 1);
    final daysToPreviousMonday = firstDayInMonth.weekday - DateTime.monday;
    final gridStartDate = firstDayInMonth.subtract(
      Duration(days: daysToPreviousMonday),
    );

    final List<DateTime> result = [];
    for (int i = 0; i < 42; i++) {
      result.add(
        DateTime(
          gridStartDate.year,
          gridStartDate.month,
          gridStartDate.day + i,
        ),
      );
    }
    return result;
  }

  void selectDate(DateTime date) {
    setState(() {
      selectedDate = date;
      shownMonth = DateTime(date.year, date.month, 1);
      historyFuture = loadHistoryForSelectedDate();
    });
  }

  // Falls der Tag im Zielmonat nicht existiert, nehme den letzten Tag.
  DateTime keepSelectedDayInsideNewMonth({
    required DateTime previousDate,
    required DateTime newMonthDate,
  }) {
    final maxDay = DateUtils.getDaysInMonth(
      newMonthDate.year,
      newMonthDate.month,
    );
    final safeDay = previousDate.day > maxDay ? maxDay : previousDate.day;
    return DateTime(newMonthDate.year, newMonthDate.month, safeDay);
  }

  void jumpToMonthInYear({
    required int year,
    required int monthNumber,
  }) {
    setState(() {
      shownMonth = DateTime(year, monthNumber, 1);
      selectedDate = keepSelectedDayInsideNewMonth(
        previousDate: selectedDate,
        newMonthDate: shownMonth,
      );
      historyFuture = loadHistoryForSelectedDate();
    });
  }

  List<MonthTimelineItem> buildMonthTimelineItems({
    required int startYear,
    required int endYear,
  }) {
    final List<MonthTimelineItem> items = [];
    for (int year = startYear; year <= endYear; year++) {
      items.add(MonthTimelineItem.yearMarker(year: year));
      for (int month = 1; month <= 12; month++) {
        items.add(MonthTimelineItem.month(year: year, monthNumber: month));
      }
    }
    items.add(MonthTimelineItem.yearMarker(year: endYear + 1));
    return items;
  }

  String entryDateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  void rebuildEntryCaches() {
    entriesByDateKey.clear();
    daySummaryByDateKey.clear();

    for (final entry in savedEntries) {
      final key = entryDateKey(entry.dateTime);
      final list = entriesByDateKey.putIfAbsent(key, () => []);
      list.add(entry);

      final oldSummary = daySummaryByDateKey[key];
      daySummaryByDateKey[key] = DayEntrySummary(
        count: (oldSummary?.count ?? 0) + 1,
        hasUrgent: (oldSummary?.hasUrgent ?? false) || entry.isUrgent,
      );
    }

    for (final list in entriesByDateKey.values) {
      list.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    }
  }

  double offsetToMonthButton({
    required int year,
    required int monthNumber,
  }) {
    double offset = 0;
    for (final item in monthTimelineItems) {
      if (!item.isYearMarker &&
          item.year == year &&
          item.monthNumber == monthNumber) {
        break;
      }
      offset += item.isYearMarker ? widthForYearMarker : widthForMonthButton;
    }
    return offset;
  }

  void scrollOpenedMonthToStart({required bool animated}) {
    if (!monthChooserScrollController.hasClients) {
      return;
    }
    final targetOffset = offsetToMonthButton(
      year: shownMonth.year,
      monthNumber: shownMonth.month,
    );
    final maxOffset = monthChooserScrollController.position.maxScrollExtent;
    final safeOffset = targetOffset.clamp(0, maxOffset);

    if (animated) {
      monthChooserScrollController.animateTo(
        safeOffset.toDouble(),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
      return;
    }

    monthChooserScrollController.jumpTo(safeOffset.toDouble());
  }

  String germanWeekdayName(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
        return 'Montag';
      case DateTime.tuesday:
        return 'Dienstag';
      case DateTime.wednesday:
        return 'Mittwoch';
      case DateTime.thursday:
        return 'Donnerstag';
      case DateTime.friday:
        return 'Freitag';
      case DateTime.saturday:
        return 'Samstag';
      default:
        return 'Sonntag';
    }
  }

  String labelForEntryType(CalendarEntryType type) {
    switch (type) {
      case CalendarEntryType.event:
        return 'Ereignis';
      case CalendarEntryType.reminder:
        return 'Erinnerung';
      case CalendarEntryType.appointment:
        return 'Termin';
    }
  }

  IconData iconForEntryType(CalendarEntryType type) {
    switch (type) {
      case CalendarEntryType.event:
        return Icons.celebration_outlined;
      case CalendarEntryType.reminder:
        return Icons.notifications_active_outlined;
      case CalendarEntryType.appointment:
        return Icons.event_note_outlined;
    }
  }

  String formatDateForUi(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String formatTimeForUi(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  List<CalendarEntry> entriesForSelectedDate() {
    final result = entriesByDateKey[entryDateKey(selectedDate)];
    if (result == null) {
      return const [];
    }
    return result;
  }

  bool hasEntriesOnDate(DateTime date) {
    return daySummaryByDateKey.containsKey(entryDateKey(date));
  }

  int countEntriesOnDate(DateTime date) {
    final summary = daySummaryByDateKey[entryDateKey(date)];
    return summary?.count ?? 0;
  }

  bool hasUrgentEntriesOnDate(DateTime date) {
    final summary = daySummaryByDateKey[entryDateKey(date)];
    return summary?.hasUrgent ?? false;
  }

  void jumpToEntryDate(CalendarEntry entry) {
    setState(() {
      selectedDate = DateTime(
        entry.dateTime.year,
        entry.dateTime.month,
        entry.dateTime.day,
      );
      shownMonth = DateTime(entry.dateTime.year, entry.dateTime.month, 1);
      selectedPhoneArea = 0;
      historyFuture = loadHistoryForSelectedDate();
    });
  }

  void openSearchForEntries() {
    showSearch<CalendarEntry?>(
      context: context,
      delegate: CalendarEntrySearchDelegate(
        allEntries: savedEntries,
        typeLabelBuilder: labelForEntryType,
        onEntryPicked: jumpToEntryDate,
      ),
    );
  }

  void jumpToToday() {
    final now = DateTime.now();
    setState(() {
      selectedDate = DateTime(now.year, now.month, now.day);
      shownMonth = DateTime(now.year, now.month, 1);
      selectedPhoneArea = 0;
      historyFuture = loadHistoryForSelectedDate();
    });
  }

  Future<void> openEntryTypePicker() async {
    final createdEntry = await showModalBottomSheet<CalendarEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.95,
          child: CreateEntrySheet(
            initialDate: selectedDate,
          ),
        );
      },
    );

    if (createdEntry == null || !mounted) {
      return;
    }

    setState(() {
      savedEntries.add(createdEntry);
      rebuildEntryCaches();
      selectedDate = DateTime(
        createdEntry.dateTime.year,
        createdEntry.dateTime.month,
        createdEntry.dateTime.day,
      );
      shownMonth = DateTime(
        createdEntry.dateTime.year,
        createdEntry.dateTime.month,
        1,
      );
      selectedPhoneArea = 0;
      historyFuture = loadHistoryForSelectedDate();
    });
  }

  Widget buildCalendarHeader() {
    final scheme = Theme.of(context).colorScheme;
    final title = '${monthNames[shownMonth.month - 1]} ${shownMonth.year}';

    return GestureDetector(
      onTap: () {
        final shouldOpen = !isMonthChooserOpen;
        setState(() {
          isMonthChooserOpen = shouldOpen;
        });
        if (shouldOpen) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            scrollOpenedMonthToStart(animated: true);
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      isMonthChooserOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: scheme.onSurface,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMonthButton({
    required int year,
    required int monthNumber,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isActive = shownMonth.year == year && shownMonth.month == monthNumber;
    return SizedBox(
      width: widthForMonthButton,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: OutlinedButton(
          onPressed: () =>
              jumpToMonthInYear(year: year, monthNumber: monthNumber),
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: isActive
                  ? scheme.primary
                  : scheme.onSurface.withValues(alpha: 0.25),
              width: isActive ? 1.6 : 1,
            ),
            backgroundColor: isActive
                ? scheme.primary
                : scheme.surface.withValues(alpha: 0.52),
            foregroundColor: isActive ? scheme.onPrimary : scheme.onSurface,
            minimumSize: const Size(56, 32),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
          child: Text(
            monthShortNames[monthNumber - 1],
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget buildMonthChooser() {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 38,
      child: ListView.builder(
        controller: monthChooserScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: monthTimelineItems.length,
        itemBuilder: (context, index) {
          final item = monthTimelineItems[index];
          if (item.isYearMarker) {
            return SizedBox(
              width: widthForYearMarker,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Text(
                    '${item.year}',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }

          return buildMonthButton(
            year: item.year,
            monthNumber: item.monthNumber!,
          );
        },
      ),
    );
  }

  Widget buildMonthHeaderPanel() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          buildCalendarHeader(),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: buildMonthChooser(),
            ),
            crossFadeState: isMonthChooserOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }

  Widget buildWeekdayNames() {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: weekdayShortNames.map((name) {
        return Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                name,
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.88),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildCalendarGrid() {
    final scheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dates = daysForCalendarGrid(shownMonth);
    final DateTime today = DateTime.now();

    return GridView.builder(
      itemCount: dates.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final date = dates[index];
        final belongsToShownMonth = date.month == shownMonth.month;
        final isPicked = isSameDay(date, selectedDate);
        final isToday = isSameDay(date, today);
        final hasEntry = hasEntriesOnDate(date);
        final entryCount = countEntriesOnDate(date);
        final hasUrgentEntry = hasUrgentEntriesOnDate(date);

        Color tileColor = scheme.surface.withValues(alpha: 0.58);
        if (!belongsToShownMonth) {
          tileColor = scheme.surface.withValues(alpha: 0.32);
        }
        if (isToday) {
          tileColor = scheme.tertiary.withValues(alpha: 0.78);
        }
        if (isPicked) {
          tileColor = scheme.primary;
        }

        return Padding(
          padding: const EdgeInsets.all(3),
          child: GestureDetector(
            onTap: () => selectDate(date),
            child: Container(
              decoration: BoxDecoration(
                color: tileColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isPicked
                      ? scheme.onPrimary.withValues(alpha: 0.95)
                      : Colors.transparent,
                  width: 1.6,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 15,
                        color: (isPicked ? scheme.onPrimary : scheme.onSurface)
                            .withValues(
                              alpha: belongsToShownMonth
                                  ? 0.96
                                  : (isDarkMode ? 0.55 : 0.72),
                            ),
                        fontWeight: isPicked
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (hasEntry)
                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: hasUrgentEntry
                              ? scheme.error
                              : scheme.tertiary,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: scheme.surface.withValues(alpha: 0.85),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          '$entryCount',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: scheme.onTertiary,
                            height: 1,
                          ),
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

  Widget buildCalendarDaysPanel() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          buildWeekdayNames(),
          buildCalendarGrid(),
        ],
      ),
    );
  }

  Widget buildCalendarPanel() {
    return Column(
      children: [
        buildMonthHeaderPanel(),
        const SizedBox(height: 12),
        buildCalendarDaysPanel(),
      ],
    );
  }

  Widget buildInfoPanel() {
    final scheme = Theme.of(context).colorScheme;
    final nth = nthWeekdayInMonth(selectedDate);
    final weekdayName = germanWeekdayName(selectedDate);
    final dayEntries = entriesForSelectedDate();
    final dateLine =
        '${selectedDate.day}. ${monthNames[selectedDate.month - 1]} ${selectedDate.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Infotext',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            dateLine,
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.88),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Das ist der $nth. $weekdayName in diesem Monat.',
            style: TextStyle(color: scheme.onSurface, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            'State bleibt bewusst klein: angezeigter Monat + gewähltes Datum.',
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.72),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Theme.of(context).dividerColor),
          const SizedBox(height: 8),
          Text(
            'Einträge am Tag',
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          if (dayEntries.isEmpty)
            Text(
              'Noch keine Einträge vorhanden.',
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.86),
                fontSize: 13,
              ),
            ),
          ...dayEntries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.56),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      iconForEntryType(entry.type),
                      color: scheme.onSurface.withValues(alpha: 0.88),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.title,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${labelForEntryType(entry.type)} - ${formatTimeForUi(entry.dateTime)}',
                            style: TextStyle(
                              color: scheme.onSurface.withValues(alpha: 0.86),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (entry.isUrgent)
                      Icon(Icons.priority_high, color: scheme.error),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget buildHistoryPanel() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Historische Ereignisse',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          FutureBuilder<List<String>>(
            future: historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }

              final lines = snapshot.data ?? ['Keine Daten.'];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lines.map((line) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '• $line',
                      style: TextStyle(
                        color: scheme.onSurface.withValues(alpha: 0.88),
                        fontSize: 14,
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget buildWidgetListPanel() {
    final widgetTitles = const [
      'Container',
      'Expanded',
      'Flexible',
      'SizedBox',
      'Padding',
      'LayoutBuilder',
      'FutureBuilder',
      'TextStyle',
    ];

    return Column(
      children: widgetTitles.map((title) {
        return CalendarWidgetHintCard(widgetName: title);
      }).toList(),
    );
  }

  Widget buildDesktopLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                flex: 5,
                child: buildCalendarPanel(),
              ),
              const SizedBox(width: 16),
              Flexible(
                flex: 4,
                child: Column(
                  children: [
                    buildInfoPanel(),
                    const SizedBox(height: 14),
                    buildHistoryPanel(),
                    const SizedBox(height: 14),
                    buildWidgetListPanel(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildPhoneLayout() {
    return IndexedStack(
      index: selectedPhoneArea,
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: buildCalendarPanel(),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: buildInfoPanel(),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              buildHistoryPanel(),
              const SizedBox(height: 14),
              buildWidgetListPanel(),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    monthChooserScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQueryData = MediaQuery.of(context);
    final stableTextScaler = mediaQueryData.textScaler.clamp(
      minScaleFactor: 0.95,
      maxScaleFactor: 1.15,
    );

    return Theme(
      // Keine Ripple-Effekte, um Grafik-Artefakte im Emulator zu vermeiden.
      data: Theme.of(context).copyWith(splashFactory: NoSplash.splashFactory),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'Zurück',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Kalender'),
          actions: [
            IconButton(
              tooltip: 'Heute',
              onPressed: jumpToToday,
              icon: const Icon(Icons.today),
            ),
            IconButton(
              tooltip: 'Suche',
              onPressed: openSearchForEntries,
              icon: const Icon(Icons.search),
            ),
            IconButton(
              tooltip: 'Neu',
              onPressed: openEntryTypePicker,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        body: AppBackgroundLayer(
          child: MediaQuery(
            // Leichte Begrenzung, damit Texte im Preview nicht springen.
            data: mediaQueryData.copyWith(textScaler: stableTextScaler),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isPhone = constraints.maxWidth < 900;
                  if (isPhone) {
                    return buildPhoneLayout();
                  }
                  return buildDesktopLayout();
                },
              ),
            ),
          ),
        ),
        bottomNavigationBar: MediaQuery.sizeOf(context).width >= 900
            ? null
            : BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                selectedFontSize: 14,
                unselectedFontSize: 13,
                currentIndex: selectedPhoneArea,
                onTap: (index) {
                  setState(() {
                    selectedPhoneArea = index;
                  });
                },
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_month),
                    label: 'Kalender',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.info_outline),
                    label: 'Info',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.history_edu),
                    label: 'Ereignisse',
                  ),
                ],
              ),
      ),
    );
  }
}

class CalendarWidgetHintCard extends StatelessWidget {
  const CalendarWidgetHintCard({super.key, required this.widgetName});

  final String widgetName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE8F4E8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCEE0CE)),
        ),
        child: ListTile(
          leading: const Icon(Icons.link, color: Color(0xFF2E7D32)),
          title: Text(
            'Widget: $widgetName',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D311D),
            ),
          ),
          subtitle: const Text(
            'Für das Kalenderprojekt verwendet',
            style: TextStyle(color: Color(0xFF3E5A3E)),
          ),
          trailing: const Icon(Icons.chevron_right, color: Color(0xFF2E7D32)),
        ),
      ),
    );
  }
}

class CreateEntrySheet extends StatefulWidget {
  const CreateEntrySheet({
    super.key,
    required this.initialDate,
  });

  final DateTime initialDate;

  @override
  State<CreateEntrySheet> createState() => _CreateEntrySheetState();
}

class _CreateEntrySheetState extends State<CreateEntrySheet> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  late CalendarEntryType selectedType;
  late DateTime pickedDate;
  late TimeOfDay pickedStartTime;
  TimeOfDay? pickedEndTime;
  bool hasTimeEnabled = true;
  bool isAllDay = false;
  bool isUrgent = false;

  @override
  void initState() {
    super.initState();
    selectedType = CalendarEntryType.event;
    pickedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    pickedStartTime = const TimeOfDay(hour: 12, minute: 0);
    pickedEndTime = const TimeOfDay(hour: 13, minute: 0);
  }

  @override
  void dispose() {
    titleController.dispose();
    notesController.dispose();
    super.dispose();
  }

  String labelForType(CalendarEntryType type) {
    switch (type) {
      case CalendarEntryType.event:
        return 'Ereignis';
      case CalendarEntryType.reminder:
        return 'Erinnerung';
      case CalendarEntryType.appointment:
        return 'Termin';
    }
  }

  String formatDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day.$month.${value.year}';
  }

  String formatTime(TimeOfDay value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: pickedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (result == null) {
      return;
    }
    setState(() {
      pickedDate = result;
    });
  }

  Future<void> pickStartTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: pickedStartTime,
    );
    if (result == null) {
      return;
    }
    setState(() {
      pickedStartTime = result;
    });
  }

  Future<void> pickEndTime() async {
    final currentEnd = pickedEndTime ?? const TimeOfDay(hour: 13, minute: 0);
    final result = await showTimePicker(
      context: context,
      initialTime: currentEnd,
    );
    if (result == null) {
      return;
    }
    setState(() {
      pickedEndTime = result;
    });
  }

  void saveAndClose() {
    final typedTitle = titleController.text.trim();
    final finalTitle = typedTitle.isEmpty
        ? '${labelForType(selectedType)} am ${formatDate(pickedDate)}'
        : typedTitle;

    final hour = hasTimeEnabled && !isAllDay ? pickedStartTime.hour : 9;
    final minute = hasTimeEnabled && !isAllDay ? pickedStartTime.minute : 0;
    final createdDate = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      hour,
      minute,
    );

    Navigator.of(context).pop(
      CalendarEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: finalTitle,
        notes: notesController.text.trim(),
        dateTime: createdDate,
        type: selectedType,
        isUrgent: isUrgent,
      ),
    );
  }

  Widget buildTopBar() {
    return Row(
      children: [
        InkResponse(
          onTap: () => Navigator.of(context).pop(),
          radius: 22,
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFE3E3E7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close),
          ),
        ),
        const Expanded(
          child: Text(
            'Neu',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        InkResponse(
          onTap: saveAndClose,
          radius: 22,
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFCFD0D6),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget buildTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFD7D7DD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: CalendarEntryType.values.map((type) {
          final isActive = selectedType == type;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedType = type;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  labelForType(type),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isActive ? Colors.black : const Color(0xFF2F2F35),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildMainCard() {
    final subtitle = selectedType == CalendarEntryType.event
        ? 'Standort oder Videoanruf'
        : selectedType == CalendarEntryType.reminder
        ? 'Notizen'
        : 'Teilnehmer oder Ort';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              hintText: 'Titel',
              border: InputBorder.none,
            ),
          ),
          const Divider(height: 1, color: Color(0xFFD7D7DC)),
          TextField(
            controller: notesController,
            decoration: InputDecoration(
              hintText: subtitle,
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDateTimeCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Datum'),
            subtitle: Text(formatDate(pickedDate)),
            onTap: pickDate,
          ),
          const Divider(height: 1, color: Color(0xFFD7D7DC)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Uhrzeit'),
            subtitle: Text(formatTime(pickedStartTime)),
            value: hasTimeEnabled,
            onChanged: (value) {
              setState(() {
                hasTimeEnabled = value;
              });
            },
          ),
          if (hasTimeEnabled) ...[
            const Divider(height: 1, color: Color(0xFFD7D7DC)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Beginn'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1E1E5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(formatTime(pickedStartTime)),
              ),
              onTap: pickStartTime,
            ),
          ],
          if (selectedType != CalendarEntryType.reminder && hasTimeEnabled) ...[
            const Divider(height: 1, color: Color(0xFFD7D7DC)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ende'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1E1E5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  pickedEndTime == null ? '--:--' : formatTime(pickedEndTime!),
                ),
              ),
              onTap: pickEndTime,
            ),
            const Divider(height: 1, color: Color(0xFFD7D7DC)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ganztägig'),
              value: isAllDay,
              onChanged: (value) {
                setState(() {
                  isAllDay = value;
                });
              },
            ),
          ],
          const Divider(height: 1, color: Color(0xFFD7D7DC)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dringend'),
            value: isUrgent,
            onChanged: (value) {
              setState(() {
                isUrgent = value;
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      padding: EdgeInsets.only(bottom: insets),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFE7E7EC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildTopBar(),
              const SizedBox(height: 14),
              buildTypeSelector(),
              const SizedBox(height: 16),
              buildMainCard(),
              const SizedBox(height: 16),
              const Text(
                'Datum & Uhrzeit',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF585A60),
                ),
              ),
              const SizedBox(height: 8),
              buildDateTimeCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class DayEntrySummary {
  const DayEntrySummary({
    required this.count,
    required this.hasUrgent,
  });

  final int count;
  final bool hasUrgent;
}

class MonthTimelineItem {
  const MonthTimelineItem.month({
    required this.year,
    required this.monthNumber,
  }) : isYearMarker = false;

  const MonthTimelineItem.yearMarker({
    required this.year,
  }) : isYearMarker = true,
       monthNumber = null;

  final int year;
  final int? monthNumber;
  final bool isYearMarker;
}

class CalendarEntrySearchDelegate extends SearchDelegate<CalendarEntry?> {
  CalendarEntrySearchDelegate({
    required this.allEntries,
    required this.typeLabelBuilder,
    required this.onEntryPicked,
  });

  final List<CalendarEntry> allEntries;
  final String Function(CalendarEntryType type) typeLabelBuilder;
  final ValueChanged<CalendarEntry> onEntryPicked;

  List<CalendarEntry> filteredEntries() {
    final searchText = query.trim().toLowerCase();
    if (searchText.isEmpty) {
      return allEntries;
    }

    return allEntries.where((entry) {
      final typeLabel = typeLabelBuilder(entry.type).toLowerCase();
      final dateText = entry.dateTime.toIso8601String().toLowerCase();
      return entry.title.toLowerCase().contains(searchText) ||
          entry.notes.toLowerCase().contains(searchText) ||
          typeLabel.contains(searchText) ||
          dateText.contains(searchText);
    }).toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  String formatDateTime(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$day.$month.${value.year} - $hour:$minute';
  }

  Widget buildEntryList() {
    final entries = filteredEntries();
    if (entries.isEmpty) {
      return const Center(
        child: Text('Keine Treffer gefunden.'),
      );
    }

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return ListTile(
          leading: const Icon(Icons.event_note_outlined),
          title: Text(entry.title),
          subtitle: Text(
            '${typeLabelBuilder(entry.type)} - ${formatDateTime(entry.dateTime)}',
          ),
          trailing: entry.isUrgent
              ? const Icon(Icons.priority_high, color: Color(0xFFFFA726))
              : null,
          onTap: () {
            onEntryPicked(entry);
            close(context, entry);
          },
        );
      },
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          onPressed: () {
            query = '';
          },
          icon: const Icon(Icons.clear),
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildEntryList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildEntryList();
  }
}
