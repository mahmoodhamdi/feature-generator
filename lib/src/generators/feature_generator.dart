/// Main feature generator that orchestrates all template generators.
library;

import 'dart:io';

import 'package:path/path.dart' as path;

import '../core/config.dart';
import '../core/console.dart';
import '../core/name_converter.dart';
import '../templates/data/datasource_templates.dart';
import '../templates/data/mapper_template.dart';
import '../templates/data/model_template.dart';
import '../templates/data/repository_impl_template.dart';
import '../templates/di_template.dart';
import '../templates/domain/entity_template.dart';
import '../templates/domain/repository_template.dart';
import '../templates/domain/usecase_templates.dart';
import '../templates/presentation/cubit_template.dart';
import '../templates/presentation/screen_template.dart';
import '../templates/presentation/state_template.dart';

/// Result of feature generation.
class GenerationResult {
  final bool success;
  final List<String> createdFiles;
  final List<String> errors;
  final Duration duration;

  const GenerationResult({
    required this.success,
    required this.createdFiles,
    required this.errors,
    required this.duration,
  });
}

/// Main generator class for creating feature files.
class FeatureGenerator {
  final FeatureConfig config;
  final NameConverter _name;
  final List<String> _createdFiles = [];
  final List<String> _errors = [];

  FeatureGenerator(this.config) : _name = NameConverter(config.featureName);

