/// Template for generating repository implementation files.
library;

import '../../core/name_converter.dart';

/// Generates repository implementation file content.
class RepositoryImplTemplate {
  final NameConverter name;
  final String packageName;
  final bool supportPagination;
  final bool useHive;

  RepositoryImplTemplate(
    this.name, {
    required this.packageName,
    this.supportPagination = false,
    this.useHive = false,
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
    buffer.writeln("import 'package:$packageName/core/services/network/network_info.dart';");
    buffer.writeln("import '../../domain/entities/${name.entityFilePath}';");
    buffer.writeln("import '../../domain/repositories/${name.repositoryInterfaceFilePath}';");
    buffer.writeln("import '../datasources/${name.remoteDataSourceFilePath}';");
    if (useHive) {
      buffer.writeln("import '../datasources/${name.localDataSourceFilePath}';");
    }
    buffer.writeln("import '../mappers/${name.mapperFilePath}';");
    buffer.writeln();

    // Class declaration
    buffer.writeln('/// Implementation of [${name.repositoryInterfaceName}].');
    buffer.writeln('///');
    buffer.writeln('/// This implementation handles:');
    buffer.writeln('/// - Network connectivity checking');
    if (useHive) {
      buffer.writeln('/// - Cache-first strategy with fallback to remote');
    }
    buffer.writeln('/// - Error handling and mapping to domain Failure');
    buffer.writeln('class ${name.repositoryImplName} implements ${name.repositoryInterfaceName} {');
    buffer.writeln('  final ${name.remoteDataSourceName} _remoteDataSource;');
    if (useHive) {
      buffer.writeln('  final ${name.localDataSourceName} _localDataSource;');
    }
    buffer.writeln('  final INetworkInfo _networkInfo;');
    buffer.writeln();

    // Constructor
    buffer.writeln('  ${name.repositoryImplName}({');
    buffer.writeln('    required ${name.remoteDataSourceName} remoteDataSource,');
    if (useHive) {
      buffer.writeln('    required ${name.localDataSourceName} localDataSource,');
    }
    buffer.writeln('    required INetworkInfo networkInfo,');
    buffer.writeln('  })  : _remoteDataSource = remoteDataSource,');
    if (useHive) {
      buffer.writeln('        _localDataSource = localDataSource,');
    }
    buffer.writeln('        _networkInfo = networkInfo;');
    buffer.writeln();

    // GetAll implementation
    buffer.writeln('  @override');
    if (supportPagination) {
      buffer.writeln('  Future<Either<Failure, Paginated${name.pascalCase}Result>> getAll${name.pluralPascalCase}({');
      buffer.writeln('    int page = 1,');
      buffer.writeln('    int perPage = 20,');
      buffer.writeln('    bool forceRefresh = false,');
      buffer.writeln('  }) async {');
    } else {
      buffer.writeln('  Future<Either<Failure, List<${name.entityName}>>> getAll${name.pluralPascalCase}({');
      buffer.writeln('    bool forceRefresh = false,');
      buffer.writeln('  }) async {');
    }
    buffer.writeln('    try {');

    if (useHive) {
      buffer.writeln('      // Try cache first if not forcing refresh');
      buffer.writeln('      if (!forceRefresh) {');
      buffer.writeln('        final isCacheValid = await _localDataSource.isCacheValid();');
      buffer.writeln('        if (isCacheValid) {');
      buffer.writeln('          final cached = await _localDataSource.getCached${name.pluralPascalCase}();');
      buffer.writeln('          if (cached.isNotEmpty) {');
      if (supportPagination) {
        buffer.writeln('            return Right(Paginated${name.pascalCase}Result(');
        buffer.writeln('              items: ${name.mapperName}.toEntityList(cached),');
        buffer.writeln('              meta: PaginationMeta(');
        buffer.writeln('                currentPage: page,');
        buffer.writeln('                perPage: perPage,');
        buffer.writeln('                total: cached.length,');
        buffer.writeln('                lastPage: 1,');
        buffer.writeln('              ),');
        buffer.writeln('            ));');
      } else {
        buffer.writeln('            return Right(${name.mapperName}.toEntityList(cached));');
      }
      buffer.writeln('          }');
      buffer.writeln('        }');
      buffer.writeln('      }');
      buffer.writeln();
    }

    buffer.writeln('      // Check network connectivity');
    buffer.writeln('      if (!await _networkInfo.isConnected) {');
    if (useHive) {
      buffer.writeln('        // Try to return cached data even if expired');
      buffer.writeln('        final cached = await _localDataSource.getCached${name.pluralPascalCase}();');
      buffer.writeln('        if (cached.isNotEmpty) {');
      if (supportPagination) {
        buffer.writeln('          return Right(Paginated${name.pascalCase}Result(');
        buffer.writeln('            items: ${name.mapperName}.toEntityList(cached),');
        buffer.writeln('            meta: PaginationMeta(');
        buffer.writeln('              currentPage: page,');
        buffer.writeln('              perPage: perPage,');
        buffer.writeln('              total: cached.length,');
        buffer.writeln('              lastPage: 1,');
        buffer.writeln('            ),');
        buffer.writeln('          ));');
      } else {
        buffer.writeln('          return Right(${name.mapperName}.toEntityList(cached));');
      }
      buffer.writeln('        }');
    }
    buffer.writeln("        return const Left(Failure(message: 'No internet connection'));");
    buffer.writeln('      }');
    buffer.writeln();

    buffer.writeln('      // Fetch from remote');
    if (supportPagination) {
      buffer.writeln('      final result = await _remoteDataSource.getAll(');
      buffer.writeln('        page: page,');
      buffer.writeln('        perPage: perPage,');
      buffer.writeln('      );');
      buffer.writeln();
      if (useHive) {
        buffer.writeln('      // Cache the first page');
        buffer.writeln('      if (page == 1) {');
        buffer.writeln('        await _localDataSource.cache${name.pluralPascalCase}(result.items);');
        buffer.writeln('      }');
        buffer.writeln();
      }
      buffer.writeln('      return Right(Paginated${name.pascalCase}Result(');
      buffer.writeln('        items: ${name.mapperName}.toEntityList(result.items),');
      buffer.writeln('        meta: PaginationMeta(');
      buffer.writeln('          currentPage: page,');
      buffer.writeln('          perPage: perPage,');
      buffer.writeln('          total: result.total,');
      buffer.writeln('          lastPage: result.lastPage,');
      buffer.writeln('        ),');
      buffer.writeln('      ));');
    } else {
      buffer.writeln('      final models = await _remoteDataSource.getAll();');
      if (useHive) {
        buffer.writeln('      await _localDataSource.cache${name.pluralPascalCase}(models);');
      }
      buffer.writeln('      return Right(${name.mapperName}.toEntityList(models));');
    }
    buffer.writeln('    } on Exception catch (e) {');
    buffer.writeln('      return Left(Failure.fromException(e));');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln();

    // GetById implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<Either<Failure, ${name.entityName}>> get${name.pascalCase}ById(String id) async {');
    buffer.writeln('    try {');
    if (useHive) {
      buffer.writeln('      // Try cache first');
      buffer.writeln('      final cached = await _localDataSource.getCached${name.pascalCase}(id);');
      buffer.writeln('      if (cached != null) {');
      buffer.writeln('        return Right(${name.mapperName}.toEntity(cached));');
      buffer.writeln('      }');
      buffer.writeln();
    }
    buffer.writeln('      if (!await _networkInfo.isConnected) {');
    buffer.writeln("        return const Left(Failure(message: 'No internet connection'));");
    buffer.writeln('      }');
    buffer.writeln();
    buffer.writeln('      final model = await _remoteDataSource.getById(id);');
    if (useHive) {
      buffer.writeln('      await _localDataSource.cache${name.pascalCase}(model);');
    }
    buffer.writeln('      return Right(${name.mapperName}.toEntity(model));');
    buffer.writeln('    } on Exception catch (e) {');
    buffer.writeln('      return Left(Failure.fromException(e));');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln();

    // Create implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<Either<Failure, ${name.entityName}>> create${name.pascalCase}(');
    buffer.writeln('    ${name.entityName} ${name.camelCase},');
    buffer.writeln('  ) async {');
    buffer.writeln('    try {');
    buffer.writeln('      if (!await _networkInfo.isConnected) {');
    buffer.writeln("        return const Left(Failure(message: 'No internet connection'));");
    buffer.writeln('      }');
    buffer.writeln();
    buffer.writeln('      final model = ${name.mapperName}.toModel(${name.camelCase});');
    buffer.writeln('      final result = await _remoteDataSource.create(model);');
    if (useHive) {
      buffer.writeln('      await _localDataSource.cache${name.pascalCase}(result);');
      buffer.writeln('      // Invalidate list cache to force refresh');
      buffer.writeln('      await _localDataSource.clearCache();');
    }
    buffer.writeln('      return Right(${name.mapperName}.toEntity(result));');
    buffer.writeln('    } on Exception catch (e) {');
    buffer.writeln('      return Left(Failure.fromException(e));');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln();

    // Update implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<Either<Failure, ${name.entityName}>> update${name.pascalCase}(');
    buffer.writeln('    ${name.entityName} ${name.camelCase},');
    buffer.writeln('  ) async {');
    buffer.writeln('    try {');
    buffer.writeln('      if (!await _networkInfo.isConnected) {');
    buffer.writeln("        return const Left(Failure(message: 'No internet connection'));");
    buffer.writeln('      }');
    buffer.writeln();
    buffer.writeln('      final model = ${name.mapperName}.toModel(${name.camelCase});');
    buffer.writeln('      final result = await _remoteDataSource.update(model);');
    if (useHive) {
      buffer.writeln('      await _localDataSource.cache${name.pascalCase}(result);');
    }
    buffer.writeln('      return Right(${name.mapperName}.toEntity(result));');
    buffer.writeln('    } on Exception catch (e) {');
    buffer.writeln('      return Left(Failure.fromException(e));');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln();

    // Delete implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<Either<Failure, void>> delete${name.pascalCase}(String id) async {');
    buffer.writeln('    try {');
    buffer.writeln('      if (!await _networkInfo.isConnected) {');
    buffer.writeln("        return const Left(Failure(message: 'No internet connection'));");
    buffer.writeln('      }');
    buffer.writeln();
    buffer.writeln('      await _remoteDataSource.delete(id);');
    if (useHive) {
      buffer.writeln('      await _localDataSource.removeCached${name.pascalCase}(id);');
    }
    buffer.writeln('      return const Right(null);');
    buffer.writeln('    } on Exception catch (e) {');
    buffer.writeln('      return Left(Failure.fromException(e));');
    buffer.writeln('    }');
    buffer.writeln('  }');

    buffer.writeln('}');

    return buffer.toString();
  }
}
