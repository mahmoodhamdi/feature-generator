/// Template for generating cubit files.
library;

import '../../core/name_converter.dart';

/// Generates cubit file content.
class CubitTemplate {
  final NameConverter name;
  final String packageName;
  final bool supportPagination;

  CubitTemplate(
    this.name, {
    required this.packageName,
    this.supportPagination = false,
  });

  String generate() {
    final buffer = StringBuffer();

    // Imports
    buffer.writeln("import 'package:$packageName/core/base/base_cubit.dart';");
    buffer.writeln("import '../../domain/entities/${name.entityFilePath}';");
    buffer.writeln("import '../../domain/usecases/usecases.dart';");
    buffer.writeln("import '${name.stateFilePath}';");
    if (!supportPagination) {
      buffer.writeln("import 'package:$packageName/core/base/use_case.dart';");
    }
    buffer.writeln();

    // Class
    buffer.writeln('/// Cubit for managing ${name.pascalCase} feature state.');
    buffer.writeln('///');
    buffer.writeln('/// This cubit handles all ${name.titleCase} operations including:');
    buffer.writeln('/// - Fetching list of ${name.pluralCamelCase}');
    buffer.writeln('/// - Fetching single ${name.camelCase} details');
    buffer.writeln('/// - Creating, updating, and deleting ${name.pluralCamelCase}');
    buffer.writeln('class ${name.cubitName} extends BaseCubit<${name.stateName}> {');
    buffer.writeln('  final GetAll${name.pluralPascalCase}UseCase _getAll${name.pluralPascalCase};');
    buffer.writeln('  final Get${name.pascalCase}ByIdUseCase _get${name.pascalCase}ById;');
    buffer.writeln('  final Create${name.pascalCase}UseCase _create${name.pascalCase};');
    buffer.writeln('  final Update${name.pascalCase}UseCase _update${name.pascalCase};');
    buffer.writeln('  final Delete${name.pascalCase}UseCase _delete${name.pascalCase};');
    buffer.writeln();

    // Constructor
    buffer.writeln('  ${name.cubitName}({');
    buffer.writeln('    required GetAll${name.pluralPascalCase}UseCase getAll${name.pluralPascalCase},');
    buffer.writeln('    required Get${name.pascalCase}ByIdUseCase get${name.pascalCase}ById,');
    buffer.writeln('    required Create${name.pascalCase}UseCase create${name.pascalCase},');
    buffer.writeln('    required Update${name.pascalCase}UseCase update${name.pascalCase},');
    buffer.writeln('    required Delete${name.pascalCase}UseCase delete${name.pascalCase},');
    buffer.writeln('  })  : _getAll${name.pluralPascalCase} = getAll${name.pluralPascalCase},');
    buffer.writeln('        _get${name.pascalCase}ById = get${name.pascalCase}ById,');
    buffer.writeln('        _create${name.pascalCase} = create${name.pascalCase},');
    buffer.writeln('        _update${name.pascalCase} = update${name.pascalCase},');
    buffer.writeln('        _delete${name.pascalCase} = delete${name.pascalCase},');
    buffer.writeln('        super(const ${name.pascalCase}Initial());');
    buffer.writeln();

    // Cached data for pagination
    if (supportPagination) {
      buffer.writeln('  /// Current page for pagination.');
      buffer.writeln('  int _currentPage = 1;');
      buffer.writeln();
      buffer.writeln('  /// Items per page.');
      buffer.writeln('  static const int _perPage = 20;');
      buffer.writeln();
    }

    // GetAll method
    buffer.writeln('  /// Fetches all ${name.pluralCamelCase}.');
    if (supportPagination) {
      buffer.writeln('  ///');
      buffer.writeln('  /// [refresh] - If true, resets pagination and fetches from first page.');
      buffer.writeln('  Future<void> getAll${name.pluralPascalCase}({bool refresh = false}) async {');
      buffer.writeln('    if (refresh) {');
      buffer.writeln('      _currentPage = 1;');
      buffer.writeln('      safeEmit(const ${name.pascalCase}Loading());');
      buffer.writeln('    }');
      buffer.writeln();
      buffer.writeln('    final result = await _getAll${name.pluralPascalCase}(');
      buffer.writeln('      GetAll${name.pluralPascalCase}Params(');
      buffer.writeln('        page: _currentPage,');
      buffer.writeln('        perPage: _perPage,');
      buffer.writeln('        forceRefresh: refresh,');
      buffer.writeln('      ),');
      buffer.writeln('    );');
      buffer.writeln();
      buffer.writeln('    result.fold(');
      buffer.writeln('      (failure) => safeEmit(${name.pascalCase}Error(message: failure.message)),');
      buffer.writeln('      (data) {');
      buffer.writeln('        final currentState = state;');
      buffer.writeln('        final existingItems = currentState is ${name.pascalCase}Loaded && !refresh');
      buffer.writeln('            ? currentState.${name.pluralCamelCase}');
      buffer.writeln('            : <${name.entityName}>[];');
      buffer.writeln();
      buffer.writeln('        safeEmit(${name.pascalCase}Loaded(');
      buffer.writeln('          ${name.pluralCamelCase}: [...existingItems, ...data.items],');
      buffer.writeln('          meta: data.meta,');
      buffer.writeln('          hasMore: data.meta.currentPage < data.meta.lastPage,');
      buffer.writeln('        ));');
      buffer.writeln('      },');
      buffer.writeln('    );');
      buffer.writeln('  }');
    } else {
      buffer.writeln('  Future<void> getAll${name.pluralPascalCase}() async {');
      buffer.writeln('    safeEmit(const ${name.pascalCase}Loading());');
      buffer.writeln();
      buffer.writeln('    final result = await _getAll${name.pluralPascalCase}(const NoParams());');
      buffer.writeln();
      buffer.writeln('    result.fold(');
      buffer.writeln('      (failure) => safeEmit(${name.pascalCase}Error(message: failure.message)),');
      buffer.writeln('      (${name.pluralCamelCase}) => safeEmit(${name.pascalCase}Loaded(${name.pluralCamelCase}: ${name.pluralCamelCase})),');
      buffer.writeln('    );');
      buffer.writeln('  }');
    }
    buffer.writeln();

    // LoadMore method (pagination only)
    if (supportPagination) {
      buffer.writeln('  /// Loads more ${name.pluralCamelCase} (next page).');
      buffer.writeln('  Future<void> loadMore() async {');
      buffer.writeln('    final currentState = state;');
      buffer.writeln('    if (currentState is! ${name.pascalCase}Loaded || !currentState.hasMore || currentState.isLoadingMore) {');
      buffer.writeln('      return;');
      buffer.writeln('    }');
      buffer.writeln();
      buffer.writeln('    safeEmit(currentState.copyWith(isLoadingMore: true));');
      buffer.writeln('    _currentPage++;');
      buffer.writeln();
      buffer.writeln('    await getAll${name.pluralPascalCase}();');
      buffer.writeln('  }');
      buffer.writeln();
    }

    // GetById method
    buffer.writeln('  /// Fetches a single ${name.camelCase} by ID.');
    buffer.writeln('  Future<void> get${name.pascalCase}ById(String id) async {');
    buffer.writeln('    safeEmit(const ${name.pascalCase}Loading());');
    buffer.writeln();
    buffer.writeln('    final result = await _get${name.pascalCase}ById(id);');
    buffer.writeln();
    buffer.writeln('    result.fold(');
    buffer.writeln('      (failure) => safeEmit(${name.pascalCase}Error(message: failure.message)),');
    buffer.writeln('      (${name.camelCase}) => safeEmit(${name.pascalCase}DetailLoaded(${name.camelCase})),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln();

    // Create method
    buffer.writeln('  /// Creates a new ${name.camelCase}.');
    buffer.writeln('  Future<void> create${name.pascalCase}(${name.entityName} ${name.camelCase}) async {');
    buffer.writeln("    safeEmit(const ${name.pascalCase}Loading(message: 'Creating...'));");
    buffer.writeln();
    buffer.writeln('    final result = await _create${name.pascalCase}(${name.camelCase});');
    buffer.writeln();
    buffer.writeln('    result.fold(');
    buffer.writeln('      (failure) => safeEmit(${name.pascalCase}Error(message: failure.message)),');
    buffer.writeln('      (created) => safeEmit(${name.pascalCase}Success(');
    buffer.writeln("        message: '${name.titleCase} created successfully',");
    buffer.writeln('        ${name.camelCase}: created,');
    buffer.writeln('      )),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln();

    // Update method
    buffer.writeln('  /// Updates an existing ${name.camelCase}.');
    buffer.writeln('  Future<void> update${name.pascalCase}(${name.entityName} ${name.camelCase}) async {');
    buffer.writeln("    safeEmit(const ${name.pascalCase}Loading(message: 'Updating...'));");
    buffer.writeln();
    buffer.writeln('    final result = await _update${name.pascalCase}(${name.camelCase});');
    buffer.writeln();
    buffer.writeln('    result.fold(');
    buffer.writeln('      (failure) => safeEmit(${name.pascalCase}Error(message: failure.message)),');
    buffer.writeln('      (updated) => safeEmit(${name.pascalCase}Success(');
    buffer.writeln("        message: '${name.titleCase} updated successfully',");
    buffer.writeln('        ${name.camelCase}: updated,');
    buffer.writeln('      )),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln();

    // Delete method
    buffer.writeln('  /// Deletes a ${name.camelCase} by ID.');
    buffer.writeln('  Future<void> delete${name.pascalCase}(String id) async {');
    buffer.writeln("    safeEmit(const ${name.pascalCase}Loading(message: 'Deleting...'));");
    buffer.writeln();
    buffer.writeln('    final result = await _delete${name.pascalCase}(id);');
    buffer.writeln();
    buffer.writeln('    result.fold(');
    buffer.writeln('      (failure) => safeEmit(${name.pascalCase}Error(message: failure.message)),');
    buffer.writeln("      (_) => safeEmit(const ${name.pascalCase}Success(message: '${name.titleCase} deleted successfully')),");
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln();

    // Reset method
    buffer.writeln('  /// Resets the state to initial.');
    buffer.writeln('  void reset() {');
    if (supportPagination) {
      buffer.writeln('    _currentPage = 1;');
    }
    buffer.writeln('    safeEmit(const ${name.pascalCase}Initial());');
    buffer.writeln('  }');

    buffer.writeln('}');

    return buffer.toString();
  }
}
