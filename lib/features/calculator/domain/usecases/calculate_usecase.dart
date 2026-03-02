// lib/features/calculator/domain/usecases/calculate_usecase.dart

class CalculateUseCase {
  /// Evaluates a mathematical expression string and returns the result.
  double execute(String expression) {
    final sanitized = expression.trim();
    if (sanitized.isEmpty) return 0;

    return _evaluate(sanitized);
  }

  double _evaluate(String expr) {
    // Handle addition and subtraction (lowest precedence)
    int i = expr.length - 1;
    int parenDepth = 0;

    while (i >= 0) {
      final ch = expr[i];
      if (ch == ')') parenDepth++;
      if (ch == '(') parenDepth--;

      if (parenDepth == 0 && (ch == '+' || (ch == '-' && i > 0))) {
        // Make sure it's not a unary minus
        final prev = expr[i - 1];
        if (ch == '-' && (prev == '*' || prev == '/' || prev == '(')) {
          i--;
          continue;
        }
        final left = expr.substring(0, i);
        final right = expr.substring(i + 1);
        if (left.isNotEmpty) {
          if (ch == '+') return _evaluate(left) + _evaluate(right);
          if (ch == '-') return _evaluate(left) - _evaluate(right);
        }
      }
      i--;
    }

    // Handle multiplication and division
    i = expr.length - 1;
    parenDepth = 0;
    while (i >= 0) {
      final ch = expr[i];
      if (ch == ')') parenDepth++;
      if (ch == '(') parenDepth--;
      if (parenDepth == 0 && (ch == '*' || ch == '/')) {
        final left = expr.substring(0, i);
        final right = expr.substring(i + 1);
        if (ch == '*') return _evaluate(left) * _evaluate(right);
        if (ch == '/') {
          final divisor = _evaluate(right);
          if (divisor == 0) throw Exception('Division by zero');
          return _evaluate(left) / divisor;
        }
      }
      i--;
    }

    // Handle parentheses
    if (expr.startsWith('(') && expr.endsWith(')')) {
      return _evaluate(expr.substring(1, expr.length - 1));
    }

    // Handle percentage
    if (expr.endsWith('%')) {
      return _evaluate(expr.substring(0, expr.length - 1)) / 100;
    }

    // Handle unary minus
    if (expr.startsWith('-')) {
      return -_evaluate(expr.substring(1));
    }

    return double.parse(expr);
  }
}
