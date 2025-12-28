/// Template for generating mapper files.
library;

import '../../core/name_converter.dart';

/// Generates mapper file content.
class MapperTemplate {
  final NameConverter name;
  final String packageName;

  MapperTemplate(this.name, {required this.packageName});

  String generate() {
    return '''
import '../../domain/entities/${name.entityFilePath}';
import '../models/${name.modelFilePath}';

/// Mapper for converting between ${name.modelName} and ${name.entityName}.
///
/// This class provides static methods to transform data layer models
/// to domain layer entities and vice versa.
abstract class ${name.mapperName} {
  /// Converts a [${name.modelName}] to a [${name.entityName}].
  static ${name.entityName} toEntity(${name.modelName} model) {
    return ${name.entityName}(
      id: model.id,
      name: model.name,
      description: model.description,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }

  /// Converts a [${name.entityName}] to a [${name.modelName}].
  static ${name.modelName} toModel(${name.entityName} entity) {
    return ${name.modelName}(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Converts a list of [${name.modelName}] to a list of [${name.entityName}].
  static List<${name.entityName}> toEntityList(List<${name.modelName}> models) {
    return models.map(toEntity).toList();
  }

  /// Converts a list of [${name.entityName}] to a list of [${name.modelName}].
  static List<${name.modelName}> toModelList(List<${name.entityName}> entities) {
    return entities.map(toModel).toList();
  }

  /// Converts nullable [${name.modelName}] to nullable [${name.entityName}].
  static ${name.entityName}? toEntityOrNull(${name.modelName}? model) {
    return model != null ? toEntity(model) : null;
  }

  /// Converts nullable [${name.entityName}] to nullable [${name.modelName}].
  static ${name.modelName}? toModelOrNull(${name.entityName}? entity) {
    return entity != null ? toModel(entity) : null;
  }
}
''';
  }
}
