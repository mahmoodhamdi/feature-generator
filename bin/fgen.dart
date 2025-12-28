#!/usr/bin/env dart
/// Flutter Feature Generator CLI
///
/// A command-line tool for generating Clean Architecture features in Flutter projects.
library;

import 'dart:io';

import 'package:args/args.dart';

import 'package:flutter_feature_generator/src/core/config.dart';
import 'package:flutter_feature_generator/src/core/console.dart';
import 'package:flutter_feature_generator/src/core/name_converter.dart';
import 'package:flutter_feature_generator/src/core/validators.dart';
import 'package:flutter_feature_generator/src/generators/feature_generator.dart';

void main(List<String> arguments) async {
  final parser = ArgParser()
    ..addFlag(
      'help',
      abbr: 'h',
      negatable: false,
      help: 'Show usage information.',
    )
    ..addFlag(
      'version',
      abbr: 'v',
      negatable: false,
      help: 'Show version.',
    )
    ..addFlag(
      'interactive',
      abbr: 'i',
      negatable: false,
      help: 'Run in interactive mode.',
    )
    ..addFlag(
      'freezed',
      abbr: 'f',
      negatable: false,
      help: 'Use Freezed for immutability.',
    )
    ..addFlag(
      'pagination',
      abbr: 'p',
      negatable: false,
      help: 'Add pagination support.',
    )
    ..addFlag(
      'hive',
      negatable: false,
      help: 'Use Hive for local storage.',
    )
    ..addFlag(
      'no-tests',
      negatable: false,
      help: 'Skip generating test files.',
    )
    ..addFlag(
      'no-crud',
      negatable: false,
      help: 'Skip generating CRUD use cases.',
    )
    ..addFlag(
      'force',
      negatable: false,
      help: 'Overwrite existing files.',
    )
    ..addFlag(
      'dry-run',
      negatable: false,
      help: 'Show what would be created without creating files.',
    )
    ..addOption(
      'path',
      help: 'Project path (default: current directory).',
    );

  try {
    final results = parser.parse(arguments);

    // Show help
    if (results['help'] as bool) {
      _showHelp(parser);
      return;
    }

    // Show version
    if (results['version'] as bool) {
      print('Flutter Feature Generator v1.0.0');
      return;
    }

    Console.banner();

    // Get project path
    final projectPath = results['path'] as String? ?? Directory.current.path;

    // Validate Flutter project
    Console.step('Validating project...');
    final projectValidation = Validators.isFlutterProject(projectPath);
    if (!projectValidation.isValid) {
      Console.error(projectValidation.error!);
      exit(1);
    }
    Console.success('Valid Flutter project');

    // Get package name
    final packageName = Validators.getPackageName(projectPath);
    if (packageName == null) {
      Console.error('Could not determine package name from pubspec.yaml');
      exit(1);
    }
    Console.keyValue('Package', packageName);

    // Interactive mode or direct
    String featureName;
    bool useFreezed;
    bool supportPagination;
    bool useHive;
    bool generateTests;
    bool generateCrud;
    bool forceOverwrite;
    bool dryRun;

    if (results['interactive'] as bool) {
      // Interactive mode
      Console.section('Feature Configuration');

      featureName = Console.prompt('Feature name (e.g., user_profile, product)') ?? '';
      useFreezed = Console.confirm('Use Freezed for immutability?', defaultValue: false);
      supportPagination = Console.confirm('Add pagination support?', defaultValue: false);
      useHive = Console.confirm('Use Hive for local caching?', defaultValue: false);
      generateTests = Console.confirm('Generate test files?', defaultValue: true);
      generateCrud = Console.confirm('Generate CRUD use cases?', defaultValue: true);
      forceOverwrite = false;
      dryRun = false;
    } else {
      // Command line mode
      if (results.rest.isEmpty) {
        Console.error('Feature name is required.');
        Console.newLine();
        Console.info('Usage: fgen <feature_name> [options]');
        Console.info('Run "fgen --help" for more information.');
        exit(1);
      }

      featureName = results.rest.first;
      useFreezed = results['freezed'] as bool;
      supportPagination = results['pagination'] as bool;
      useHive = results['hive'] as bool;
      generateTests = !(results['no-tests'] as bool);
      generateCrud = !(results['no-crud'] as bool);
      forceOverwrite = results['force'] as bool;
      dryRun = results['dry-run'] as bool;
    }

    // Validate feature name
    final nameValidation = Validators.isValidFeatureName(featureName);
    if (!nameValidation.isValid) {
      Console.error(nameValidation.error!);
      exit(1);
    }

    // Normalize feature name
    final name = NameConverter(featureName);

    // Ensure features directory exists
    Validators.ensureFeaturesDirectory(projectPath);

    // Check if feature already exists
    if (!forceOverwrite) {
      final existsValidation = Validators.featureNotExists(projectPath, name.snakeCase);
      if (!existsValidation.isValid) {
        Console.error(existsValidation.error!);
        exit(1);
      }
    }

    // Check dependencies
    final depsValidation = Validators.checkDependencies(
      projectPath,
      requireFreezed: useFreezed,
      requireHive: useHive,
    );
    if (depsValidation.warning != null) {
      Console.warning(depsValidation.warning!);
    }

    // Show configuration summary
    final config = FeatureConfig(
      featureName: name.snakeCase,
      projectPath: projectPath,
      packageName: packageName,
      useFreezed: useFreezed,
      generateTests: generateTests,
      supportPagination: supportPagination,
      useHive: useHive,
      forceOverwrite: forceOverwrite,
      dryRun: dryRun,
      generateCrud: generateCrud,
    );

    Console.summaryBox('Configuration', config.toSummary());

    if (dryRun) {
      Console.warning('DRY RUN MODE - No files will be created');
    }

    // Generate feature
    final generator = FeatureGenerator(config);
    final result = await generator.generate();

    // Show results
    Console.section('Generation Results');

    if (result.success) {
      Console.keyValue('Files created', '${result.createdFiles.length}');
      Console.keyValue('Duration', '${result.duration.inMilliseconds}ms');

      Console.done('Feature "${name.titleCase}" generated successfully!');

      Console.newLine();
      Console.info('Next steps:');
      Console.numberedList([
        'Review INJECTION.txt for DI setup instructions',
        'Add endpoint to EndPoints class',
        'Register feature in service_locator.dart',
        'Add route to app_router.dart',
        if (useFreezed) 'Run: flutter pub run build_runner build',
      ]);
    } else {
      Console.keyValue('Files created', '${result.createdFiles.length}');
      Console.keyValue('Errors', '${result.errors.length}');

      for (final error in result.errors) {
        Console.error(error);
      }

      Console.failed('Feature generation completed with errors');
      exit(1);
    }
  } on FormatException catch (e) {
    Console.error('Invalid arguments: ${e.message}');
    Console.newLine();
    _showHelp(parser);
    exit(1);
  } catch (e) {
    Console.error('Unexpected error: $e');
    exit(1);
  }
}

