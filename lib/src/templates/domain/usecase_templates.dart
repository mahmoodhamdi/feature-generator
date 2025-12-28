/// Templates for generating use case files.
library;

import '../../core/name_converter.dart';

/// Generates use case file content.
class UseCaseTemplates {
  final NameConverter name;
  final String packageName;
  final bool supportPagination;

  UseCaseTemplates(
    this.name, {
    required this.packageName,
    this.supportPagination = false,
  });

  /// Generate GetAll use case.
  String generateGetAll() {
    final buffer = StringBuffer();

    buffer.writeln("import 'package:dartz/dartz.dart';");
    buffer.writeln();
    buffer.writeln("import 'package:$packageName/core/api/failure.dart';");
    buffer.writeln("import 'package:$packageName/core/base/use_case.dart';");
    buffer.writeln("import '../entities/${name.entityFilePath}';");
    buffer.writeln("import '../repositories/${name.repositoryInterfaceFilePath}';");
    buffer.writeln();

    if (supportPagination) {
      buffer.writeln('/// Parameters for GetAll${name.pluralPascalCase}UseCase.');
      buffer.writeln('class GetAll${name.pluralPascalCase}Params {');
      buffer.writeln('  final int page;');
      buffer.writeln('  final int perPage;');
      buffer.writeln('  final bool forceRefresh;');
      buffer.writeln();
      buffer.writeln('  const GetAll${name.pluralPascalCase}Params({');
      buffer.writeln('    this.page = 1,');
      buffer.writeln('    this.perPage = 20,');
      buffer.writeln('    this.forceRefresh = false,');
      buffer.writeln('  });');
      buffer.writeln('}');
      buffer.writeln();

      buffer.writeln('/// Use case for fetching paginated ${name.pluralCamelCase}.');
      buffer.writeln('///');
      buffer.writeln('/// Returns a paginated result containing items and metadata.');
      buffer.writeln('class GetAll${name.pluralPascalCase}UseCase');
      buffer.writeln('    implements UseCase<Paginated${name.pascalCase}Result, GetAll${name.pluralPascalCase}Params> {');
      buffer.writeln('  final ${name.repositoryInterfaceName} _repository;');
      buffer.writeln();
      buffer.writeln('  GetAll${name.pluralPascalCase}UseCase(this._repository);');
      buffer.writeln();
      buffer.writeln('  @override');
      buffer.writeln('  Future<Either<Failure, Paginated${name.pascalCase}Result>> call(');
      buffer.writeln('    GetAll${name.pluralPascalCase}Params params,');
      buffer.writeln('  ) {');
      buffer.writeln('    return _repository.getAll${name.pluralPascalCase}(');
      buffer.writeln('      page: params.page,');
      buffer.writeln('      perPage: params.perPage,');
      buffer.writeln('      forceRefresh: params.forceRefresh,');
      buffer.writeln('    );');
      buffer.writeln('  }');
      buffer.writeln('}');
    } else {
      buffer.writeln('/// Use case for fetching all ${name.pluralCamelCase}.');
      buffer.writeln('///');
      buffer.writeln('/// Returns a list of all ${name.titleCase} entities.');
      buffer.writeln('class GetAll${name.pluralPascalCase}UseCase');
      buffer.writeln('    implements UseCase<List<${name.entityName}>, NoParams> {');
      buffer.writeln('  final ${name.repositoryInterfaceName} _repository;');
      buffer.writeln();
      buffer.writeln('  GetAll${name.pluralPascalCase}UseCase(this._repository);');
      buffer.writeln();
      buffer.writeln('  @override');
      buffer.writeln('  Future<Either<Failure, List<${name.entityName}>>> call(NoParams params) {');
      buffer.writeln('    return _repository.getAll${name.pluralPascalCase}();');
      buffer.writeln('  }');
      buffer.writeln('}');
    }

    return buffer.toString();
  }

  /// Generate GetById use case.
  String generateGetById() {
    return '''
import 'package:dartz/dartz.dart';

import 'package:$packageName/core/api/failure.dart';
import 'package:$packageName/core/base/use_case.dart';
import '../entities/${name.entityFilePath}';
import '../repositories/${name.repositoryInterfaceFilePath}';

/// Use case for fetching a single ${name.camelCase} by ID.
///
/// Takes a String ID and returns the corresponding entity.
class Get${name.pascalCase}ByIdUseCase implements UseCase<${name.entityName}, String> {
  final ${name.repositoryInterfaceName} _repository;

  Get${name.pascalCase}ByIdUseCase(this._repository);

  @override
  Future<Either<Failure, ${name.entityName}>> call(String id) {
    return _repository.get${name.pascalCase}ById(id);
  }
}
''';
  }

  /// Generate Create use case.
  String generateCreate() {
    return '''
import 'package:dartz/dartz.dart';

import 'package:$packageName/core/api/failure.dart';
import 'package:$packageName/core/base/use_case.dart';
import '../entities/${name.entityFilePath}';
import '../repositories/${name.repositoryInterfaceFilePath}';

/// Use case for creating a new ${name.camelCase}.
///
/// Takes an entity and returns the created entity with server-assigned ID.
class Create${name.pascalCase}UseCase implements UseCase<${name.entityName}, ${name.entityName}> {
  final ${name.repositoryInterfaceName} _repository;

  Create${name.pascalCase}UseCase(this._repository);

  @override
  Future<Either<Failure, ${name.entityName}>> call(${name.entityName} ${name.camelCase}) {
    return _repository.create${name.pascalCase}(${name.camelCase});
  }
}
''';
  }

  /// Generate Update use case.
  String generateUpdate() {
    return '''
import 'package:dartz/dartz.dart';

import 'package:$packageName/core/api/failure.dart';
import 'package:$packageName/core/base/use_case.dart';
import '../entities/${name.entityFilePath}';
import '../repositories/${name.repositoryInterfaceFilePath}';

/// Use case for updating an existing ${name.camelCase}.
///
/// Takes an entity with updated data and returns the updated entity.
class Update${name.pascalCase}UseCase implements UseCase<${name.entityName}, ${name.entityName}> {
  final ${name.repositoryInterfaceName} _repository;

  Update${name.pascalCase}UseCase(this._repository);

  @override
  Future<Either<Failure, ${name.entityName}>> call(${name.entityName} ${name.camelCase}) {
    return _repository.update${name.pascalCase}(${name.camelCase});
  }
}
''';
  }

  /// Generate Delete use case.
  String generateDelete() {
    return '''
import 'package:dartz/dartz.dart';

import 'package:$packageName/core/api/failure.dart';
import 'package:$packageName/core/base/use_case.dart';
import '../repositories/${name.repositoryInterfaceFilePath}';

/// Use case for deleting a ${name.camelCase}.
///
/// Takes an ID and returns void on success.
class Delete${name.pascalCase}UseCase implements UseCase<void, String> {
  final ${name.repositoryInterfaceName} _repository;

  Delete${name.pascalCase}UseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(String id) {
    return _repository.delete${name.pascalCase}(id);
  }
}
''';
  }

  /// Generate barrel file for usecases.
  String generateBarrel() {
    return '''
/// Use cases for ${name.titleCase} feature.
library;

export 'get_all_${name.pluralCamelCase}_usecase.dart';
export 'get_${name.snakeCase}_by_id_usecase.dart';
export 'create_${name.snakeCase}_usecase.dart';
export 'update_${name.snakeCase}_usecase.dart';
export 'delete_${name.snakeCase}_usecase.dart';
''';
  }
}