  /// Generate all feature files.
  Future<GenerationResult> generate() async {
    final stopwatch = Stopwatch()..start();

    Console.section('Generating ${_name.titleCase} Feature');

    try {
      // Create directory structure
      await _createDirectories();

      // Generate Domain Layer
      Console.subsection('Domain Layer');
      await _generateDomainLayer();

      // Generate Data Layer
      Console.subsection('Data Layer');
      await _generateDataLayer();

      // Generate Presentation Layer
      Console.subsection('Presentation Layer');
      await _generatePresentationLayer();

      // Generate DI
      Console.subsection('Dependency Injection');
      await _generateDI();

      // Generate Tests (if enabled)
      if (config.generateTests) {
        Console.subsection('Test Files');
        await _generateTests();
      }

      stopwatch.stop();

      return GenerationResult(
        success: _errors.isEmpty,
        createdFiles: _createdFiles,
        errors: _errors,
        duration: stopwatch.elapsed,
      );
    } catch (e) {
      stopwatch.stop();
      _errors.add(e.toString());

      return GenerationResult(
        success: false,
        createdFiles: _createdFiles,
        errors: _errors,
        duration: stopwatch.elapsed,
      );
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Directory Creation
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _createDirectories() async {
    final directories = [
      // Domain
      path.join(config.featureDir, 'domain', 'entities'),
      path.join(config.featureDir, 'domain', 'repositories'),
      path.join(config.featureDir, 'domain', 'usecases'),
      // Data
      path.join(config.featureDir, 'data', 'datasources'),
      path.join(config.featureDir, 'data', 'models'),
      path.join(config.featureDir, 'data', 'mappers'),
      path.join(config.featureDir, 'data', 'repositories'),
      // Presentation
      path.join(config.featureDir, 'presentation', 'cubit'),
      path.join(config.featureDir, 'presentation', 'screens'),
      path.join(config.featureDir, 'presentation', 'widgets'),
      // DI
      path.join(config.featureDir, 'di'),
    ];

    if (config.generateTests) {
      directories.addAll([
        path.join(config.testDir, 'domain'),
        path.join(config.testDir, 'data'),
        path.join(config.testDir, 'presentation'),
      ]);
    }

    for (final dir in directories) {
      await _createDirectory(dir);
    }
  }

  Future<void> _createDirectory(String dirPath) async {
    if (config.dryRun) {
      Console.item('Would create: $dirPath');
      return;
    }

    final directory = Directory(dirPath);
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Domain Layer Generation
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _generateDomainLayer() async {
    // Entity
    await _writeFile(
      path.join(config.featureDir, 'domain', 'entities', _name.entityFilePath),
      EntityTemplate(_name, useFreezed: config.useFreezed).generate(),
      'Entity',
    );

    // Repository Interface
    await _writeFile(
      path.join(config.featureDir, 'domain', 'repositories', _name.repositoryInterfaceFilePath),
      RepositoryTemplate(
        _name,
        packageName: config.packageName,
        supportPagination: config.supportPagination,
        generateCrud: config.generateCrud,
      ).generate(),
      'Repository Interface',
    );

    // Use Cases
    if (config.generateCrud) {
      final useCaseTemplates = UseCaseTemplates(
        _name,
        packageName: config.packageName,
        supportPagination: config.supportPagination,
      );

      await _writeFile(
        path.join(config.featureDir, 'domain', 'usecases', 'get_all_${_name.pluralCamelCase}_usecase.dart'),
        useCaseTemplates.generateGetAll(),
        'GetAll UseCase',
      );

      await _writeFile(
        path.join(config.featureDir, 'domain', 'usecases', 'get_${_name.snakeCase}_by_id_usecase.dart'),
        useCaseTemplates.generateGetById(),
        'GetById UseCase',
      );

      await _writeFile(
        path.join(config.featureDir, 'domain', 'usecases', 'create_${_name.snakeCase}_usecase.dart'),
        useCaseTemplates.generateCreate(),
        'Create UseCase',
      );

      await _writeFile(
        path.join(config.featureDir, 'domain', 'usecases', 'update_${_name.snakeCase}_usecase.dart'),
        useCaseTemplates.generateUpdate(),
        'Update UseCase',
      );

      await _writeFile(
        path.join(config.featureDir, 'domain', 'usecases', 'delete_${_name.snakeCase}_usecase.dart'),
        useCaseTemplates.generateDelete(),
        'Delete UseCase',
      );

      await _writeFile(
        path.join(config.featureDir, 'domain', 'usecases', 'usecases.dart'),
        useCaseTemplates.generateBarrel(),
        'UseCases Barrel',
      );
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Data Layer Generation
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _generateDataLayer() async {
    // Model
    await _writeFile(
      path.join(config.featureDir, 'data', 'models', _name.modelFilePath),
      ModelTemplate(_name, useFreezed: config.useFreezed, useHive: config.useHive).generate(),
      'Model',
    );

    // Mapper
    await _writeFile(
      path.join(config.featureDir, 'data', 'mappers', _name.mapperFilePath),
      MapperTemplate(_name, packageName: config.packageName).generate(),
      'Mapper',
    );

    // Remote DataSource
    await _writeFile(
      path.join(config.featureDir, 'data', 'datasources', _name.remoteDataSourceFilePath),
      RemoteDataSourceTemplate(
        _name,
        packageName: config.packageName,
        supportPagination: config.supportPagination,
      ).generate(),
      'Remote DataSource',
    );

    // Local DataSource (if Hive enabled)
    if (config.useHive) {
      await _writeFile(
        path.join(config.featureDir, 'data', 'datasources', _name.localDataSourceFilePath),
        LocalDataSourceTemplate(_name, packageName: config.packageName, useHive: true).generate(),
        'Local DataSource (Hive)',
      );
    }

    // Repository Implementation
    await _writeFile(
      path.join(config.featureDir, 'data', 'repositories', _name.repositoryImplFilePath),
      RepositoryImplTemplate(
        _name,
        packageName: config.packageName,
        supportPagination: config.supportPagination,
        useHive: config.useHive,
      ).generate(),
      'Repository Implementation',
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Presentation Layer Generation
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _generatePresentationLayer() async {
    // State
    await _writeFile(
      path.join(config.featureDir, 'presentation', 'cubit', _name.stateFilePath),
      StateTemplate(
        _name,
        packageName: config.packageName,
        useFreezed: config.useFreezed,
        supportPagination: config.supportPagination,
      ).generate(),
      'State',
    );

    // Cubit
    await _writeFile(
      path.join(config.featureDir, 'presentation', 'cubit', _name.cubitFilePath),
      CubitTemplate(
        _name,
        packageName: config.packageName,
        supportPagination: config.supportPagination,
      ).generate(),
      'Cubit',
    );

    // Screen
    await _writeFile(
      path.join(config.featureDir, 'presentation', 'screens', _name.screenFilePath),
      ScreenTemplate(
        _name,
        packageName: config.packageName,
        supportPagination: config.supportPagination,
      ).generate(),
      'Screen',
    );

    // AppBar Widget
    await _writeFile(
      path.join(config.featureDir, 'presentation', 'widgets', '${_name.snakeCase}_appbar.dart'),
      AppBarTemplate(_name).generate(),
      'AppBar Widget',
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // DI Generation
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _generateDI() async {
    final diTemplate = DITemplate(
      _name,
      packageName: config.packageName,
      useHive: config.useHive,
    );

    await _writeFile(
      path.join(config.featureDir, 'di', '${_name.snakeCase}_di.dart'),
      diTemplate.generate(),
      'DI Setup',
    );

    await _writeFile(
      path.join(config.featureDir, 'INJECTION.txt'),
      diTemplate.generateInjectionTxt(),
      'Injection Instructions',
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Test Generation
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _generateTests() async {
    // Basic test file template
    final testContent = '''
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('${_name.pascalCase}', () {
    // TODO: Add tests for ${_name.titleCase} feature

    test('should be implemented', () {
      expect(true, isTrue);
    });
  });
}
''';

    await _writeFile(
      path.join(config.testDir, '${_name.snakeCase}_test.dart'),
      testContent,
      'Test File',
    );

    // Add .gitkeep to empty directories
    await _writeFile(
      path.join(config.testDir, 'domain', '.gitkeep'),
      '',
      '.gitkeep (domain)',
    );
    await _writeFile(
      path.join(config.testDir, 'data', '.gitkeep'),
      '',
      '.gitkeep (data)',
    );
    await _writeFile(
      path.join(config.testDir, 'presentation', '.gitkeep'),
      '',
      '.gitkeep (presentation)',
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // File Writing
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _writeFile(String filePath, String content, String description) async {
    if (config.dryRun) {
      Console.item('Would create: $description');
      _createdFiles.add(filePath);
      return;
    }

    try {
      final file = File(filePath);

      // Check if file exists and force is not set
      if (file.existsSync() && !config.forceOverwrite) {
        Console.warning('Skipped (exists): $description');
        return;
      }

      await file.writeAsString(content);
      Console.success(description);
      _createdFiles.add(filePath);
    } catch (e) {
      Console.error('Failed: $description - $e');
      _errors.add('$description: $e');
    }
  }
}
