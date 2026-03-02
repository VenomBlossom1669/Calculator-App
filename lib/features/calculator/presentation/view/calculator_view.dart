// lib/features/calculator/presentation/view/calculator_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodel/calculator_viewmodel.dart';
import '../widgets/calc_button.dart';
import '../widgets/calculator_display.dart';

class CalculatorView extends ConsumerWidget {
  const CalculatorView({super.key});

  static const _buttons = [
    ['AC', '+/-', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['0', '.', '⌫', '='],
  ];

  ButtonType _typeFor(String label) {
    if (['AC', '+/-', '%', '⌫'].contains(label)) return ButtonType.special;
    if (['÷', '×', '-', '+'].contains(label)) return ButtonType.operator;
    if (label == '=') return ButtonType.equals;
    return ButtonType.number;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calculatorViewModelProvider);
    final vm = ref.read(calculatorViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A14),
      body: SafeArea(
        child: Column(
          children: [
            // Display
            Expanded(
              flex: 2,
              child: CalculatorDisplay(
                display: state.display,
                expression: state.expression,
                hasError: state.hasError,
              ),
            ),

            // Divider with glow
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFF6C63FF).withOpacity(0.5),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Buttons
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: _buttons.map((row) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: row.map((label) {
                            final isWide = false;
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: CalcButton(
                                  label: label,
                                  type: _typeFor(label),
                                  isWide: isWide,
                                  onTap: () => vm.onButton(label),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
