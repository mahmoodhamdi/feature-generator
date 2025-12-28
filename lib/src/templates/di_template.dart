/// Template for generating dependency injection file.
library;

import '../core/name_converter.dart';

/// Generates DI registration file content.
class DITemplate {
  final NameConverter name;
  final String packageName;
  final bool useHive;

  DITemplate(
    this.name, {
    required this.packageName,
    this.useHive = false,
  });

  /// Generate the DI registration file.
  String generate() {
    final buffer = StringBuffer();

    buffer.writeln("import 'package:get_it/get_it.dart';");
    buffer.writeln();
    buffer.writeln("import 'package:$packageName/core/api/api_consumer.dart';");
    buffer.writeln("import 'package:$packageName/core/services/network/network_info.dart';");
    buffer.writeln();
    buffer.writeln("// Data Layer");
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/data/datasources/${name.remoteDataSourceFilePath}';");
    if (useHive) {
      buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/data/datasources/${name.localDataSourceFilePath}';");
    }
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/data/repositories/${name.repositoryImplFilePath}';");
    buffer.writeln();
    buffer.writeln("// Domain Layer");
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/domain/repositories/${name.repositoryInterfaceFilePath}';");
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/domain/usecases/usecases.dart';");
    buffer.writeln();
    buffer.writeln("// Presentation Layer");
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/presentation/cubit/${name.cubitFilePath}';");
    buffer.writeln();

    buffer.writeln('/// Registers all dependencies for ${name.titleCase} feature.');
    buffer.writeln('void setup${name.pascalCase}DI() {');
    buffer.writeln('  final sl = GetIt.instance;');
    buffer.writeln();

    // Data Sources
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  // Data Sources');
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  sl.registerLazySingleton<${name.remoteDataSourceName}>(');
    buffer.writeln('    () => ${name.remoteDataSourceName}Impl(apiConsumer: sl<ApiConsumer>()),');
    buffer.writeln('  );');
    buffer.writeln();

    if (useHive) {
      buffer.writeln('  sl.registerLazySingleton<${name.localDataSourceName}>(');
      buffer.writeln('    () => ${name.localDataSourceName}Impl(),');
      buffer.writeln('  );');
      buffer.writeln();
    }

    // Repository
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  // Repository');
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  sl.registerLazySingleton<${name.repositoryInterfaceName}>(');
    buffer.writeln('    () => ${name.repositoryImplName}(');
    buffer.writeln('      remoteDataSource: sl<${name.remoteDataSourceName}>(),');
    if (useHive) {
      buffer.writeln('      localDataSource: sl<${name.localDataSourceName}>(),');
    }
    buffer.writeln('      networkInfo: sl<INetworkInfo>(),');
    buffer.writeln('    ),');
    buffer.writeln('  );');
    buffer.writeln();

    // Use Cases
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  // Use Cases');
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  sl.registerLazySingleton(');
    buffer.writeln('    () => GetAll${name.pluralPascalCase}UseCase(sl<${name.repositoryInterfaceName}>()),');
    buffer.writeln('  );');
    buffer.writeln('  sl.registerLazySingleton(');
    buffer.writeln('    () => Get${name.pascalCase}ByIdUseCase(sl<${name.repositoryInterfaceName}>()),');
    buffer.writeln('  );');
    buffer.writeln('  sl.registerLazySingleton(');
    buffer.writeln('    () => Create${name.pascalCase}UseCase(sl<${name.repositoryInterfaceName}>()),');
    buffer.writeln('  );');
    buffer.writeln('  sl.registerLazySingleton(');
    buffer.writeln('    () => Update${name.pascalCase}UseCase(sl<${name.repositoryInterfaceName}>()),');
    buffer.writeln('  );');
    buffer.writeln('  sl.registerLazySingleton(');
    buffer.writeln('    () => Delete${name.pascalCase}UseCase(sl<${name.repositoryInterfaceName}>()),');
    buffer.writeln('  );');
    buffer.writeln();

    // Cubit
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  // Cubit');
    buffer.writeln('  // ═══════════════════════════════════════════════════════════════');
    buffer.writeln('  sl.registerFactory(');
    buffer.writeln('    () => ${name.cubitName}(');
    buffer.writeln('      getAll${name.pluralPascalCase}: sl<GetAll${name.pluralPascalCase}UseCase>(),');
    buffer.writeln('      get${name.pascalCase}ById: sl<Get${name.pascalCase}ByIdUseCase>(),');
    buffer.writeln('      create${name.pascalCase}: sl<Create${name.pascalCase}UseCase>(),');
    buffer.writeln('      update${name.pascalCase}: sl<Update${name.pascalCase}UseCase>(),');
    buffer.writeln('      delete${name.pascalCase}: sl<Delete${name.pascalCase}UseCase>(),');
    buffer.writeln('    ),');
    buffer.writeln('  );');
    buffer.writeln('}');

    return buffer.toString();
  }

  /// Generate INJECTION.txt with copy-paste ready code.
  String generateInjectionTxt() {
    final buffer = StringBuffer();

    buffer.writeln('═══════════════════════════════════════════════════════════════════════════════');
    buffer.writeln('  ${name.titleCase.toUpperCase()} FEATURE - DEPENDENCY INJECTION');
    buffer.writeln('═══════════════════════════════════════════════════════════════════════════════');
    buffer.writeln();
    buffer.writeln('1. Add this import to your service_locator.dart:');
    buffer.writeln('─────────────────────────────────────────────────────────────────────────────────');
    buffer.writeln();
    buffer.writeln("import 'package:$packageName/features/${name.snakeCase}/di/${name.snakeCase}_di.dart';");
    buffer.writeln();
    buffer.writeln();
    buffer.writeln('2. Call the setup function in initializeServiceLocator():');
    buffer.writeln('─────────────────────────────────────────────────────────────────────────────────');
    buffer.writeln();
    buffer.writeln('Future<void> initializeServiceLocator() async {');
    buffer.writeln('  // ... other setups ...');
    buffer.writeln();
    buffer.writeln('  // ${name.titleCase} feature');
    buffer.writeln('  setup${name.pascalCase}DI();');
    buffer.writeln('}');
    buffer.writeln();
    buffer.writeln();
    buffer.writeln('3. Add this endpoint to end_points.dart:');
    buffer.writeln('─────────────────────────────────────────────────────────────────────────────────');
    buffer.writeln();
    buffer.writeln("static const String ${name.pluralCamelCase} = '\$baseUrl/${name.kebabCase}';");
    buffer.writeln();
    buffer.writeln();
    buffer.writeln('4. Add route to app_router.dart:');
    buffer.writeln('─────────────────────────────────────────────────────────────────────────────────');
    buffer.writeln();
    buffer.writeln('GoRoute(');
    buffer.writeln("  path: '/${name.kebabCase}',");
    buffer.writeln("  name: '${name.camelCase}',");
    buffer.writeln('  builder: (context, state) => const ${name.screenName}(),');
    buffer.writeln('),');
    buffer.writeln();
    buffer.writeln('═══════════════════════════════════════════════════════════════════════════════');

    return buffer.toString();
  }
}
