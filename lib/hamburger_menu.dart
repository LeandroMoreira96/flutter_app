import 'package:flutter/material.dart';

enum ProjectMenuItem {
  dice,
  counter,
  calendar,
}

class HamburgerMenu extends StatelessWidget {
  const HamburgerMenu({super.key, required this.whenUserSelectsProject});

  final ValueChanged<ProjectMenuItem> whenUserSelectsProject;

  @override
  Widget build(BuildContext context) {
    final textColorForMenuIconInTopBar =
        Theme.of(context).appBarTheme.foregroundColor ?? Colors.white;

    return PopupMenuButton<ProjectMenuItem>(
      icon: Text(
        '≡',
        style: TextStyle(
          fontSize: 28,
          color: textColorForMenuIconInTopBar,
          fontWeight: FontWeight.bold,
          height: 1,
        ),
      ),
      tooltip: 'Projekte',
      color: const Color(0xFF2D1B5E),
      surfaceTintColor: Colors.transparent,
      onSelected: whenUserSelectsProject,
      itemBuilder: (context) {
        return [
          const PopupMenuItem<ProjectMenuItem>(
            enabled: false,
            child: Text(
              'Meine Projekte:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const PopupMenuDivider(height: 1),
          const PopupMenuItem<ProjectMenuItem>(
            value: ProjectMenuItem.dice,
            child: Text(
              'Würfeln',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const PopupMenuItem<ProjectMenuItem>(
            value: ProjectMenuItem.counter,
            child: Text(
              'Counter',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const PopupMenuItem<ProjectMenuItem>(
            value: ProjectMenuItem.calendar,
            child: Text(
              'Kalender',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ];
      },
    );
  }
}
