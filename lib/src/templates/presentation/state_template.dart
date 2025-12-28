/// Template for generating state files.
library;

import '../../core/name_converter.dart';

/// Generates state file content.
class StateTemplate {
  final NameConverter name;
  final String packageName;
  final bool useFreezed;
  final bool supportPagination;

  StateTemplate(
    this.name, {
    required this.packageName,
    this.useFreezed = false,
    this.supportPagination = false,
  });

  String generate() {
    if (useFreezed) {
      return _generateFreezedState();
    }
    return _generateEquatableState();
  }

  String _generateEquatableState() {
    final buffer = StringBuffer();

    buffer.writeln("import 'package:equatable/equatable.dart';");
    buffer.writeln();
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/domain/entities/${name.entityFilePath}';");
    if (supportPagination) {
      buffer.writeln("import 'package:$packageName/core/models/pagination_meta.dart';");
    }
    buffer.writeln();

    buffer.writeln('/// Base state for ${name.pascalCase} feature.');
    buffer.writeln('sealed class ${name.stateName} extends Equatable {');
    buffer.writeln('  const ${name.stateName}();');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  List<Object?> get props => [];');
    buffer.writeln('}');
    buffer.writeln();

    // Initial state
    buffer.writeln('/// Initial state before any action.');
    buffer.writeln('final class ${name.pascalCase}Initial extends ${name.stateName} {');
    buffer.writeln('  const ${name.pascalCase}Initial();');
    buffer.writeln('}');
    buffer.writeln();

    // Loading state
    buffer.writeln('/// Loading state while fetching data.');
    buffer.writeln('final class ${name.pascalCase}Loading extends ${name.stateName} {');
    buffer.writeln('  /// Optional message to show during loading.');
    buffer.writeln('  final String? message;');
    buffer.writeln();
    buffer.writeln('  const ${name.pascalCase}Loading({this.message});');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  List<Object?> get props => [message];');
    buffer.writeln('}');
    buffer.writeln();

    // Loaded state
    buffer.writeln('/// State when ${name.pluralCamelCase} are successfully loaded.');
    buffer.writeln('final class ${name.pascalCase}Loaded extends ${name.stateName} {');
    buffer.writeln('  /// List of loaded ${name.pluralCamelCase}.');
    buffer.writeln('  final List<${name.entityName}> ${name.pluralCamelCase};');
    buffer.writeln();
    if (supportPagination) {
      buffer.writeln('  /// Pagination metadata.');
      buffer.writeln('  final PaginationMeta meta;');
      buffer.writeln();
      buffer.writeln('  /// Whether more pages are available.');
      buffer.writeln('  final bool hasMore;');
      buffer.writeln();
      buffer.writeln('  /// Whether currently loading more.');
      buffer.writeln('  final bool isLoadingMore;');
      buffer.writeln();
    }
    buffer.writeln('  const ${name.pascalCase}Loaded({');
    buffer.writeln('    required this.${name.pluralCamelCase},');
    if (supportPagination) {
      buffer.writeln('    required this.meta,');
      buffer.writeln('    this.hasMore = true,');
      buffer.writeln('    this.isLoadingMore = false,');
    }
    buffer.writeln('  });');
    buffer.writeln();
    if (supportPagination) {
      buffer.writeln('  /// Creates a copy with updated fields.');
      buffer.writeln('  ${name.pascalCase}Loaded copyWith({');
      buffer.writeln('    List<${name.entityName}>? ${name.pluralCamelCase},');
      buffer.writeln('    PaginationMeta? meta,');
      buffer.writeln('    bool? hasMore,');
      buffer.writeln('    bool? isLoadingMore,');
      buffer.writeln('  }) {');
      buffer.writeln('    return ${name.pascalCase}Loaded(');
      buffer.writeln('      ${name.pluralCamelCase}: ${name.pluralCamelCase} ?? this.${name.pluralCamelCase},');
      buffer.writeln('      meta: meta ?? this.meta,');
      buffer.writeln('      hasMore: hasMore ?? this.hasMore,');
      buffer.writeln('      isLoadingMore: isLoadingMore ?? this.isLoadingMore,');
      buffer.writeln('    );');
      buffer.writeln('  }');
      buffer.writeln();
    }
    buffer.writeln('  @override');
    if (supportPagination) {
      buffer.writeln('  List<Object?> get props => [${name.pluralCamelCase}, meta, hasMore, isLoadingMore];');
    } else {
      buffer.writeln('  List<Object?> get props => [${name.pluralCamelCase}];');
    }
    buffer.writeln('}');
    buffer.writeln();

    // Detail loaded state
    buffer.writeln('/// State when a single ${name.camelCase} is loaded.');
    buffer.writeln('final class ${name.pascalCase}DetailLoaded extends ${name.stateName} {');
    buffer.writeln('  /// The loaded ${name.camelCase}.');
    buffer.writeln('  final ${name.entityName} ${name.camelCase};');
    buffer.writeln();
    buffer.writeln('  const ${name.pascalCase}DetailLoaded(this.${name.camelCase});');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  List<Object?> get props => [${name.camelCase}];');
    buffer.writeln('}');
    buffer.writeln();

    // Success state
    buffer.writeln('/// State after a successful operation (create/update/delete).');
    buffer.writeln('final class ${name.pascalCase}Success extends ${name.stateName} {');
    buffer.writeln('  /// Success message.');
    buffer.writeln('  final String message;');
    buffer.writeln();
    buffer.writeln('  /// The affected ${name.camelCase} (if applicable).');
    buffer.writeln('  final ${name.entityName}? ${name.camelCase};');
    buffer.writeln();
    buffer.writeln('  const ${name.pascalCase}Success({');
    buffer.writeln('    required this.message,');
    buffer.writeln('    this.${name.camelCase},');
    buffer.writeln('  });');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  List<Object?> get props => [message, ${name.camelCase}];');
    buffer.writeln('}');
    buffer.writeln();

    // Error state
    buffer.writeln('/// State when an error occurs.');
    buffer.writeln('final class ${name.pascalCase}Error extends ${name.stateName} {');
    buffer.writeln('  /// Error message.');
    buffer.writeln('  final String message;');
    buffer.writeln();
    buffer.writeln('  /// Optional error code.');
    buffer.writeln('  final String? code;');
    buffer.writeln();
    buffer.writeln('  const ${name.pascalCase}Error({');
    buffer.writeln('    required this.message,');
    buffer.writeln('    this.code,');
    buffer.writeln('  });');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  List<Object?> get props => [message, code];');
    buffer.writeln('}');

    return buffer.toString();
  }

