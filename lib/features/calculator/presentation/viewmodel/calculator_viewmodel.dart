// lib/features/calculator/presentation/viewmodel/calculator_viewmodel.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/calculator_state.dart';
import '../../domain/usecases/calculate_usecase.dart';

final calculatorViewModelProvider =
    NotifierProvider<CalculatorViewModel, CalculatorState>(
  CalculatorViewModel.new,
);

class CalculatorViewModel extends Notifier<CalculatorState> {
  late final CalculateUseCase _calculateUseCase;

  // Internal tracking
  String _currentInput = '';
  String _operator = '';
  String _previousInput = '';
  bool _justCalculated = false;

  @override
  CalculatorState build() {
    _calculateUseCase = CalculateUseCase();
    return const CalculatorState();
  }

  void onButton(String value) {
    switch (value) {
      case 'AC':
        _clear();
      case '⌫':
        _backspace();
      case '%':
        _percent();
      case '+':
      case '-':
      case '×':
      case '÷':
        _setOperator(value);
      case '=':
        _calculate();
      case '.':
        _addDecimal();
      case '+/-':
        _toggleSign();
      default:
        _addDigit(value);
    }
  }

  void _clear() {
    _currentInput = '';
    _operator = '';
    _previousInput = '';
    _justCalculated = false;
    state = const CalculatorState(display: '0', expression: '');
  }

  void _backspace() {
    if (_justCalculated) return;
    if (_currentInput.isNotEmpty) {
      _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      state = state.copyWith(
        display: _currentInput.isEmpty ? '0' : _currentInput,
      );
    }
  }

  void _addDigit(String digit) {
    if (_justCalculated) {
      _currentInput = '';
      _justCalculated = false;
    }
    if (_currentInput == '0' && digit != '.') {
      _currentInput = digit;
    } else {
      _currentInput += digit;
    }
    state = state.copyWith(
      display: _currentInput,
      expression: _buildExpression(),
    );
  }

  void _addDecimal() {
    if (_justCalculated) {
      _currentInput = '0';
      _justCalculated = false;
    }
    if (!_currentInput.contains('.')) {
      _currentInput = _currentInput.isEmpty ? '0.' : '$_currentInput.';
      state = state.copyWith(display: _currentInput);
    }
  }

  void _toggleSign() {
    if (_currentInput.isEmpty) return;
    if (_currentInput.startsWith('-')) {
      _currentInput = _currentInput.substring(1);
    } else {
      _currentInput = '-$_currentInput';
    }
    state = state.copyWith(display: _currentInput);
  }

  void _percent() {
    if (_currentInput.isEmpty) return;
    final value = double.tryParse(_currentInput) ?? 0;
    _currentInput = _formatResult(value / 100);
    state = state.copyWith(display: _currentInput);
  }

  void _setOperator(String op) {
    if (_currentInput.isNotEmpty) {
      if (_previousInput.isNotEmpty && !_justCalculated) {
        _calculate(updateOnly: true);
      } else {
        _previousInput = _currentInput;
      }
      _currentInput = '';
    }
    _operator = op;
    _justCalculated = false;
    state = state.copyWith(expression: _buildExpression());
  }

  void _calculate({bool updateOnly = false}) {
    if (_previousInput.isEmpty || _operator.isEmpty || _currentInput.isEmpty) {
      return;
    }

    final mathOp = _operator == '×'
        ? '*'
        : _operator == '÷'
            ? '/'
            : _operator;
    final expression = '$_previousInput$mathOp$_currentInput';

    try {
      final result = _calculateUseCase.execute(expression);
      final formatted = _formatResult(result);

      final displayExpr = '$_previousInput $_operator $_currentInput${updateOnly ? '' : ' ='}';

      if (!updateOnly) {
        _previousInput = formatted;
        _currentInput = formatted;
        _operator = '';
        _justCalculated = true;
        state = CalculatorState(display: formatted, expression: displayExpr);
      } else {
        _previousInput = formatted;
        state = state.copyWith(expression: _buildExpression());
      }
    } catch (e) {
      state = const CalculatorState(
        display: 'Error',
        expression: '',
        hasError: true,
      );
      _clear();
    }
  }

  String _buildExpression() {
    if (_previousInput.isEmpty && _operator.isEmpty) return _currentInput;
    if (_operator.isNotEmpty && _currentInput.isEmpty) {
      return '$_previousInput $_operator';
    }
    return '$_previousInput $_operator $_currentInput';
  }

  String _formatResult(double result) {
    if (result == result.truncateToDouble()) {
      final intVal = result.toInt();
      return intVal.toString();
    }
    // Limit decimal places
    String str = result.toStringAsFixed(10);
    str = str.replaceAll(RegExp(r'0+$'), '');
    str = str.replaceAll(RegExp(r'\.$'), '');
    return str;
  }
}
