/// Templates for generating datasource files.
library;

import '../../core/name_converter.dart';

/// Generates remote datasource file content.
class RemoteDataSourceTemplate {
  final NameConverter name;
  final String packageName;
  final bool supportPagination;

  RemoteDataSourceTemplate(
    this.name, {
    required this.packageName,
    this.supportPagination = false,
  });

  String generate() {
    final buffer = StringBuffer();

    buffer.writeln("import 'package:$packageName/core/api/api_consumer.dart';");
    buffer.writeln("import 'package:$packageName/core/api/end_points.dart';");
    buffer.writeln("import '../models/${name.modelFilePath}';");
    buffer.writeln();

    // Interface
    buffer.writeln('/// Remote data source interface for ${name.titleCase}.');
    buffer.writeln('abstract class ${name.remoteDataSourceName} {');

    if (supportPagination) {
      buffer.writeln('  /// Fetches paginated ${name.pluralCamelCase} from the API.');
      buffer.writeln('  Future<({List<${name.modelName}> items, int total, int lastPage})> getAll({');
      buffer.writeln('    int page = 1,');
      buffer.writeln('    int perPage = 20,');
      buffer.writeln('  });');
    } else {
      buffer.writeln('  /// Fetches all ${name.pluralCamelCase} from the API.');
      buffer.writeln('  Future<List<${name.modelName}>> getAll();');
    }
    buffer.writeln();

    buffer.writeln('  /// Fetches a single ${name.camelCase} by ID.');
    buffer.writeln('  Future<${name.modelName}> getById(String id);');
    buffer.writeln();

    buffer.writeln('  /// Creates a new ${name.camelCase}.');
    buffer.writeln('  Future<${name.modelName}> create(${name.modelName} ${name.camelCase});');
    buffer.writeln();

    buffer.writeln('  /// Updates an existing ${name.camelCase}.');
    buffer.writeln('  Future<${name.modelName}> update(${name.modelName} ${name.camelCase});');
    buffer.writeln();

    buffer.writeln('  /// Deletes a ${name.camelCase} by ID.');
    buffer.writeln('  Future<void> delete(String id);');
    buffer.writeln('}');
    buffer.writeln();

    // Implementation
    buffer.writeln('/// Implementation of [${name.remoteDataSourceName}].');
    buffer.writeln('class ${name.remoteDataSourceName}Impl implements ${name.remoteDataSourceName} {');
    buffer.writeln('  final ApiConsumer _apiConsumer;');
    buffer.writeln();
    buffer.writeln('  ${name.remoteDataSourceName}Impl({required ApiConsumer apiConsumer})');
    buffer.writeln('      : _apiConsumer = apiConsumer;');
    buffer.writeln();

    // GetAll implementation
    buffer.writeln('  @override');
    if (supportPagination) {
      buffer.writeln('  Future<({List<${name.modelName}> items, int total, int lastPage})> getAll({');
      buffer.writeln('    int page = 1,');
      buffer.writeln('    int perPage = 20,');
      buffer.writeln('  }) async {');
      buffer.writeln('    final response = await _apiConsumer.get(');
      buffer.writeln("      EndPoints.${name.pluralCamelCase},");
      buffer.writeln('      queryParameters: {');
      buffer.writeln("        'page': page,");
      buffer.writeln("        'per_page': perPage,");
      buffer.writeln('      },');
      buffer.writeln('    );');
      buffer.writeln();
      buffer.writeln("    final data = response['data'] as List;");
      buffer.writeln('    final items = data');
      buffer.writeln('        .map((json) => ${name.modelName}.fromJson(json as Map<String, dynamic>))');
      buffer.writeln('        .toList();');
      buffer.writeln();
      buffer.writeln("    final meta = response['meta'] as Map<String, dynamic>?;");
      buffer.writeln('    return (');
      buffer.writeln('      items: items,');
      buffer.writeln("      total: meta?['total'] as int? ?? items.length,");
      buffer.writeln("      lastPage: meta?['last_page'] as int? ?? 1,");
      buffer.writeln('    );');
      buffer.writeln('  }');
    } else {
      buffer.writeln('  Future<List<${name.modelName}>> getAll() async {');
      buffer.writeln('    final response = await _apiConsumer.get(EndPoints.${name.pluralCamelCase});');
      buffer.writeln();
      buffer.writeln("    final data = response['data'] as List;");
      buffer.writeln('    return data');
      buffer.writeln('        .map((json) => ${name.modelName}.fromJson(json as Map<String, dynamic>))');
      buffer.writeln('        .toList();');
      buffer.writeln('  }');
    }
    buffer.writeln();

    // GetById implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<${name.modelName}> getById(String id) async {');
    buffer.writeln("    final response = await _apiConsumer.get('\${EndPoints.${name.pluralCamelCase}}/\$id');");
    buffer.writeln();
    buffer.writeln("    final data = response['data'] as Map<String, dynamic>;");
    buffer.writeln('    return ${name.modelName}.fromJson(data);');
    buffer.writeln('  }');
    buffer.writeln();

    // Create implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<${name.modelName}> create(${name.modelName} ${name.camelCase}) async {');
    buffer.writeln('    final response = await _apiConsumer.post(');
    buffer.writeln('      EndPoints.${name.pluralCamelCase},');
    buffer.writeln('      body: ${name.camelCase}.toJson(),');
    buffer.writeln('    );');
    buffer.writeln();
    buffer.writeln("    final data = response['data'] as Map<String, dynamic>;");
    buffer.writeln('    return ${name.modelName}.fromJson(data);');
    buffer.writeln('  }');
    buffer.writeln();

    // Update implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<${name.modelName}> update(${name.modelName} ${name.camelCase}) async {');
    buffer.writeln('    final response = await _apiConsumer.put(');
    buffer.writeln("      '\${EndPoints.${name.pluralCamelCase}}/\${${name.camelCase}.id}',");
    buffer.writeln('      body: ${name.camelCase}.toJson(),');
    buffer.writeln('    );');
    buffer.writeln();
    buffer.writeln("    final data = response['data'] as Map<String, dynamic>;");
    buffer.writeln('    return ${name.modelName}.fromJson(data);');
    buffer.writeln('  }');
    buffer.writeln();

    // Delete implementation
    buffer.writeln('  @override');
    buffer.writeln('  Future<void> delete(String id) async {');
    buffer.writeln("    await _apiConsumer.delete('\${EndPoints.${name.pluralCamelCase}}/\$id');");
    buffer.writeln('  }');

    buffer.writeln('}');

    return buffer.toString();
  }
}

