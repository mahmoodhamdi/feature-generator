/// Console utilities for colored and formatted output.
library;

import 'dart:io';

/// ANSI color codes for terminal output.
class AnsiColors {
  static const String reset = '\x1B[0m';
  static const String bold = '\x1B[1m';
  static const String dim = '\x1B[2m';

  // Regular colors
  static const String red = '\x1B[31m';
  static const String green = '\x1B[32m';
  static const String yellow = '\x1B[33m';
  static const String blue = '\x1B[34m';
  static const String magenta = '\x1B[35m';
  static const String cyan = '\x1B[36m';
  static const String white = '\x1B[37m';

  // Bright colors
  static const String brightRed = '\x1B[91m';
  static const String brightGreen = '\x1B[92m';
  static const String brightYellow = '\x1B[93m';
  static const String brightBlue = '\x1B[94m';
  static const String brightMagenta = '\x1B[95m';
  static const String brightCyan = '\x1B[96m';

  // Background colors
  static const String bgGreen = '\x1B[42m';
  static const String bgRed = '\x1B[41m';
  static const String bgYellow = '\x1B[43m';
  static const String bgBlue = '\x1B[44m';
}

/// Console helper for formatted output.
class Console {
  static bool _useColors = true;

  /// Disable colors (for non-TTY environments).
  static void disableColors() => _useColors = false;

  /// Enable colors.
  static void enableColors() => _useColors = true;

