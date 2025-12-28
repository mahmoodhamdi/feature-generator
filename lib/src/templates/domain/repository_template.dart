/// Template for generating repository interface files.
library;

import '../../core/name_converter.dart';

/// Generates repository interface file content.
class RepositoryTemplate {
  final NameConverter name;
  final String packageName;
  final bool supportPagination;
  final bool generateCrud;

  RepositoryTemplate(
    this.name, {
    required this.packageName,
    this.supportPagination = false,
    this.generateCrud = true,
  });

  String generate() {
    final buffer = StringBuffer();

    // Imports
    buffer.writeln("import 'package:dartz/dartz.dart';");
    buffer.writeln();
    buffer.writeln("import 'package:$packageName/core/api/failure.dart';");
    if (supportPagination) {
      buffer.writeln("import 'package:$packageName/core/models/pagination_meta.dart';");
    }
    buffer.writeln("import '../entities/${name.entityFilePath}';");
    buffer.writeln();

    // Pagination result type if needed
    if (supportPagination) {
      buffer.writeln('/// Paginated result for ${name.titleCase}.');
      buffer.writeln('class Paginated${name.pascalCase}Result {');
      buffer.writeln('  final List<${name.entityName}> items;');
      buffer.writeln('  final PaginationMeta meta;');
      buffer.writeln();
      buffer.writeln('  const Paginated${name.pascalCase}Result({');
      buffer.writeln('    required this.items,');
      buffer.writeln('    required this.meta,');
      buffer.writeln('  });');
      buffer.writeln('}');
      buffer.writeln();
    }

    // Repository interface
    buffer.writeln('/// Repository interface for ${name.titleCase} operations.');
    buffer.writeln('///');
    buffer.writeln('/// This defines the contract for data operations.');
    buffer.writeln('/// The implementation should handle data fetching from');
    buffer.writeln('/// remote and local sources with proper caching strategy.');
    buffer.writeln('abstract class ${name.repositoryInterfaceName} {');

    if (generateCrud) {
      // GetAll
      if (supportPagination) {
        buffer.writeln('  /// Fetches paginated list of ${name.pluralCamelCase}.');
        buffer.writeln('  ///');
        buffer.writeln('  /// [page] - Page number (1-based).');
        buffer.writeln('  /// [perPage] - Items per page.');
        buffer.writeln('  /// [forceRefresh] - Bypass cache and fetch from remote.');
        buffer.writeln('  Future<Either<Failure, Paginated${name.pascalCase}Result>> getAll${name.pluralPascalCase}({');
        buffer.writeln('    int page = 1,');
        buffer.writeln('    int perPage = 20,');
        buffer.writeln('    bool forceRefresh = false,');
        buffer.writeln('  });');
      } else {
        buffer.writeln('  /// Fetches all ${name.pluralCamelCase}.');
        buffer.writeln('  ///');
        buffer.writeln('  /// [forceRefresh] - Bypass cache and fetch from remote.');
        buffer.writeln('  Future<Either<Failure, List<${name.entityName}>>> getAll${name.pluralPascalCase}({');
        buffer.writeln('    bool forceRefresh = false,');
        buffer.writeln('  });');
      }
      buffer.writeln();

      // GetById
      buffer.writeln('  /// Fetches a single ${name.camelCase} by ID.');
      buffer.writeln('  ///');
      buffer.writeln('  /// [id] - The unique identifier.');
      buffer.writeln('  Future<Either<Failure, ${name.entityName}>> get${name.pascalCase}ById(String id);');
      buffer.writeln();

      // Create
      buffer.writeln('  /// Creates a new ${name.camelCase}.');
      buffer.writeln('  ///');
      buffer.writeln('  /// [${name.camelCase}] - The entity to create.');
      buffer.writeln('  Future<Either<Failure, ${name.entityName}>> create${name.pascalCase}(${name.entityName} ${name.camelCase});');
      buffer.writeln();

      // Update
      buffer.writeln('  /// Updates an existing ${name.camelCase}.');
      buffer.writeln('  ///');
      buffer.writeln('  /// [${name.camelCase}] - The entity with updated data.');
      buffer.writeln('  Future<Either<Failure, ${name.entityName}>> update${name.pascalCase}(${name.entityName} ${name.camelCase});');
      buffer.writeln();

      // Delete
      buffer.writeln('  /// Deletes a ${name.camelCase} by ID.');
      buffer.writeln('  ///');
      buffer.writeln('  /// [id] - The unique identifier.');
      buffer.writeln('  Future<Either<Failure, void>> delete${name.pascalCase}(String id);');
    }

    buffer.writeln('}');

    return buffer.toString();
  }
}
