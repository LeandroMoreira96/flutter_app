import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccentChoice {
  const AccentChoice({required this.label, required this.color});

  final String label;
  final Color color;
}

class BackgroundChoice {
  const BackgroundChoice({
    required this.id,
    required this.label,
    required this.assetPath,
    required this.brightness,
    required this.accents,
  });

  final String id;
  final String label;
  final String assetPath;
  final Brightness brightness;
  final List<AccentChoice> accents;

  bool get isDark => brightness == Brightness.dark;
}

class AppUiSettings extends ChangeNotifier {
  AppUiSettings()
    : _selectedBackground = backgroundChoices.first,
      _accent = backgroundChoices.first.accents.first;

  static const String _backgroundIdKey = 'ui.background_id';
  static const String _accentLabelKey = 'ui.accent_label';
  static const String _fontScaleKey = 'ui.font_scale';

  Future<void> _settingsSaveChain = Future.value();

  static const List<AccentChoice> _darkAccents = [
    AccentChoice(label: 'Ice', color: Color(0xFF8FE8FF)),
    AccentChoice(label: 'Silver', color: Color(0xFFE5E7EB)),
    AccentChoice(label: 'Neon Blue', color: Color(0xFF4CC9F0)),
    AccentChoice(label: 'Soft Violet', color: Color(0xFFB8A1FF)),
    AccentChoice(label: 'Mint', color: Color(0xFF74F2CE)),
  ];

  static const List<AccentChoice> _lightAccents = [
    AccentChoice(label: 'Graphit', color: Color(0xFF111827)),
    AccentChoice(label: 'Slate', color: Color(0xFF334155)),
    AccentChoice(label: 'Ocean', color: Color(0xFF0EA5E9)),
    AccentChoice(label: 'Mauve', color: Color(0xFF7C3AED)),
    AccentChoice(label: 'Forest', color: Color(0xFF15803D)),
  ];

  static const List<BackgroundChoice> backgroundChoices = [
    BackgroundChoice(
      id: 'dark_marmorbg',
      label: 'Marmor Night',
      assetPath: 'assets/images/backgrounds/dark/marmorbg.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_marmorbs',
      label: 'Marmor Steel',
      assetPath: 'assets/images/backgrounds/dark/marmorbs.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_marmorbw',
      label: 'Marmor White Veins',
      assetPath: 'assets/images/backgrounds/dark/marmorbw.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_purple1',
      label: 'Purple Haze 1',
      assetPath: 'assets/images/backgrounds/dark/purple1.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_purple2',
      label: 'Purple Haze 2',
      assetPath: 'assets/images/backgrounds/dark/purple2.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_purple3',
      label: 'Purple Haze 3',
      assetPath: 'assets/images/backgrounds/dark/purple3.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_stars1',
      label: 'Starfield 1',
      assetPath: 'assets/images/backgrounds/dark/stars1.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_stars2',
      label: 'Starfield 2',
      assetPath: 'assets/images/backgrounds/dark/stars2.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_unnamed',
      label: 'Mono Texture',
      assetPath: 'assets/images/backgrounds/dark/unnamed.jpg',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_wallgrey',
      label: 'Wall Grey',
      assetPath: 'assets/images/backgrounds/dark/wallgrey.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_wavesgrey',
      label: 'Waves Grey',
      assetPath: 'assets/images/backgrounds/dark/wavesgrey.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_wavesgrey_master',
      label: 'Waves Grey Master',
      assetPath: 'assets/images/backgrounds/dark/wavesgrey_master.jpg',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_wavespurple',
      label: 'Waves Purple',
      assetPath: 'assets/images/backgrounds/dark/wavespurple.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_wavespurple2',
      label: 'Waves Purple 2',
      assetPath: 'assets/images/backgrounds/dark/wavespurple2.png',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'dark_wavespurple2_master',
      label: 'Waves Purple 2 Master',
      assetPath: 'assets/images/backgrounds/dark/wavespurple2_master.jpg',
      brightness: Brightness.dark,
      accents: _darkAccents,
    ),
    BackgroundChoice(
      id: 'light_background1',
      label: 'Cloud Marble',
      assetPath: 'assets/images/backgrounds/light/background1.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_clouds',
      label: 'Clouds',
      assetPath: 'assets/images/backgrounds/light/clouds.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_marble_web',
      label: 'Marble Web',
      assetPath: 'assets/images/backgrounds/light/marble_background_web.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_marmorwb',
      label: 'Marmor White Blue',
      assetPath: 'assets/images/backgrounds/light/marmorwb.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_marmorwg',
      label: 'Marmor White Green',
      assetPath: 'assets/images/backgrounds/light/marmorwg.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_marmorws',
      label: 'Marmor White Stone',
      assetPath: 'assets/images/backgrounds/light/marmorws.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_wavesbeige',
      label: 'Waves Beige',
      assetPath: 'assets/images/backgrounds/light/wavesbeige.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_waveswhite',
      label: 'Waves White',
      assetPath: 'assets/images/backgrounds/light/waveswhite.png',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
    BackgroundChoice(
      id: 'light_waveswhite_master',
      label: 'Waves White Master',
      assetPath: 'assets/images/backgrounds/light/waveswhite_master.jpg',
      brightness: Brightness.light,
      accents: _lightAccents,
    ),
  ];

  BackgroundChoice _selectedBackground;
  AccentChoice _accent;
  double _fontScale = 1.0;

  BackgroundChoice get selectedBackground => _selectedBackground;
  AccentChoice get accent => _accent;
  double get fontScale => _fontScale;
  bool get isDarkMode => _selectedBackground.isDark;

  static List<BackgroundChoice> choicesForBrightness(Brightness brightness) {
    return backgroundChoices
        .where((choice) => choice.brightness == brightness)
        .toList();
  }

  void setBackground(BackgroundChoice choice) {
    _selectedBackground = choice;
    if (!choice.accents.contains(_accent)) {
      _accent = choice.accents.first;
    }
    notifyListeners();
    _queuePersistSettings();
  }

  void setAccent(AccentChoice accent) {
    _accent = accent;
    notifyListeners();
    _queuePersistSettings();
  }

  void setFontScale(double scale) {
    _fontScale = scale.clamp(0.85, 1.35);
    notifyListeners();
    _queuePersistSettings();
  }

  Future<void> loadPersistedSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final storedBackgroundId = prefs.getString(_backgroundIdKey);
    final storedAccentLabel = prefs.getString(_accentLabelKey);
    final storedFontScale = prefs.getDouble(_fontScaleKey);

    if (storedBackgroundId != null) {
      final matchingBackground = backgroundChoices.where((choice) {
        return choice.id == storedBackgroundId;
      });
      if (matchingBackground.isNotEmpty) {
        _selectedBackground = matchingBackground.first;
      }
    }

    if (storedAccentLabel != null) {
      final matchingAccent = _selectedBackground.accents.where((choice) {
        return choice.label == storedAccentLabel;
      });
      if (matchingAccent.isNotEmpty) {
        _accent = matchingAccent.first;
      } else {
        _accent = _selectedBackground.accents.first;
      }
    } else if (!_selectedBackground.accents.contains(_accent)) {
      _accent = _selectedBackground.accents.first;
    }

    if (storedFontScale != null) {
      _fontScale = storedFontScale.clamp(0.85, 1.35);
    }

    notifyListeners();
  }

