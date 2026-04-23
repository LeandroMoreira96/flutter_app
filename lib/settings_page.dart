import 'package:app/ui/app_ui_settings.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final PageController _pageController = PageController();
  int _stepIndex = 0;
  Brightness _selectedMode = Brightness.dark;
  int _previewBackgroundIndex = 0;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) {
      return;
    }
    _isInitialized = true;
    final settings = AppUiScope.of(context);
    _selectedMode = settings.selectedBackground.brightness;

    final modeChoices = AppUiSettings.choicesForBrightness(_selectedMode);
    final selectedIndex = modeChoices.indexWhere(
      (choice) => choice.id == settings.selectedBackground.id,
    );
    _previewBackgroundIndex = selectedIndex >= 0 ? selectedIndex : 0;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<BackgroundChoice> get _modeChoices {
    return AppUiSettings.choicesForBrightness(_selectedMode);
  }

  void _goToStep(int step) {
    setState(() => _stepIndex = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  void _setMode(Brightness mode) {
    if (_selectedMode == mode) {
      return;
    }
    setState(() {
      _selectedMode = mode;
      _previewBackgroundIndex = 0;
    });
  }

  void _previousBackground() {
    final choices = _modeChoices;
    if (choices.isEmpty) {
      return;
    }
    setState(() {
      _previewBackgroundIndex =
          (_previewBackgroundIndex - 1 + choices.length) % choices.length;
    });
  }

  void _nextBackground() {
    final choices = _modeChoices;
    if (choices.isEmpty) {
      return;
    }
    setState(() {
      _previewBackgroundIndex = (_previewBackgroundIndex + 1) % choices.length;
    });
  }

  void _applyPreviewBackground(AppUiSettings settings) {
    final choices = _modeChoices;
    if (choices.isEmpty) {
      return;
    }
    settings.setBackground(choices[_previewBackgroundIndex]);
  }

  bool get _isLastStep => _stepIndex == 2;

  Widget _buildStepHeader() {
    const labels = ['Theme + Hintergrund', 'Akzentfarbe', 'Schriftgröße'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: List.generate(labels.length, (index) {
            final isActive = index == _stepIndex;
            return Expanded(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: isActive
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).dividerColor,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: isActive
                            ? Colors.white
                            : Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      labels[index],
                      style: TextStyle(
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildStepOne(AppUiSettings settings) {
    final choices = _modeChoices;
    final currentChoice = choices[_previewBackgroundIndex];
    final isApplied = currentChoice.id == settings.selectedBackground.id;

    return _SectionCard(
      title: '1/3 Theme und Hintergrund',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<Brightness>(
            segments: const [
              ButtonSegment(
                value: Brightness.dark,
                icon: Icon(Icons.dark_mode_rounded),
                label: Text('Dark'),
              ),
              ButtonSegment(
                value: Brightness.light,
                icon: Icon(Icons.light_mode_rounded),
                label: Text('Light'),
              ),
            ],
            selected: {_selectedMode},
            onSelectionChanged: (selection) => _setMode(selection.first),
          ),
          const SizedBox(height: 10),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      currentChoice.assetPath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFF1D1D1D),
                          alignment: Alignment.center,
                          child: const Text(
                            'Bild konnte nicht geladen werden',
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.1),
                            Colors.black.withValues(alpha: 0.55),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: IconButton.filledTonal(
                        onPressed: _previousBackground,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: IconButton.filledTonal(
                        onPressed: _nextBackground,
                        icon: const Icon(Icons.arrow_forward_ios_rounded),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Text(
                      currentChoice.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_previewBackgroundIndex + 1} von ${choices.length}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => _applyPreviewBackground(settings),
            icon: Icon(isApplied ? Icons.check_circle : Icons.check_rounded),
            label: Text(isApplied ? 'Bereits ausgewählt' : 'Auswählen'),
          ),
        ],
      ),
    );
  }

  Widget _buildStepTwo(AppUiSettings settings) {
    final selected = settings.selectedBackground;
    return _SectionCard(
      title: '2/3 Akzentfarbe',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: selected.accents.map((accent) {
          final isSelected = accent.color == settings.accent.color;
          return ChoiceChip(
            selected: isSelected,
            label: Text(accent.label),
            avatar: CircleAvatar(backgroundColor: accent.color),
            onSelected: (_) => settings.setAccent(accent),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStepThree(AppUiSettings settings) {
    return _SectionCard(
      title: '3/3 Schriftgröße',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Slider(
            value: settings.fontScale,
            min: 0.85,
            max: 1.35,
            divisions: 10,
            label: '${(settings.fontScale * 100).round()}%',
            onChanged: settings.setFontScale,
          ),
          Text(
            'Aktuell: ${(settings.fontScale * 100).round()}%',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Passe die Lesbarkeit so an, wie es fur dich am angenehmsten ist.',
          ),
        ],
      ),
    );
  }

  Widget _buildStepNavigation() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _stepIndex == 0 ? null : () => _goToStep(_stepIndex - 1),
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Zuruck'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              if (_isLastStep) {
                Navigator.of(context).pop();
                return;
              }
              _goToStep(_stepIndex + 1);
            },
            icon: Icon(
              _isLastStep ? Icons.check_rounded : Icons.arrow_forward_rounded,
            ),
            label: Text(_isLastStep ? 'Fertig' : 'Weiter'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Einstellungen')),
          body: AppBackgroundLayer(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _buildStepHeader(),
                    const SizedBox(height: 10),
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildStepOne(settings),
                          _buildStepTwo(settings),
                          _buildStepThree(settings),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildStepNavigation(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
