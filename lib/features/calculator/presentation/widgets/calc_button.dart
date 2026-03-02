// lib/features/calculator/presentation/widgets/calc_button.dart

import 'package:flutter/material.dart';

enum ButtonType { number, operator, special, equals }

class CalcButton extends StatefulWidget {
  final String label;
  final ButtonType type;
  final bool isWide;
  final VoidCallback onTap;

  const CalcButton({
    super.key,
    required this.label,
    required this.type,
    required this.onTap,
    this.isWide = false,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _bgColor {
    switch (widget.type) {
      case ButtonType.special:
        return const Color(0xFF2D2D3F);
      case ButtonType.operator:
        return const Color(0xFF6C63FF);
      case ButtonType.equals:
        return const Color(0xFF00D4AA);
      case ButtonType.number:
        return const Color(0xFF1E1E2E);
    }
  }

  Color get _textColor {
    switch (widget.type) {
      case ButtonType.special:
        return const Color(0xFF9D9DB8);
      case ButtonType.operator:
        return Colors.white;
      case ButtonType.equals:
        return const Color(0xFF0A0A14);
      case ButtonType.number:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.type == ButtonType.equals
                    ? const Color(0xFF00D4AA).withOpacity(0.3)
                    : widget.type == ButtonType.operator
                        ? const Color(0xFF6C63FF).withOpacity(0.3)
                        : Colors.black.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(
                color: _textColor,
                fontSize: widget.label.length > 1 ? 18 : 22,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
