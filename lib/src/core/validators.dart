/// Validators for checking project structure and inputs.
library;

import 'dart:io';

import 'package:path/path.dart' as path;

/// Validation result.
class ValidationResult {
  final bool isValid;
  final String? error;
  final String? warning;

  const ValidationResult.valid()
      : isValid = true,
        error = null,
        warning = null;

  const ValidationResult.invalid(this.error)
      : isValid = false,
        warning = null;

  const ValidationResult.validWithWarning(this.warning)
      : isValid = true,
        error = null;
}

/// Validators for the feature generator.
class Validators {
  /// Check if we're in a Flutter project root.
  static ValidationResult isFlutterProject(String projectPath) {
    final pubspecFile = File(path.join(projectPath, 'pubspec.yaml'));

    if (!pubspecFile.existsSync()) {
      return const ValidationResult.invalid(
        'Not a Flutter project: pubspec.yaml not found.\n'
        'Please run this command from your Flutter project root.',
      );
    }

    final content = pubspecFile.readAsStringSync();

    if (!content.contains('flutter:')) {
      return const ValidationResult.invalid(
        'This appears to be a Dart project, not a Flutter project.\n'
        'pubspec.yaml does not contain Flutter SDK dependency.',
      );
    }

    // Check for lib folder
    final libDir = Directory(path.join(projectPath, 'lib'));
    if (!libDir.existsSync()) {
      return const ValidationResult.invalid(
        'lib/ directory not found.\n'
        'Please ensure you have a valid Flutter project structure.',
      );
    }

    return const ValidationResult.valid();
  }

  /// Check if features directory exists, create if not.
  static ValidationResult ensureFeaturesDirectory(String projectPath) {
    final featuresDir = Directory(path.join(projectPath, 'lib', 'features'));

    if (!featuresDir.existsSync()) {
      try {
        featuresDir.createSync(recursive: true);
        return const ValidationResult.validWithWarning(
          'Created lib/features/ directory.',
        );
      } catch (e) {
        return ValidationResult.invalid(
          'Failed to create lib/features/ directory: $e',
        );
      }
    }

    return const ValidationResult.valid();
  }

  /// Check if a feature already exists.
  static ValidationResult featureNotExists(String projectPath, String featureName) {
    final featureDir = Directory(
      path.join(projectPath, 'lib', 'features', featureName),
    );

    if (featureDir.existsSync()) {
      return ValidationResult.invalid(
        'Feature "$featureName" already exists at:\n'
        '${featureDir.path}\n\n'
        'Use --force to overwrite or choose a different name.',
      );
    }

    return const ValidationResult.valid();
  }

  /// Validate feature name.
  static ValidationResult isValidFeatureName(String name) {
    if (name.isEmpty) {
      return const ValidationResult.invalid(
        'Feature name cannot be empty.',
      );
    }

    // Check for reserved words
    const reservedWords = [
      'core',
      'app',
      'main',
      'test',
      'lib',
      'build',
      'android',
      'ios',
      'web',
      'windows',
      'linux',
      'macos',
      'assets',
      'fonts',
      'widget',
      'widgets',
      'utils',
      'util',
      'common',
      'shared',
      'base',
    ];

    final normalizedName = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

    if (reservedWords.contains(normalizedName)) {
      return ValidationResult.invalid(
        '"$name" is a reserved word and cannot be used as a feature name.\n'
        'Please choose a different name.',
      );
    }

    // Check for valid characters
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_\-\s]*$').hasMatch(name)) {
      return const ValidationResult.invalid(
        'Feature name must start with a letter and contain only:\n'
        '  • Letters (a-z, A-Z)\n'
        '  • Numbers (0-9)\n'
        '  • Underscores (_)\n'
        '  • Hyphens (-)\n'
        '  • Spaces',
      );
    }

    // Check minimum length
    if (name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').length < 2) {
      return const ValidationResult.invalid(
        'Feature name must be at least 2 characters long.',
      );
    }

    // Check maximum length
    if (name.length > 50) {
      return const ValidationResult.invalid(
        'Feature name must be 50 characters or less.',
      );
    }

    return const ValidationResult.valid();
  }

  /// Check if required dependencies are in pubspec.yaml.
  static ValidationResult checkDependencies(
    String projectPath, {
    bool requireFreezed = false,
    bool requireHive = false,
  }) {
    final pubspecFile = File(path.join(projectPath, 'pubspec.yaml'));
    final content = pubspecFile.readAsStringSync();

    final missingDeps = <String>[];
    final missingDevDeps = <String>[];

    // Required dependencies
    if (!content.contains('flutter_bloc:') && !content.contains('bloc:')) {
      missingDeps.add('flutter_bloc');
    }

    if (!content.contains('dartz:')) {
      missingDeps.add('dartz');
    }

    if (!content.contains('equatable:')) {
      missingDeps.add('equatable');
    }

    if (!content.contains('get_it:')) {
      missingDeps.add('get_it');
    }

    // Optional dependencies based on options
    if (requireFreezed) {
      if (!content.contains('freezed_annotation:')) {
        missingDeps.add('freezed_annotation');
      }
      if (!content.contains('freezed:')) {
        missingDevDeps.add('freezed');
      }
      if (!content.contains('build_runner:')) {
        missingDevDeps.add('build_runner');
      }
    }

    if (requireHive) {
      if (!content.contains('hive:') && !content.contains('hive_flutter:')) {
        missingDeps.add('hive_flutter');
      }
      if (!content.contains('hive_generator:')) {
        missingDevDeps.add('hive_generator');
      }
    }

    if (missingDeps.isEmpty && missingDevDeps.isEmpty) {
      return const ValidationResult.valid();
    }

    final buffer = StringBuffer('Some recommended dependencies are missing:\n\n');

    if (missingDeps.isNotEmpty) {
      buffer.writeln('dependencies:');
      for (final dep in missingDeps) {
        buffer.writeln('  $dep: ^latest');
      }
    }

    if (missingDevDeps.isNotEmpty) {
      buffer.writeln('\ndev_dependencies:');
      for (final dep in missingDevDeps) {
        buffer.writeln('  $dep: ^latest');
      }
    }

    buffer.writeln('\nRun: flutter pub add ${[...missingDeps, ...missingDevDeps.map((d) => 'dev:$d')].join(' ')}');

    return ValidationResult.validWithWarning(buffer.toString());
  }

  /// Validate project package name.
  static String? getPackageName(String projectPath) {
    final pubspecFile = File(path.join(projectPath, 'pubspec.yaml'));

    if (!pubspecFile.existsSync()) return null;

    final content = pubspecFile.readAsStringSync();
    final match = RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(content);

    return match?.group(1);
  }

  /// Check if core module exists.
  static bool hasCoreModule(String projectPath) {
    final coreDir = Directory(path.join(projectPath, 'lib', 'core'));
    return coreDir.existsSync();
  }

  /// Get existing features.
  static List<String> getExistingFeatures(String projectPath) {
    final featuresDir = Directory(path.join(projectPath, 'lib', 'features'));

    if (!featuresDir.existsSync()) return [];

    return featuresDir
        .listSync()
        .whereType<Directory>()
        .map((d) => path.basename(d.path))
        .toList();
  }
}