/// Generates local datasource file content.
class LocalDataSourceTemplate {
  final NameConverter name;
  final String packageName;
  final bool useHive;

  LocalDataSourceTemplate(
    this.name, {
    required this.packageName,
    this.useHive = false,
  });

  String generate() {
    if (useHive) {
      return _generateHiveDataSource();
    }
    return _generateSharedPrefsDataSource();
  }

  String _generateHiveDataSource() {
    return '''
import 'package:hive/hive.dart';

import '../models/${name.modelFilePath}';

/// Local data source interface for ${name.titleCase} using Hive.
abstract class ${name.localDataSourceName} {
  /// Gets all cached ${name.pluralCamelCase}.
  Future<List<${name.modelName}>> getCached${name.pluralPascalCase}();

  /// Caches a list of ${name.pluralCamelCase}.
  Future<void> cache${name.pluralPascalCase}(List<${name.modelName}> ${name.pluralCamelCase});

  /// Gets a cached ${name.camelCase} by ID.
  Future<${name.modelName}?> getCached${name.pascalCase}(String id);

  /// Caches a single ${name.camelCase}.
  Future<void> cache${name.pascalCase}(${name.modelName} ${name.camelCase});

  /// Removes a cached ${name.camelCase}.
  Future<void> removeCached${name.pascalCase}(String id);

  /// Clears all cached ${name.pluralCamelCase}.
  Future<void> clearCache();

  /// Check if cache is valid (not expired).
  Future<bool> isCacheValid();
}

/// Implementation of [${name.localDataSourceName}] using Hive.
class ${name.localDataSourceName}Impl implements ${name.localDataSourceName} {
  static const String _boxName = '${name.snakeCase}_box';
  static const String _cacheKeyList = '${name.snakeCase}_list';
  static const String _cacheTimestampKey = '${name.snakeCase}_cache_timestamp';
  static const Duration _cacheValidity = Duration(hours: 24);

  Box<dynamic>? _box;

  Future<Box<dynamic>> get _openBox async {
    _box ??= await Hive.openBox(_boxName);
    return _box!;
  }

  @override
  Future<List<${name.modelName}>> getCached${name.pluralPascalCase}() async {
    final box = await _openBox;
    final cached = box.get(_cacheKeyList) as List?;

    if (cached == null) return [];

    return cached.cast<${name.modelName}>();
  }

  @override
  Future<void> cache${name.pluralPascalCase}(List<${name.modelName}> ${name.pluralCamelCase}) async {
    final box = await _openBox;
    await box.put(_cacheKeyList, ${name.pluralCamelCase});
    await box.put(_cacheTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<${name.modelName}?> getCached${name.pascalCase}(String id) async {
    final box = await _openBox;
    return box.get(id) as ${name.modelName}?;
  }

  @override
  Future<void> cache${name.pascalCase}(${name.modelName} ${name.camelCase}) async {
    final box = await _openBox;
    await box.put(${name.camelCase}.id, ${name.camelCase});
  }

  @override
  Future<void> removeCached${name.pascalCase}(String id) async {
    final box = await _openBox;
    await box.delete(id);
  }

  @override
  Future<void> clearCache() async {
    final box = await _openBox;
    await box.clear();
  }

  @override
  Future<bool> isCacheValid() async {
    final box = await _openBox;
    final timestamp = box.get(_cacheTimestampKey) as int?;

    if (timestamp == null) return false;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cacheTime) < _cacheValidity;
  }
}
''';
  }

