import 'package:app/app_colors.dart';
import 'package:app/calendar/calendar_project_page.dart';
import 'package:app/counter/counter_project_page.dart';
import 'package:app/dice/roll_the_dice.dart';
import 'package:flutter/material.dart';

const Color heroCardPrimary = Color(0xFF6D53D5);
const Color heroCardSecondary = Color(0xFF3F2E85);
const Color dashboardCardColor = Color(0xFF4F3A7B);
const Color dashboardCardBorderColor = Color(0xFF8D7AA2);
const Color dashboardMainTextColor = Color(0xFFFFFFFF);
const Color dashboardSubTextColor = Color(0xFFD8C9F1);
const Color dashboardHintTextColor = Color(0xFFB9A7D8);

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  int selectedBottomIndex = 0;

  final List<_ProjectCardData> projectCards = const [
    _ProjectCardData(
      title: 'Würfel-Spiel',
      subtitle: 'Animation + Zufallszahlen',
      icon: Icons.casino_outlined,
      color: Color(0xFF9DD8FF),
      id: 'dice',
    ),
    _ProjectCardData(
      title: 'Counter',
      subtitle: 'Mathe-Buttons + State',
      icon: Icons.exposure_plus_1_outlined,
      color: Color(0xFFFFD892),
      id: 'counter',
    ),
    _ProjectCardData(
      title: 'Kalender',
      subtitle: 'Monate, Einträge, Suche',
      icon: Icons.calendar_month_outlined,
      color: Color(0xFFA9E4BD),
      id: 'calendar',
    ),
    _ProjectCardData(
      title: 'Nächste Woche',
      subtitle: 'Platzhalter für neue Aufgabe',
      icon: Icons.auto_awesome_outlined,
      color: Color(0xFFD3B8FF),
      id: 'next',
    ),
  ];

  void goToProjectById(String projectId) {
    if (projectId == 'dice') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const RollTheDicePage(),
        ),
      );
    }

    if (projectId == 'counter') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const CounterProjectPage(),
        ),
      );
    }

    if (projectId == 'calendar') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const CalendarProjectPage(),
        ),
      );
    }
  }

  void onBottomNavTap(int index) {
    setState(() {
      selectedBottomIndex = index;
    });

    if (index == 1) {
      goToProjectById('dice');
    }
    if (index == 2) {
      goToProjectById('counter');
    }
    if (index == 3) {
      goToProjectById('calendar');
    }
  }

  Widget buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [heroCardPrimary, heroCardSecondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aktuelle Wochenaufgabe',
            style: TextStyle(
              color: dashboardSubTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'KW 17 - Flutter Kalender',
            style: TextStyle(
              color: dashboardMainTextColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Mit Monatsnavigation, Einträgen und Suche.',
            style: TextStyle(
              color: dashboardSubTextColor,
              fontSize: 14,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatusRow() {
    return Row(
      children: [
        Expanded(
          child: _StatusMiniCard(
            title: '3 Projekte',
            subtitle: 'abgeschlossen',
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusMiniCard(
            title: '1 Aufgabe',
            subtitle: 'offen',
            icon: Icons.schedule_outlined,
          ),
        ),
      ],
    );
  }

  Widget buildProjectGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 4 : 2;

        return GridView.builder(
          itemCount: projectCards.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final card = projectCards[index];
            return _ProjectDashboardCard(
              cardData: card,
              onTap: () => goToProjectById(card.id),
            );
          },
        );
      },
    );
  }

  Widget buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dashboardCardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dashboardCardBorderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => goToProjectById('calendar'),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Zum Kalender'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0x88FFFFFF)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => goToProjectById('dice'),
              icon: const Icon(Icons.casino_outlined),
              label: const Text('Würfeln'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0x88FFFFFF)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Übersicht'),
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2B185B), Color(0xFF3D246B), Color(0xFF23124C)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              const Text(
                'Hallo!',
                style: TextStyle(
                  fontSize: 28,
                  color: dashboardMainTextColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Deine Wochenaufgaben auf einen Blick.',
                style: TextStyle(
                  fontSize: 15,
                  color: dashboardSubTextColor.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 16),
              buildHeroCard(),
              const SizedBox(height: 14),
              buildStatusRow(),
              const SizedBox(height: 18),
              const Text(
                'Projekte',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: dashboardMainTextColor,
                ),
              ),
              const SizedBox(height: 10),
              buildProjectGrid(),
              const SizedBox(height: 16),
              buildQuickActions(),
              const SizedBox(height: 10),
              Text(
                'Tippe auf eine Kachel, um das Projekt zu öffnen.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: dashboardHintTextColor.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: backgroundColorForFullPage,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedBottomIndex,
        onTap: onBottomNavTap,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.casino_outlined),
            label: 'Würfel',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.exposure_plus_1_outlined),
            label: 'Counter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Kalender',
          ),
        ],
      ),
    );
  }
}

class _StatusMiniCard extends StatelessWidget {
  const _StatusMiniCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: dashboardCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dashboardCardBorderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: dashboardMainTextColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: dashboardSubTextColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectDashboardCard extends StatelessWidget {
  const _ProjectDashboardCard({
    required this.cardData,
    required this.onTap,
  });

  final _ProjectCardData cardData;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        elevation: 4,
        color: dashboardCardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: dashboardCardBorderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cardData.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(cardData.icon, color: cardData.color),
              ),
              const Spacer(),
              Text(
                cardData.title,
                style: const TextStyle(
                  color: dashboardMainTextColor,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                cardData.subtitle,
                style: const TextStyle(
                  color: dashboardSubTextColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCardData {
  const _ProjectCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.id,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String id;
}
