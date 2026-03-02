// lib/features/calculator/presentation/widgets/calculator_display.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CalculatorDisplay extends StatelessWidget {
  final String display;
  final String expression;
  final bool hasError;

  const CalculatorDisplay({
    super.key,
    required this.display,
    required this.expression,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final displaySize = display.length > 9
        ? 36.0
        : display.length > 6
            ? 48.0
            : 64.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      alignment: Alignment.bottomRight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Expression row
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              expression,
              key: ValueKey(expression),
              style: GoogleFonts.spaceMono(
                fontSize: 16,
                color: const Color(0xFF6B6B8A),
                fontWeight: FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 8),
          // Main display
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (child, animation) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.2),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Text(
              display,
              key: ValueKey(display),
              style: GoogleFonts.spaceMono(
                fontSize: displaySize,
                color: hasError
                    ? const Color(0xFFFF6B6B)
                    : Colors.white,
                fontWeight: FontWeight.w300,
                letterSpacing: -1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