  static String _colorize(String text, String color) {
    if (!_useColors) return text;
    return '$color$text${AnsiColors.reset}';
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Status Messages
  // ══════════════════════════════════════════════════════════════════════════

  /// Print success message with green checkmark.
  static void success(String message) {
    print(_colorize('  ✓ ', AnsiColors.brightGreen) + message);
  }

  /// Print error message with red X.
  static void error(String message) {
    print(_colorize('  ✗ ', AnsiColors.brightRed) + _colorize(message, AnsiColors.red));
  }

  /// Print warning message with yellow warning sign.
  static void warning(String message) {
    print(_colorize('  ⚠ ', AnsiColors.brightYellow) + _colorize(message, AnsiColors.yellow));
  }

  /// Print info message with blue info icon.
  static void info(String message) {
    print(_colorize('  ℹ ', AnsiColors.brightBlue) + message);
  }

  /// Print a step in progress with arrow.
  static void step(String message) {
    print(_colorize('  → ', AnsiColors.cyan) + message);
  }

  /// Print a sub-item with dot.
  static void item(String message) {
    print(_colorize('    • ', AnsiColors.dim) + message);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Headers & Sections
  // ══════════════════════════════════════════════════════════════════════════

  /// Print the tool banner.
  static void banner() {
    final banner = '''

${_colorize('╔═══════════════════════════════════════════════════════════════╗', AnsiColors.cyan)}
${_colorize('║', AnsiColors.cyan)}  ${_colorize('Flutter Feature Generator', AnsiColors.bold)}${_colorize(' v1.0.0', AnsiColors.dim)}                       ${_colorize('║', AnsiColors.cyan)}
${_colorize('║', AnsiColors.cyan)}  ${_colorize('Clean Architecture Feature Scaffolding Tool', AnsiColors.dim)}                ${_colorize('║', AnsiColors.cyan)}
${_colorize('╚═══════════════════════════════════════════════════════════════╝', AnsiColors.cyan)}
''';
    print(banner);
  }

  /// Print a section header.
  static void section(String title) {
    print('');
    print(_colorize('  ═══ $title ', AnsiColors.brightMagenta) +
        _colorize('═' * (50 - title.length), AnsiColors.dim));
    print('');
  }

  /// Print a subsection header.
  static void subsection(String title) {
    print('');
    print(_colorize('  ─── $title ', AnsiColors.brightCyan) +
        _colorize('─' * (50 - title.length), AnsiColors.dim));
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Progress Indicators
  // ══════════════════════════════════════════════════════════════════════════

  /// Print a progress bar.
  static void progressBar(int current, int total, {String? label}) {
    const barWidth = 40;
    final progress = (current / total * barWidth).round();
    final percentage = (current / total * 100).round();

    final bar = _colorize('█' * progress, AnsiColors.brightGreen) +
        _colorize('░' * (barWidth - progress), AnsiColors.dim);

    final labelText = label != null ? ' $label' : '';
    stdout.write('\r  [$bar] $percentage%$labelText');

    if (current == total) print('');
  }

  /// Print a spinner frame (call in a loop).
  static void spinner(int frame, String message) {
    const spinnerFrames = ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏'];
    final spinnerChar = spinnerFrames[frame % spinnerFrames.length];
    stdout.write('\r  ${_colorize(spinnerChar, AnsiColors.cyan)} $message');
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Tables & Lists
  // ══════════════════════════════════════════════════════════════════════════

  /// Print a key-value pair.
  static void keyValue(String key, String value) {
    print('  ${_colorize(key.padRight(20), AnsiColors.dim)}: $value');
  }

  /// Print a numbered list.
  static void numberedList(List<String> items) {
    for (var i = 0; i < items.length; i++) {
      print('  ${_colorize('${i + 1}.', AnsiColors.cyan)} ${items[i]}');
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Input
  // ══════════════════════════════════════════════════════════════════════════

  /// Prompt for user input.
  static String? prompt(String message, {String? defaultValue}) {
    final defaultText = defaultValue != null ? ' ${_colorize('($defaultValue)', AnsiColors.dim)}' : '';
    stdout.write('  ${_colorize('?', AnsiColors.brightBlue)} $message$defaultText: ');
    final input = stdin.readLineSync()?.trim();
    return input?.isEmpty ?? true ? defaultValue : input;
  }

  /// Prompt for yes/no confirmation.
  static bool confirm(String message, {bool defaultValue = true}) {
    final defaultText = defaultValue ? 'Y/n' : 'y/N';
    stdout.write('  ${_colorize('?', AnsiColors.brightBlue)} $message ${_colorize('($defaultText)', AnsiColors.dim)}: ');
    final input = stdin.readLineSync()?.trim().toLowerCase();
    if (input == null || input.isEmpty) return defaultValue;
    return input == 'y' || input == 'yes';
  }

  /// Prompt for selection from options.
  static int select(String message, List<String> options, {int defaultIndex = 0}) {
    print('  ${_colorize('?', AnsiColors.brightBlue)} $message');
    for (var i = 0; i < options.length; i++) {
      final marker = i == defaultIndex ? _colorize('●', AnsiColors.cyan) : _colorize('○', AnsiColors.dim);
      print('    $marker ${i + 1}. ${options[i]}');
    }
    stdout.write('  ${_colorize('Enter number', AnsiColors.dim)} (${defaultIndex + 1}): ');
    final input = stdin.readLineSync()?.trim();
    if (input == null || input.isEmpty) return defaultIndex;
    final index = int.tryParse(input);
    if (index == null || index < 1 || index > options.length) return defaultIndex;
    return index - 1;
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Summary & Results
  // ══════════════════════════════════════════════════════════════════════════

  /// Print a summary box.
  static void summaryBox(String title, Map<String, String> items) {
    print('');
    print(_colorize('  ┌─ $title ', AnsiColors.brightGreen) +
        _colorize('─' * (52 - title.length) + '┐', AnsiColors.dim));

    for (final entry in items.entries) {
      final key = entry.key.padRight(18);
      final value = entry.value;
      print(_colorize('  │ ', AnsiColors.dim) +
          _colorize(key, AnsiColors.dim) +
          value.padRight(35) +
          _colorize('│', AnsiColors.dim));
    }

    print(_colorize('  └${'─' * 55}┘', AnsiColors.dim));
    print('');
  }

  /// Print final success message.
  static void done(String message) {
    print('');
    print(_colorize('  ✨ $message', AnsiColors.brightGreen));
    print('');
  }

  /// Print final error message.
  static void failed(String message) {
    print('');
    print(_colorize('  💥 $message', AnsiColors.brightRed));
    print('');
  }

  /// Print a divider line.
  static void divider() {
    print(_colorize('  ${'─' * 55}', AnsiColors.dim));
  }

  /// Print empty line.
  static void newLine() => print('');
}
