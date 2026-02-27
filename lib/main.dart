import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: false),
      home: const CalculatorScreen(),
    );
  }
}

// Main calculator screen with state management for display, equation, and logic handling.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}
// Structure same as the example, but one more top line to show the equation.
class _CalculatorScreenState extends State<CalculatorScreen> {
  // Bottom line (current entry/result)
  String _display = '0';

  // Top line (equation preview)
  String _equation = '';

  double? _first;
  String? _op;

  bool _startNewNumber = true;
  bool _error = false;

  // ALL Logic operations and state updates for the calculator.
  // Three middleware functions for error handling and clearing state
  void _setError(String message) {
    setState(() {
      _display = message;
      _equation = '';
      _first = null;
      _op = null;
      _startNewNumber = true;
      _error = true;
    });
  }

  void _allClear() {
    setState(() {
      _display = '0';
      _equation = '';
      _first = null;
      _op = null;
      _startNewNumber = true;
      _error = false;
    });
  }

  void _clearEntry() {
    setState(() {
      _display = '0';
      _startNewNumber = true;
      _error = false;
    });
  }
  // These functions handle p formatting numbers, input, sign, percentage, operators, and equals
  double? _parseDisplay() => double.tryParse(_display);

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.roundToDouble()) return value.toInt().toString();

    // readable precision (like screenshot)
    final s = value.toStringAsPrecision(10);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _inputDigit(String d) {
    if (_error) _allClear();

    setState(() {
      if (_startNewNumber) {
        _display = d;
        _startNewNumber = false;
      } else {
        if (_display == '0') {
          _display = d;
        } else {
          if (_display.length < 14) _display += d;
        }
      }
    });
  }

  void _inputDot() {
    if (_error) _allClear();

    setState(() {
      if (_startNewNumber) {
        _display = '0.';
        _startNewNumber = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _toggleSign() {
    if (_error) return;
    final v = _parseDisplay();
    if (v == null) return;

    setState(() {
      _display = _formatNumber(-v);
      _startNewNumber = false;
    });
  }

  void _percent() {
    if (_error) return;
    final v = _parseDisplay();
    if (v == null) return;

    setState(() {
      _display = _formatNumber(v / 100.0);
      _startNewNumber = false;
    });
  }

  void _inputOperator(String op) {
    if (_error) return;

    final current = _parseDisplay();
    if (current == null) {
      _setError('Error');
      return;
    }

    setState(() {
      // chain compute if needed
      if (_first != null && _op != null && !_startNewNumber) {
        final r = _compute(_first!, current, _op!);
        if (r == null) return;
        _first = r;
        _display = _formatNumber(r);
      } else {
        _first = current;
      }

      _op = op;
      _startNewNumber = true;

      _equation = '${_formatNumber(_first!)} $op';
    });
  }

  void _equals() {
    if (_error) return;

    if (_first == null || _op == null) {
      _setError('Incomplete');
      return;
    }

    final second = _parseDisplay();
    if (second == null) {
      _setError('Error');
      return;
    }

    setState(() {
      _equation = '${_formatNumber(_first!)} ${_op!} ${_formatNumber(second)}';
    });

    final r = _compute(_first!, second, _op!);
    if (r == null) return;

    setState(() {
      _display = _formatNumber(r);
      _first = null;
      _op = null;
      _startNewNumber = true;
    });
  }
  // logic for computing result based on operator (with error handling for divide by zero)
  double? _compute(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) {
          _setError('Divide by 0');
          return null;
        }
        return a / b;
      default:
        _setError('Error');
        return null;
    }
  }

  // UI BUILD with responsive card size, fixed screen height, 
  // and 5 rows of buttons with spacing, animation on buttons, and ombre gradients.
  @override
  Widget build(BuildContext context) {
    // media query for responsive sizing
    final size = MediaQuery.of(context).size;

    // display size for the calculator 
    final cardWidth = min(size.width * 0.86, 360.0);
    final cardHeight = min(size.height * 0.86, 640.0);

    final isAC = (_display == '0' && _first == null && _op == null && !_error);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.grey.shade900,
                  const Color(0xFF1C2430),
                  const Color(0xFF121820),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.30),
                  blurRadius: 35,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              children: [
                // screen area of the calulator
                CalcScreen(
                  equation: _equation,
                  value: _display,
                  isError: _error,
                ),

                const SizedBox(height: 18),

                // Button grid area with 5 rows (AC ± % ÷, 7 8 9 ×, 4 5 6 -, 1 2 3 +, and wide 0 . =)
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            CalcButton(
                              label: isAC ? 'AC' : 'C',
                              variant: ButtonVariant.utility,
                              onTap: isAC ? _allClear : _clearEntry,
                            ),
                            CalcButton(
                              label: '±',
                              variant: ButtonVariant.utility,
                              onTap: _toggleSign,
                            ),
                            CalcButton(
                              label: '%',
                              variant: ButtonVariant.utility,
                              onTap: _percent,
                            ),
                            CalcButton(
                              label: '÷',
                              variant: ButtonVariant.op,
                              onTap: () => _inputOperator('÷'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            CalcButton(label: '7', onTap: () => _inputDigit('7')),
                            CalcButton(label: '8', onTap: () => _inputDigit('8')),
                            CalcButton(label: '9', onTap: () => _inputDigit('9')),
                            CalcButton(
                              label: '×',
                              variant: ButtonVariant.op,
                              onTap: () => _inputOperator('×'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            CalcButton(label: '4', onTap: () => _inputDigit('4')),
                            CalcButton(label: '5', onTap: () => _inputDigit('5')),
                            CalcButton(label: '6', onTap: () => _inputDigit('6')),
                            CalcButton(
                              label: '-',
                              variant: ButtonVariant.op,
                              onTap: () => _inputOperator('-'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            CalcButton(label: '1', onTap: () => _inputDigit('1')),
                            CalcButton(label: '2', onTap: () => _inputDigit('2')),
                            CalcButton(label: '3', onTap: () => _inputDigit('3')),
                            CalcButton(
                              label: '+',
                              variant: ButtonVariant.op,
                              onTap: () => _inputOperator('+'),
                            ),
                          ],
                        ),
                      ),

                      // ✅ Bottom row (wide 0 exactly like screenshot)
                      Expanded(
                        child: Row(
                          children: [
                            CalcButton(
                              label: '0',
                              wide: true,
                              onTap: () => _inputDigit('0'),
                            ),
                            CalcButton(label: '.', onTap: _inputDot),
                            CalcButton(
                              label: '=',
                              variant: ButtonVariant.op,
                              onTap: _equals,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Screen widget with equation preview and main display
class CalcScreen extends StatelessWidget {
  final String equation;
  final String value;
  final bool isError;

  const CalcScreen({
    super.key,
    required this.equation,
    required this.value,
    required this.isError,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, 
      height: 130, 
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2230), Color(0xFF0F1621)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.40),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            equation.isEmpty ? ' ' : equation,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 15,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.6,
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: TextStyle(
                color: isError ? Colors.orangeAccent : const Color(0xFF6EF0A6),
                fontSize: 48,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//  Button widget (hover lift + ombre ops) with variants for numbers, operators, and utilities (AC ± %)
enum ButtonVariant { number, op, utility }

class CalcButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool wide;
  final ButtonVariant variant;

  const CalcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.wide = false,
    this.variant = ButtonVariant.number,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = _backgroundFor(widget.variant);

    // hover lift for web/desktop
    final lift = _pressed ? 0.0 : (_hover ? -6.0 : 0.0);

    return Expanded(
      flex: widget.wide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(8), 
        child: MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, lift, 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: bg,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(_hover ? 0.38 : 0.26),
                    blurRadius: _hover ? 18 : 12,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  // Background gradients based on button variant 
  LinearGradient _backgroundFor(ButtonVariant v) {
    switch (v) {
      case ButtonVariant.op:
        // ✅ purple ombre like screenshot
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7B7CFF),
            Color(0xFF6B62F2),
            Color(0xFF5A3CCF),
          ],
        );

      case ButtonVariant.utility:
        // ✅ lighter purple utilities (C ± %)
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7B7CFF).withOpacity(0.70),
            const Color(0xFF6B62F2).withOpacity(0.70),
            const Color(0xFF5A3CCF).withOpacity(0.70),
          ],
        );

      case ButtonVariant.number:
      default:
        // ✅ pillowy grey numbers
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF455366), Color(0xFF2D3847)],
        );
    }
  }
}