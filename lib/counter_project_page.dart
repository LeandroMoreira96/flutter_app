import 'package:app/ui/app_ui_settings.dart';
import 'package:flutter/material.dart';

class CounterProjectPage extends StatefulWidget {
  const CounterProjectPage({super.key});

  @override
  State<CounterProjectPage> createState() {
    return _CounterProjectPageState();
  }
}

class _CounterProjectPageState extends State<CounterProjectPage> {
  int counterValue = 0;

  // Zähler um festen Wert erhöhen
  void increaseBy(int value) {
    setState(() {
      counterValue = counterValue + value;
    });
  }

  // Zähler um festen Wert senken
  void decreaseBy(int value) {
    setState(() {
      counterValue = counterValue - value;
    });
  }

  // Zähler verdoppeln
  void doubleCounter() {
    setState(() {
      counterValue = counterValue * 2;
    });
  }

  // Zähler halbieren (ganzzahlig)
  void halfCounter() {
    setState(() {
      counterValue = counterValue ~/ 2;
    });
  }

  // Zähler auf 0 setzen
  void resetCounter() {
    setState(() {
      counterValue = 0;
    });
  }

  // Wiederverwendbarer Button (Extract Widget)
  Widget buildCounterButton({
    required String text,
    required VoidCallback onTap,
    required Color buttonColor,
    required Color textColor,
    Color? borderColor,
  }) {
    final bool shouldUseOutlinedStyle = borderColor != null;

    if (shouldUseOutlinedStyle) {
      return OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: borderColor),
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text),
      );
    }

    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(text),
    );
  }

  // Karte mit aktuellem Counter-Wert
  Widget buildCounterDisplay() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Text(
            'Aktueller Counter',
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.84),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$counterValue',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Erste Reihe: +1 und -1 (anderer Stil)
  Widget buildRowOneButtons() {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: buildCounterButton(
            text: '+1',
            onTap: () => increaseBy(1),
            buttonColor: scheme.primary,
            textColor: scheme.onPrimary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: buildCounterButton(
            text: '-1',
            onTap: () => decreaseBy(1),
            buttonColor: Colors.transparent,
            textColor: scheme.onSurface,
            borderColor: scheme.primary.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  // Zweite Reihe: +2 und -2 (anderer Stil)
  Widget buildRowTwoButtons() {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: buildCounterButton(
            text: '+2',
            onTap: () => increaseBy(2),
            buttonColor: scheme.primary.withValues(alpha: 0.78),
            textColor: scheme.onPrimary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: buildCounterButton(
            text: '-2',
            onTap: () => decreaseBy(2),
            buttonColor: scheme.secondary.withValues(alpha: 0.8),
            textColor: scheme.onSecondary,
          ),
        ),
      ],
    );
  }

  // Dritte Reihe: x2 und /2
  Widget buildRowThreeButtons() {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: buildCounterButton(
            text: 'x2 Verdoppeln',
            onTap: doubleCounter,
            buttonColor: scheme.tertiary.withValues(alpha: 0.85),
            textColor: scheme.onTertiary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: buildCounterButton(
            text: '/2 Halbieren',
            onTap: halfCounter,
            buttonColor: scheme.secondaryContainer,
            textColor: scheme.onSecondaryContainer,
          ),
        ),
      ],
    );
  }

  // Extra Reihe: Reset
  Widget buildRowFourButtons() {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: buildCounterButton(
        text: 'Reset auf 0',
        onTap: resetCounter,
        buttonColor: scheme.errorContainer,
        textColor: scheme.onErrorContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Zurück',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Counter'),
      ),
      body: AppBackgroundLayer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              buildCounterDisplay(),
              const SizedBox(height: 12),
              buildRowOneButtons(),
              const SizedBox(height: 12),
              buildRowTwoButtons(),
              const SizedBox(height: 12),
              buildRowThreeButtons(),
              const SizedBox(height: 12),
              buildRowFourButtons(),
            ],
          ),
        ),
      ),
    );
  }
}