void _showHelp(ArgParser parser) {
  Console.banner();

  Console.info('USAGE:');
  print('  fgen <feature_name> [options]');
  print('  fgen --interactive');
  print('');

  Console.info('EXAMPLES:');
  print('  fgen user_profile                  Create user_profile feature');
  print('  fgen product --pagination          With pagination support');
  print('  fgen order --hive --freezed        With Hive cache and Freezed');
  print('  fgen -i                            Interactive mode');
  print('');

  Console.info('OPTIONS:');
  print(parser.usage);
  print('');

  Console.info('FEATURE NAME FORMATS:');
  print('  All these are equivalent:');
  print('  • user_profile (snake_case)');
  print('  • UserProfile (PascalCase)');
  print('  • user-profile (kebab-case)');
  print('  • "user profile" (with spaces)');
  print('');

  Console.info('GENERATED STRUCTURE:');
  print('  lib/features/<feature>/');
  print('  ├── data/');
  print('  │   ├── datasources/');
  print('  │   ├── models/');
  print('  │   ├── mappers/');
  print('  │   └── repositories/');
  print('  ├── domain/');
  print('  │   ├── entities/');
  print('  │   ├── repositories/');
  print('  │   └── usecases/');
  print('  ├── presentation/');
  print('  │   ├── cubit/');
  print('  │   ├── screens/');
  print('  │   └── widgets/');
  print('  └── di/');
  print('');
  print('For more information, visit:');
  print('  https://github.com/example/flutter_feature_generator');
  print('');
}