  String _generateSharedPrefsDataSource() {
    return '''
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/${name.modelFilePath}';

/// Local data source interface for ${name.titleCase} using SharedPreferences.
abstract class ${name.localDataSourceName} {
  /// Gets all cached ${name.pluralCamelCase}.
  Future<List<${name.modelName}>> getCached${name.pluralPascalCase}();

  /// Caches a list of ${name.pluralCamelCase}.
  Future<void> cache${name.pluralPascalCase}(List<${name.modelName}> ${name.pluralCamelCase});

  /// Clears the cache.
  Future<void> clearCache();

  /// Check if cache is valid.
  Future<bool> isCacheValid();
}

/// Implementation of [${name.localDataSourceName}] using SharedPreferences.
class ${name.localDataSourceName}Impl implements ${name.localDataSourceName} {
  static const String _cacheKey = '${name.snakeCase}_cache';
  static const String _cacheTimestampKey = '${name.snakeCase}_cache_timestamp';
  static const Duration _cacheValidity = Duration(hours: 24);

  @override
  Future<List<${name.modelName}>> getCached${name.pluralPascalCase}() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cacheKey);

    if (jsonString == null) return [];

    final jsonList = jsonDecode(jsonString) as List;
    return jsonList
        .map((json) => ${name.modelName}.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cache${name.pluralPascalCase}(List<${name.modelName}> ${name.pluralCamelCase}) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = ${name.pluralCamelCase}.map((e) => e.toJson()).toList();
    await prefs.setString(_cacheKey, jsonEncode(jsonList));
    await prefs.setInt(_cacheTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
    await prefs.remove(_cacheTimestampKey);
  }

  @override
  Future<bool> isCacheValid() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_cacheTimestampKey);

    if (timestamp == null) return false;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cacheTime) < _cacheValidity;
  }
}
''';
  }
}
