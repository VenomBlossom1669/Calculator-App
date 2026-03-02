// lib/features/calculator/domain/entities/calculator_state.dart

class CalculatorState {
  final String display;
  final String expression;
  final bool hasError;

  const CalculatorState({
    this.display = '0',
    this.expression = '',
    this.hasError = false,
  });

  CalculatorState copyWith({
    String? display,
    String? expression,
    bool? hasError,
  }) {
    return CalculatorState(
      display: display ?? this.display,
      expression: expression ?? this.expression,
      hasError: hasError ?? this.hasError,
    );
  }
}
