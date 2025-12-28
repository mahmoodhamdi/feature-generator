/// Configuration for feature generation.
library;

import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart';

/// Feature generation options.
class FeatureConfig {
  /// Feature name (as entered by user).
  final String featureName;

  /// Project root path.
  final String projectPath;

  /// Package name from pubspec.yaml.
  final String packageName;

  /// Use Freezed for immutability.
  final bool useFreezed;

  /// Generate test files.
  final bool generateTests;

  /// Support pagination.
  final bool supportPagination;

  /// Use Hive for local storage.
  final bool useHive;

  /// Force overwrite existing feature.
  final bool forceOverwrite;

  /// Dry run mode (don't create files).
  final bool dryRun;

  /// Generate CRUD use cases.
  final bool generateCrud;

  /// Custom entity fields (for advanced generation).
  final List<EntityField>? entityFields;

  const FeatureConfig({
    required this.featureName,
    required this.projectPath,
    required this.packageName,
    this.useFreezed = false,
    this.generateTests = true,
    this.supportPagination = false,
    this.useHive = false,
    this.forceOverwrite = false,
    this.dryRun = false,
    this.generateCrud = true,
    this.entityFields,
  });

  /// Create config from command line arguments.
  factory FeatureConfig.fromArgs({
    required String featureName,
    required String projectPath,
    required String packageName,
    Map<String, dynamic>? options,
  }) {
    options ??= {};
    return FeatureConfig(
      featureName: featureName,
      projectPath: projectPath,
      packageName: packageName,
      useFreezed: options['freezed'] as bool? ?? false,
      generateTests: options['tests'] as bool? ?? true,
      supportPagination: options['pagination'] as bool? ?? false,
      useHive: options['hive'] as bool? ?? false,
      forceOverwrite: options['force'] as bool? ?? false,
      dryRun: options['dry-run'] as bool? ?? false,
      generateCrud: options['crud'] as bool? ?? true,
    );
  }

  /// Load config from .fgenrc file if exists.
  static FeatureConfig? loadFromRcFile(String projectPath) {
    final rcFile = File(path.join(projectPath, '.fgenrc'));
    if (!rcFile.existsSync()) return null;

    try {
      final content = rcFile.readAsStringSync();
      final yaml = loadYaml(content) as YamlMap;

      return FeatureConfig(
        featureName: '', // Will be set later
        projectPath: projectPath,
        packageName: '', // Will be set later
        useFreezed: yaml['freezed'] as bool? ?? false,
        generateTests: yaml['tests'] as bool? ?? true,
        supportPagination: yaml['pagination'] as bool? ?? false,
        useHive: yaml['hive'] as bool? ?? false,
        generateCrud: yaml['crud'] as bool? ?? true,
      );
    } catch (_) {
      return null;
    }
  }

  /// Merge with RC file config.
  FeatureConfig mergeWith(FeatureConfig? rcConfig) {
    if (rcConfig == null) return this;

    return FeatureConfig(
      featureName: featureName,
      projectPath: projectPath,
      packageName: packageName,
      // CLI args override RC file
      useFreezed: useFreezed || rcConfig.useFreezed,
      generateTests: generateTests && rcConfig.generateTests,
      supportPagination: supportPagination || rcConfig.supportPagination,
      useHive: useHive || rcConfig.useHive,
      forceOverwrite: forceOverwrite,
      dryRun: dryRun,
      generateCrud: generateCrud && rcConfig.generateCrud,
      entityFields: entityFields,
    );
  }

  /// Get feature directory path.
  String get featureDir => path.join(projectPath, 'lib', 'features', featureName);

  /// Get test directory path.
  String get testDir => path.join(projectPath, 'test', 'features', featureName);

  /// Convert to summary map.
  Map<String, String> toSummary() {
    return {
      'Feature': featureName,
      'Package': packageName,
      'Freezed': useFreezed ? 'Yes' : 'No',
      'Tests': generateTests ? 'Yes' : 'No',
      'Pagination': supportPagination ? 'Yes' : 'No',
      'Hive Storage': useHive ? 'Yes' : 'No',
      'CRUD UseCases': generateCrud ? 'Yes' : 'No',
    };
  }
}

/// Entity field definition.
class EntityField {
  final String name;
  final String type;
  final bool isRequired;
  final bool isNullable;
  final String? defaultValue;

  const EntityField({
    required this.name,
    required this.type,
    this.isRequired = true,
    this.isNullable = false,
    this.defaultValue,
  });

  /// Dart type with nullability.
  String get dartType => isNullable ? '$type?' : type;

  /// JSON key (usually snake_case of name).
  String get jsonKey {
    return name.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => '_${match.group(1)!.toLowerCase()}',
    );
  }
}

/// Default CRUD operations.
enum CrudOperation {
  getAll('get_all', 'GetAll'),
  getById('get_by_id', 'Get'),
  create('create', 'Create'),
  update('update', 'Update'),
  delete('delete', 'Delete');

  final String snakeCase;
  final String prefix;

  const CrudOperation(this.snakeCase, this.prefix);
}