  void _queuePersistSettings() {
    _settingsSaveChain = _settingsSaveChain.then((_) {
      return _writeSettingsToStorage();
    }).catchError((Object e) {});
  }

  Future<void> _writeSettingsToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backgroundIdKey, _selectedBackground.id);
    await prefs.setString(_accentLabelKey, _accent.label);
    await prefs.setDouble(_fontScaleKey, _fontScale);
  }

  Future<void> flushPendingPersistence() => _settingsSaveChain;

  ThemeData buildTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _accent.color,
      brightness: _selectedBackground.brightness,
    );

    final foreground = _selectedBackground.isDark
        ? Colors.white
        : Colors.black87;
    final glassColor = _selectedBackground.isDark
        ? const Color(0xB3121212)
        : const Color(0xCCFFFFFF);
    final borderColor = _selectedBackground.isDark
        ? const Color(0x33FFFFFF)
        : const Color(0x22000000);

    final compactTextTheme = Typography.material2021().black.apply(
      bodyColor: foreground,
      displayColor: foreground,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      scaffoldBackgroundColor: Colors.transparent,
      dividerColor: borderColor,
      appBarTheme: AppBarTheme(
        toolbarHeight: 52,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: glassColor,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: compactTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
      cardTheme: CardThemeData(
        color: glassColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: glassColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: compactTextTheme,
      listTileTheme: const ListTileThemeData(
        dense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        minVerticalPadding: 0,
      ),
      chipTheme: ChipThemeData(
        labelStyle: compactTextTheme.labelMedium,
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          textStyle: compactTextTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          textStyle: compactTextTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          textStyle: compactTextTheme.labelLarge,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedLabelStyle: compactTextTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: compactTextTheme.labelSmall,
        selectedIconTheme: const IconThemeData(size: 22),
        unselectedIconTheme: const IconThemeData(size: 20),
      ),
      iconTheme: IconThemeData(color: foreground.withValues(alpha: 0.9)),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: glassColor,
        modalBackgroundColor: glassColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _selectedBackground.isDark
            ? const Color(0x22000000)
            : const Color(0x14FFFFFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
      ),
    );
  }
}

class AppUiScope extends InheritedNotifier<AppUiSettings> {
  const AppUiScope({
    super.key,
    required AppUiSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static AppUiSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppUiScope>();
    assert(scope != null, 'AppUiScope wurde nicht gefunden.');
    return scope!.notifier!;
  }
}

class AppBackgroundLayer extends StatelessWidget {
  const AppBackgroundLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settings = AppUiScope.of(context);
    final overlay = settings.isDarkMode
        ? const LinearGradient(
            colors: [Color(0xC8000000), Color(0xA60A0A0A), Color(0xD2000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
        : const LinearGradient(
            colors: [Color(0xAAFFFFFF), Color(0x88FFFFFF), Color(0xBBFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            settings.selectedBackground.assetPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1F1F1F), Color(0xFF0D0D0D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white70,
                  ),
                ),
              );
            },
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: overlay),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
