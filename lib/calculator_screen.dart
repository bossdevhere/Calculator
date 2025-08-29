import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

// Define a callback for theme changes
typedef ThemeChangeCallback = void Function(ThemeMode themeMode);

class CalculatorScreen extends StatefulWidget {
  final ThemeChangeCallback onThemeChanged;

  const CalculatorScreen({super.key, required this.onThemeChanged});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '0';
  bool _isDarkMode = false;
  bool _isScientificMode = false;

  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'AC') {
        _expression = '';
        _result = '0';
      } else if (buttonText == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (buttonText == '=') {
        try {
          String finalExpression = _expression;
          finalExpression = finalExpression.replaceAll('×', '*');
          finalExpression = finalExpression.replaceAll('÷', '/');
          finalExpression = finalExpression.replaceAll('%', '/100');
          finalExpression = finalExpression.replaceAll('sin', 'sin(');
          finalExpression = finalExpression.replaceAll('cos', 'cos(');
          finalExpression = finalExpression.replaceAll('tan', 'tan(');
          finalExpression = finalExpression.replaceAll('log', 'log(');

          // Add closing parenthesis if needed
          if (finalExpression.contains('(') && !finalExpression.contains(')')) {
            finalExpression += ')';
          }

          Parser p = Parser();
          Expression exp = p.parse(finalExpression);
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);
          _result = eval.toStringAsFixed(
            eval.truncateToDouble() == eval ? 0 : 4,
          );
        } catch (e) {
          _result = 'Error';
        }
      } else {
        if (_result != '0' && _expression == '') {
          // Start new calculation after getting a result
          if (['+', '−', '×', '÷', '%'].contains(buttonText)) {
            _expression = _result + buttonText;
          } else {
            _result = '0';
            _expression = buttonText;
          }
        } else {
          _expression += buttonText;
        }
      }
    });
  }

  Widget _buildButton(
    String buttonText, {
    Color? textColor,
    Color? backgroundColor,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: ElevatedButton(
          style:
              ElevatedButton.styleFrom(
                backgroundColor:
                    backgroundColor ??
                    (_isDarkMode
                        ? const Color(0xFF2E2F38)
                        : const Color(0xFFFFFFFF)),
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(20),
              ).copyWith(
                overlayColor: WidgetStateProperty.all(
                  Colors.white.withOpacity(0.1),
                ),
              ),
          onPressed: () => _buttonPressed(buttonText),
          child: Text(
            buttonText,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color:
                  textColor ??
                  (_isDarkMode ? Colors.white : const Color(0xFF3A3A3A)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine current theme
    final brightness = Theme.of(context).brightness;
    _isDarkMode = brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // --- Display Area ---
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _expression,
                        style: TextStyle(
                          fontSize: 32,
                          color: _isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _result,
                        style: TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.bold,
                          color: _isDarkMode ? Colors.white : Colors.black,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- Theme Toggle ---
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 10.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      _isScientificMode ? Icons.apps : Icons.science_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        _isScientificMode = !_isScientificMode;
                      });
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _isDarkMode
                          ? const Color(0xFF2E2F38)
                          : const Color(0xFFF4F5F5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.wb_sunny_outlined),
                          color: _isDarkMode
                              ? Colors.white54
                              : Theme.of(context).primaryColor,
                          onPressed: () =>
                              widget.onThemeChanged(ThemeMode.light),
                        ),
                        IconButton(
                          icon: const Icon(Icons.nightlight_round_outlined),
                          color: _isDarkMode
                              ? Theme.of(context).primaryColor
                              : Colors.black54,
                          onPressed: () =>
                              widget.onThemeChanged(ThemeMode.dark),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // --- Buttons Area ---
            Expanded(
              flex: _isScientificMode ? 4 : 3,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _buildRow([
                            'AC',
                            '⌫',
                            '%',
                            '÷',
                          ], textColor: const Color(0xFF83D4A3)),
                          _buildRow([
                            '7',
                            '8',
                            '9',
                            '×',
                          ], textColor: const Color(0xFFE57A7A)),
                          _buildRow([
                            '4',
                            '5',
                            '6',
                            '−',
                          ], textColor: const Color(0xFFE57A7A)),
                          _buildRow([
                            '1',
                            '2',
                            '3',
                            '+',
                          ], textColor: const Color(0xFFE57A7A)),
                          _buildRow([
                            '00',
                            '0',
                            '.',
                            '=',
                          ], textColor: const Color(0xFFE57A7A)),
                        ],
                      ),
                    ),
                    if (_isScientificMode)
                      Expanded(
                        flex: 1,
                        child: Column(
                          children: [
                            _buildButton(
                              'sin',
                              textColor: const Color(0xFF83D4A3),
                            ),
                            _buildButton(
                              'cos',
                              textColor: const Color(0xFF83D4A3),
                            ),
                            _buildButton(
                              'tan',
                              textColor: const Color(0xFF83D4A3),
                            ),
                            _buildButton(
                              'log',
                              textColor: const Color(0xFF83D4A3),
                            ),
                            _buildButton(
                              '^',
                              textColor: const Color(0xFF83D4A3),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> buttons, {Color? textColor}) {
    Color? getTextColor(String btn) {
      if (['÷', '×', '−', '+', '='].contains(btn))
        return const Color(0xFFE57A7A);
      if (['AC', '⌫', '%'].contains(btn)) return const Color(0xFF83D4A3);
      return _isDarkMode ? Colors.white : Colors.black;
    }

    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: buttons
            .map((btn) => _buildButton(btn, textColor: getTextColor(btn)))
            .toList(),
      ),
    );
  }
}
