import 'package:app/ui/app_ui_settings.dart';
import 'package:app/tasks/training_plan.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);
    final plan = TrainingPlanScope.of(context);

    return AnimatedBuilder(
      animation: plan,
      builder: (context, _) {
        final weeks = plan.buildWeeks();
        final currentWeek = weeks.firstWhere(
          (week) => week.isCurrentWeek,
          orElse: () => weeks.first,
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Mein Profil')),
          body: AppBackgroundLayer(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: settings.accent.color.withValues(
                              alpha: 0.24,
                            ),
                            child: Icon(
                              Icons.person_rounded,
                              color: settings.accent.color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Profil',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text('Umschulung / Lernpfad'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ausbildungsdaten',
                            style:
                                Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 10),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.event_available_outlined),
                            title: const Text('Ausbildungsbeginn'),
                            subtitle: Text(formatDate(plan.trainingStartDate)),
                            trailing: const Icon(Icons.edit_calendar_outlined),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                firstDate: DateTime(2020, 1, 1),
                                lastDate: DateTime(2035, 12, 31),
                                initialDate: plan.trainingStartDate,
                              );
                              if (picked != null) {
                                final accepted = plan.setTrainingStartDate(
                                  picked,
                                );
                                if (!accepted && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Die erste Ausbildungswoche muss an einem Montag beginnen.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.timelapse_outlined),
                            title: const Text('Dauer der Umschulung'),
                            subtitle: Text('${plan.durationMonths} Monate'),
                            trailing: DropdownButton<int>(
                              value: plan.durationMonths,
                              items: const [12, 18, 24, 30, 36]
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value,
                                      child: Text('$value'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  plan.setDurationMonths(value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.today_outlined),
                      title: const Text('Aktueller Lernstand'),
                      subtitle: Text(
                        'Woche ${currentWeek.indexFromStart}, KW ${currentWeek.isoWeek}\n'
                        '${formatDate(currentWeek.startDate)} - ${formatDate(currentWeek.endDate)}',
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
