import 'package:app/ui/app_ui_settings.dart';
import 'package:flutter/material.dart';

class ProjectListItem {
  const ProjectListItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key, required this.projects});

  final List<ProjectListItem> projects;

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Projekte')),
      body: AppBackgroundLayer(
        child: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final project = projects[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: settings.accent.color.withValues(
                      alpha: 0.2,
                    ),
                    child: Icon(project.icon, color: settings.accent.color),
                  ),
                  title: Text(project.title),
                  subtitle: Text(project.subtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pop(project.id),
                ),
              );
            },
            separatorBuilder: (_, index) => const SizedBox(height: 8),
            itemCount: projects.length,
          ),
        ),
      ),
    );
  }
}

class AppsOverviewPage extends StatelessWidget {
  const AppsOverviewPage({
    super.key,
    required this.projects,
  });

  final List<ProjectListItem> projects;

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Apps Übersicht')),
      body: AppBackgroundLayer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text(
                'Alle erstellten Apps',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ...projects.map((project) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: settings.accent.color.withValues(
                        alpha: 0.2,
                      ),
                      child: Icon(project.icon, color: settings.accent.color),
                    ),
                    title: Text(project.title),
                    subtitle: Text(project.subtitle),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => Navigator.of(context).pop(project.id),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
