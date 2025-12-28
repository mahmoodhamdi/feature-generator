/// Template for generating model files.
library;

import '../../core/name_converter.dart';

/// Generates model file content.
class ModelTemplate {
  final NameConverter name;
  final bool useFreezed;
  final bool useHive;

  ModelTemplate(
    this.name, {
    this.useFreezed = false,
    this.useHive = false,
  });

  String generate() {
    if (useFreezed) {
      return _generateFreezedModel();
    }
    return _generateJsonSerializableModel();
  }

  String _generateJsonSerializableModel() {
    final buffer = StringBuffer();

    buffer.writeln("import 'package:json_annotation/json_annotation.dart';");
    if (useHive) {
      buffer.writeln("import 'package:hive/hive.dart';");
    }
    buffer.writeln();
    buffer.writeln("part '${name.snakeCase}_model.g.dart';");
    buffer.writeln();

    // Hive type adapter
    if (useHive) {
      buffer.writeln("// TODO: Update typeId to a unique value for this model");
      buffer.writeln('@HiveType(typeId: 0)');
    }
    buffer.writeln('@JsonSerializable()');
    buffer.writeln('class ${name.modelName} {');

    // Fields
    if (useHive) buffer.writeln('  @HiveField(0)');
    buffer.writeln('  @JsonKey(name: \'id\')');
    buffer.writeln('  final String id;');
    buffer.writeln();

    if (useHive) buffer.writeln('  @HiveField(1)');
    buffer.writeln('  @JsonKey(name: \'name\')');
    buffer.writeln('  final String name;');
    buffer.writeln();

    if (useHive) buffer.writeln('  @HiveField(2)');
    buffer.writeln('  @JsonKey(name: \'description\')');
    buffer.writeln('  final String? description;');
    buffer.writeln();

    if (useHive) buffer.writeln('  @HiveField(3)');
    buffer.writeln('  @JsonKey(name: \'created_at\')');
    buffer.writeln('  final DateTime createdAt;');
    buffer.writeln();

    if (useHive) buffer.writeln('  @HiveField(4)');
    buffer.writeln('  @JsonKey(name: \'updated_at\')');
    buffer.writeln('  final DateTime? updatedAt;');
    buffer.writeln();

    buffer.writeln('  // TODO: Add more fields specific to ${name.titleCase}');
    buffer.writeln();

    // Constructor
    buffer.writeln('  const ${name.modelName}({');
    buffer.writeln('    required this.id,');
    buffer.writeln('    required this.name,');
    buffer.writeln('    this.description,');
    buffer.writeln('    required this.createdAt,');
    buffer.writeln('    this.updatedAt,');
    buffer.writeln('  });');
    buffer.writeln();

    // fromJson factory
    buffer.writeln('  factory ${name.modelName}.fromJson(Map<String, dynamic> json) =>');
    buffer.writeln('      _\$${name.modelName}FromJson(json);');
    buffer.writeln();

    // toJson method
    buffer.writeln('  Map<String, dynamic> toJson() => _\$${name.modelName}ToJson(this);');
    buffer.writeln();

    // copyWith method
    buffer.writeln('  ${name.modelName} copyWith({');
    buffer.writeln('    String? id,');
    buffer.writeln('    String? name,');
    buffer.writeln('    String? description,');
    buffer.writeln('    DateTime? createdAt,');
    buffer.writeln('    DateTime? updatedAt,');
    buffer.writeln('  }) {');
    buffer.writeln('    return ${name.modelName}(');
    buffer.writeln('      id: id ?? this.id,');
    buffer.writeln('      name: name ?? this.name,');
    buffer.writeln('      description: description ?? this.description,');
    buffer.writeln('      createdAt: createdAt ?? this.createdAt,');
    buffer.writeln('      updatedAt: updatedAt ?? this.updatedAt,');
    buffer.writeln('    );');
    buffer.writeln('  }');

    buffer.writeln('}');

    return buffer.toString();
  }

  String _generateFreezedModel() {
    final buffer = StringBuffer();

    buffer.writeln("import 'package:freezed_annotation/freezed_annotation.dart';");
    if (useHive) {
      buffer.writeln("import 'package:hive/hive.dart';");
    }
    buffer.writeln();
    buffer.writeln("part '${name.snakeCase}_model.freezed.dart';");
    buffer.writeln("part '${name.snakeCase}_model.g.dart';");
    buffer.writeln();

    if (useHive) {
      buffer.writeln("// TODO: Update typeId to a unique value for this model");
      buffer.writeln('@HiveType(typeId: 0)');
    }
    buffer.writeln('@freezed');
    buffer.writeln('class ${name.modelName} with _\$${name.modelName} {');
    buffer.writeln('  const factory ${name.modelName}({');

    // Fields
    if (useHive) buffer.writeln('    @HiveField(0)');
    buffer.writeln('    @JsonKey(name: \'id\') required String id,');
    buffer.writeln();

    if (useHive) buffer.writeln('    @HiveField(1)');
    buffer.writeln('    @JsonKey(name: \'name\') required String name,');
    buffer.writeln();

    if (useHive) buffer.writeln('    @HiveField(2)');
    buffer.writeln('    @JsonKey(name: \'description\') String? description,');
    buffer.writeln();

    if (useHive) buffer.writeln('    @HiveField(3)');
    buffer.writeln('    @JsonKey(name: \'created_at\') required DateTime createdAt,');
    buffer.writeln();

    if (useHive) buffer.writeln('    @HiveField(4)');
    buffer.writeln('    @JsonKey(name: \'updated_at\') DateTime? updatedAt,');
    buffer.writeln();

    buffer.writeln('    // TODO: Add more fields specific to ${name.titleCase}');

    buffer.writeln('  }) = _${name.modelName};');
    buffer.writeln();

    buffer.writeln('  factory ${name.modelName}.fromJson(Map<String, dynamic> json) =>');
    buffer.writeln('      _\$${name.modelName}FromJson(json);');

    buffer.writeln('}');

    return buffer.toString();
  }
}