  String _generateFreezedState() {
    final buffer = StringBuffer();

    buffer.writeln("import 'package:freezed_annotation/freezed_annotation.dart';");
    buffer.writeln();
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/domain/entities/${name.entityFilePath}';");
    if (supportPagination) {
      buffer.writeln("import 'package:$packageName/core/models/pagination_meta.dart';");
    }
    buffer.writeln();
    buffer.writeln("part '${name.snakeCase}_state.freezed.dart';");
    buffer.writeln();

    buffer.writeln('/// State for ${name.pascalCase} feature.');
    buffer.writeln('@freezed');
    buffer.writeln('class ${name.stateName} with _\$${name.stateName} {');
    buffer.writeln('  /// Initial state.');
    buffer.writeln('  const factory ${name.stateName}.initial() = ${name.pascalCase}Initial;');
    buffer.writeln();
    buffer.writeln('  /// Loading state.');
    buffer.writeln('  const factory ${name.stateName}.loading({String? message}) = ${name.pascalCase}Loading;');
    buffer.writeln();
    buffer.writeln('  /// Loaded state with list of ${name.pluralCamelCase}.');
    buffer.writeln('  const factory ${name.stateName}.loaded({');
    buffer.writeln('    required List<${name.entityName}> ${name.pluralCamelCase},');
    if (supportPagination) {
      buffer.writeln('    required PaginationMeta meta,');
      buffer.writeln('    @Default(true) bool hasMore,');
      buffer.writeln('    @Default(false) bool isLoadingMore,');
    }
    buffer.writeln('  }) = ${name.pascalCase}Loaded;');
    buffer.writeln();
    buffer.writeln('  /// Detail loaded state.');
    buffer.writeln('  const factory ${name.stateName}.detailLoaded(${name.entityName} ${name.camelCase}) =');
    buffer.writeln('      ${name.pascalCase}DetailLoaded;');
    buffer.writeln();
    buffer.writeln('  /// Success state after operation.');
    buffer.writeln('  const factory ${name.stateName}.success({');
    buffer.writeln('    required String message,');
    buffer.writeln('    ${name.entityName}? ${name.camelCase},');
    buffer.writeln('  }) = ${name.pascalCase}Success;');
    buffer.writeln();
    buffer.writeln('  /// Error state.');
    buffer.writeln('  const factory ${name.stateName}.error({');
    buffer.writeln('    required String message,');
    buffer.writeln('    String? code,');
    buffer.writeln('  }) = ${name.pascalCase}Error;');
    buffer.writeln('}');

    return buffer.toString();
  }
}
