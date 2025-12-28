/// Template for generating entity files.
library;

import '../../core/name_converter.dart';

/// Generates entity file content.
class EntityTemplate {
  final NameConverter name;
  final bool useFreezed;

  EntityTemplate(this.name, {this.useFreezed = false});

  String generate() {
    if (useFreezed) {
      return _generateFreezedEntity();
    }
    return _generateEquatableEntity();
  }

  String _generateEquatableEntity() {
    return '''
import 'package:equatable/equatable.dart';

/// ${name.titleCase} domain entity.
///
/// This represents the core business object for ${name.titleCase}.
/// It should contain only the data needed by the business logic,
/// independent of any external data sources.
class ${name.entityName} extends Equatable {
  /// Unique identifier.
  final String id;

  /// Name or title.
  final String name;

  /// Description or details.
  final String? description;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  // TODO: Add more fields specific to ${name.titleCase}

  const ${name.entityName}({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
    this.updatedAt,
  });

  /// Creates a copy with modified fields.
  ${name.entityName} copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ${name.entityName}(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Empty entity for initial states.
  static ${name.entityName} empty() {
    return ${name.entityName}(
      id: '',
      name: '',
      createdAt: DateTime.now(),
    );
  }

  /// Check if entity is empty.
  bool get isEmpty => id.isEmpty;

  /// Check if entity is not empty.
  bool get isNotEmpty => !isEmpty;

  @override
  List<Object?> get props => [id, name, description, createdAt, updatedAt];

  @override
  String toString() => '${name.entityName}(id: \$id, name: \$name)';
}
''';
  }

  String _generateFreezedEntity() {
    return '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '${name.snakeCase}_entity.freezed.dart';

/// ${name.titleCase} domain entity.
///
/// This represents the core business object for ${name.titleCase}.
/// It should contain only the data needed by the business logic,
/// independent of any external data sources.
@freezed
class ${name.entityName} with _\$${name.entityName} {
  const ${name.entityName}._();

  const factory ${name.entityName}({
    /// Unique identifier.
    required String id,

    /// Name or title.
    required String name,

    /// Description or details.
    String? description,

    /// Creation timestamp.
    required DateTime createdAt,

    /// Last update timestamp.
    DateTime? updatedAt,

    // TODO: Add more fields specific to ${name.titleCase}
  }) = _${name.entityName};

  /// Empty entity for initial states.
  factory ${name.entityName}.empty() {
    return ${name.entityName}(
      id: '',
      name: '',
      createdAt: DateTime.now(),
    );
  }

  /// Check if entity is empty.
  bool get isEmpty => id.isEmpty;

  /// Check if entity is not empty.
  bool get isNotEmpty => !isEmpty;
}
''';
  }
}
