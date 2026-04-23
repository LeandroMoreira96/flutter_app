import 'dart:math' as math;

import 'package:app/ui/app_ui_settings.dart';
import 'package:flutter/material.dart';

const Map<int, List<List<int>>> dotPositionsForEachDiceFace = {
  1: [
    [1, 1],
  ],
  2: [
    [0, 0],
    [2, 2],
  ],
  3: [
    [0, 0],
    [1, 1],
    [2, 2],
  ],
  4: [
    [0, 0],
    [0, 2],
    [2, 0],
    [2, 2],
  ],
  5: [
    [0, 0],
    [0, 2],
    [1, 1],
    [2, 0],
    [2, 2],
  ],
  6: [
    [0, 0],
    [0, 2],
    [1, 0],
    [1, 2],
    [2, 0],
    [2, 2],
  ],
};

class RollTheDicePage extends StatefulWidget {
  const RollTheDicePage({super.key});

  @override
  State<RollTheDicePage> createState() {
    return DiceScreenState();
  }
}

class DiceScreenState extends State<RollTheDicePage>
    with SingleTickerProviderStateMixin {
  int savedDiceResult = 1;
  final math.Random randomGeneratorForNumbers = math.Random();
  int newDiceResultBeforeAnimationEnds = 1;
  late final AnimationController animationControllerForDiceRoll;

  @override
  void initState() {
    super.initState();
    animationControllerForDiceRoll = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..addStatusListener(onDiceAnimationStatusChanged);
  }

  void onDiceAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      setState(() => savedDiceResult = newDiceResultBeforeAnimationEnds);
      animationControllerForDiceRoll.reset();
    }
  }

  int get numberToPaintOnDiceRightNow {
    if (!animationControllerForDiceRoll.isAnimating) {
      return savedDiceResult;
    }
    final animationProgressFromZeroToOne = animationControllerForDiceRoll.value;
    if (animationProgressFromZeroToOne >= 0.88) {
      return newDiceResultBeforeAnimationEnds;
    }
    final stepNumberWhileSpinning = (animationProgressFromZeroToOne * 26)
        .floor();
    return stepNumberWhileSpinning % 6 + 1;
  }

  bool dotBelongsHereForCurrentFace(int rowIndex, int columnIndex) {
    final faceValue = numberToPaintOnDiceRightNow;
    final listOfPositions = dotPositionsForEachDiceFace[faceValue]!;
    for (final onePosition in listOfPositions) {
      if (onePosition[0] == rowIndex && onePosition[1] == columnIndex) {
        return true;
      }
    }
    return false;
  }

  void startNewDiceRoll() {
    if (animationControllerForDiceRoll.isAnimating) {
      return;
    }
    newDiceResultBeforeAnimationEnds = randomGeneratorForNumbers.nextInt(6) + 1;
    animationControllerForDiceRoll.forward(from: 0);
  }

  Widget buildOneHorizontalRowOfTheDice(
    int rowIndex,
    ColorScheme colorsFromAppTheme,
  ) {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: buildOneCellDotOrEmpty(
              rowIndex,
              0,
              colorsFromAppTheme,
            ),
          ),
          Expanded(
            child: buildOneCellDotOrEmpty(
              rowIndex,
              1,
              colorsFromAppTheme,
            ),
          ),
          Expanded(
            child: buildOneCellDotOrEmpty(
              rowIndex,
              2,
              colorsFromAppTheme,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOneCellDotOrEmpty(
    int rowIndex,
    int columnIndex,
    ColorScheme colorsFromAppTheme,
  ) {
    if (!dotBelongsHereForCurrentFace(rowIndex, columnIndex)) {
      return const SizedBox.shrink();
    }
    return Center(
      child: Container(
      width: 14,
      height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorsFromAppTheme.primary,
        ),
      ),
    );
  }

  Widget buildWhiteSquareWithAllDots(ColorScheme colorsFromAppTheme) {
    return Container(
      width: 144,
      height: 144,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFFF7F4FC),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: colorsFromAppTheme.primary.withValues(alpha: 0.55),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            buildOneHorizontalRowOfTheDice(0, colorsFromAppTheme),
            buildOneHorizontalRowOfTheDice(1, colorsFromAppTheme),
            buildOneHorizontalRowOfTheDice(2, colorsFromAppTheme),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    animationControllerForDiceRoll.removeStatusListener(
      onDiceAnimationStatusChanged,
    );
    animationControllerForDiceRoll.dispose();
    super.dispose();
  }

  Widget buildButtonWuerfelnFromFlutterLibrary(ColorScheme colorsFromAppTheme) {
    return ElevatedButton(
      onPressed: startNewDiceRoll,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: colorsFromAppTheme.primary,
      ),
      child: const Text(
        'Würfeln',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorsFromAppTheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Zurück',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Würfel'),
      ),
      body: AppBackgroundLayer(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: animationControllerForDiceRoll,
                      builder: (context, unusedChildParameter) {
                        final animationProgressFromZeroToOne =
                            animationControllerForDiceRoll.value;
                        final angleForWobble =
                            math.sin(
                              animationProgressFromZeroToOne * math.pi * 11,
                            ) *
                            0.22 *
                            (1.0 - animationProgressFromZeroToOne * 0.35);
                        final scaleForSmallPulse =
                            1.0 +
                            0.08 *
                                math.sin(
                                  animationProgressFromZeroToOne * math.pi * 7,
                                ) *
                                (1.0 - animationProgressFromZeroToOne);
                        return Transform.rotate(
                          angle: angleForWobble,
                          child: Transform.scale(
                            scale: scaleForSmallPulse,
                            child: buildWhiteSquareWithAllDots(
                              colorsFromAppTheme,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  ListenableBuilder(
                    listenable: animationControllerForDiceRoll,
                    builder: (context, unusedChildParameter) {
                      return Text(
                        animationControllerForDiceRoll.isAnimating
                            ? 'Wird gewürfelt …'
                            : 'Aktueller Wert: $savedDiceResult',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.92),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Würfeln, Würfeln, Würfeln!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 18),
                  buildButtonWuerfelnFromFlutterLibrary(colorsFromAppTheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
