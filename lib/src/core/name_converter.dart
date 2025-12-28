/// Utility class for converting between naming conventions.
library;

/// Converts names between different case styles.
class NameConverter {
  final String _originalName;

  NameConverter(String name) : _originalName = _normalize(name);

  /// Normalize input name (remove special chars, handle different formats).
  static String _normalize(String name) {
    // Remove leading/trailing whitespace
    name = name.trim();

    // Replace common separators with underscore
    name = name.replaceAll(RegExp(r'[-\s]+'), '_');

    // Handle PascalCase/camelCase by inserting underscores
    name = name.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (match) => '${match.group(1)}_${match.group(2)}',
    );

    // Convert to lowercase
    name = name.toLowerCase();

    // Remove non-alphanumeric characters except underscore
    name = name.replaceAll(RegExp(r'[^a-z0-9_]'), '');

    // Remove consecutive underscores
    name = name.replaceAll(RegExp(r'_+'), '_');

    // Remove leading/trailing underscores
    name = name.replaceAll(RegExp(r'^_+|_+$'), '');

    return name;
  }

  /// Get words as a list.
  List<String> get words => _originalName.split('_').where((w) => w.isNotEmpty).toList();

  // ══════════════════════════════════════════════════════════════════════════
  // Case Conversions
  // ══════════════════════════════════════════════════════════════════════════

  /// snake_case (e.g., user_profile)
  String get snakeCase => _originalName;

  /// PascalCase (e.g., UserProfile)
  String get pascalCase {
    return words.map((word) => _capitalize(word)).join();
  }

  /// camelCase (e.g., userProfile)
  String get camelCase {
    if (words.isEmpty) return '';
    return words.first + words.skip(1).map((word) => _capitalize(word)).join();
  }

  /// kebab-case (e.g., user-profile)
  String get kebabCase => words.join('-');

  /// SCREAMING_SNAKE_CASE (e.g., USER_PROFILE)
  String get screamingSnakeCase => _originalName.toUpperCase();

  /// Title Case (e.g., User Profile)
  String get titleCase => words.map((word) => _capitalize(word)).join(' ');

  /// Sentence case (e.g., User profile)
  String get sentenceCase {
    if (words.isEmpty) return '';
    return _capitalize(words.first) + ' ' + words.skip(1).join(' ');
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Common Flutter/Dart Naming Patterns
  // ══════════════════════════════════════════════════════════════════════════

  /// File name (snake_case.dart)
  String get fileName => '$snakeCase.dart';

  /// Class name (PascalCase)
  String get className => pascalCase;

  /// Variable name (camelCase)
  String get variableName => camelCase;

  /// Constant name (kCamelCase)
  String get constantName => 'k$pascalCase';

  /// Private variable name (_camelCase)
  String get privateVariableName => '_$camelCase';

  /// Entity class name (e.g., UserProfileEntity)
  String get entityName => '${pascalCase}Entity';

  /// Model class name (e.g., UserProfileModel)
  String get modelName => '${pascalCase}Model';

  /// Repository interface name (e.g., IUserProfileRepository)
  String get repositoryInterfaceName => 'I${pascalCase}Repository';

  /// Repository implementation name (e.g., UserProfileRepositoryImpl)
  String get repositoryImplName => '${pascalCase}RepositoryImpl';

  /// Remote data source name (e.g., UserProfileRemoteDataSource)
  String get remoteDataSourceName => '${pascalCase}RemoteDataSource';

  /// Local data source name (e.g., UserProfileLocalDataSource)
  String get localDataSourceName => '${pascalCase}LocalDataSource';

  /// Cubit name (e.g., UserProfileCubit)
  String get cubitName => '${pascalCase}Cubit';

  /// State name (e.g., UserProfileState)
  String get stateName => '${pascalCase}State';

  /// Screen name (e.g., UserProfileScreen)
  String get screenName => '${pascalCase}Screen';

  /// Mapper name (e.g., UserProfileMapper)
  String get mapperName => '${pascalCase}Mapper';

  /// Use case name suffix (e.g., GetUserProfileUseCase)
  String useCaseName(String action) {
    final actionPascal = NameConverter(action).pascalCase;
    return '$actionPascal${pascalCase}UseCase';
  }

  // ══════════════════════════════════════════════════════════════════════════
  // File Paths
  // ══════════════════════════════════════════════════════════════════════════

  /// Entity file path
  String get entityFilePath => '${snakeCase}_entity.dart';

  /// Model file path
  String get modelFilePath => '${snakeCase}_model.dart';

  /// Repository interface file path
  String get repositoryInterfaceFilePath => '${snakeCase}_repository.dart';

  /// Repository implementation file path
  String get repositoryImplFilePath => '${snakeCase}_repository_impl.dart';

  /// Remote data source file path
  String get remoteDataSourceFilePath => '${snakeCase}_remote_datasource.dart';

  /// Local data source file path
  String get localDataSourceFilePath => '${snakeCase}_local_datasource.dart';

  /// Cubit file path
  String get cubitFilePath => '${snakeCase}_cubit.dart';

  /// State file path
  String get stateFilePath => '${snakeCase}_state.dart';

  /// Screen file path
  String get screenFilePath => '${snakeCase}_screen.dart';

  /// Mapper file path
  String get mapperFilePath => '${snakeCase}_mapper.dart';

  /// Use case file path
  String useCaseFilePath(String action) {
    final actionSnake = NameConverter(action).snakeCase;
    return '${actionSnake}_${snakeCase}_usecase.dart';
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Plural Forms
  // ══════════════════════════════════════════════════════════════════════════

  /// Plural form (simple rules)
  String get plural {
    final lastWord = words.last;
    String pluralWord;

    if (lastWord.endsWith('y') && !_isVowel(lastWord[lastWord.length - 2])) {
      pluralWord = '${lastWord.substring(0, lastWord.length - 1)}ies';
    } else if (lastWord.endsWith('s') ||
        lastWord.endsWith('x') ||
        lastWord.endsWith('z') ||
        lastWord.endsWith('ch') ||
        lastWord.endsWith('sh')) {
      pluralWord = '${lastWord}es';
    } else {
      pluralWord = '${lastWord}s';
    }

    final allWords = [...words.take(words.length - 1), pluralWord];
    return allWords.join('_');
  }

  /// Plural PascalCase
  String get pluralPascalCase => NameConverter(plural).pascalCase;

  /// Plural camelCase
  String get pluralCamelCase => NameConverter(plural).camelCase;

  // ══════════════════════════════════════════════════════════════════════════
  // Helpers
  // ══════════════════════════════════════════════════════════════════════════

  String _capitalize(String word) {
    if (word.isEmpty) return word;
    return word[0].toUpperCase() + word.substring(1);
  }

  bool _isVowel(String char) {
    return 'aeiou'.contains(char.toLowerCase());
  }

  @override
  String toString() => _originalName;

  /// Check if the name is valid.
  bool get isValid => _originalName.isNotEmpty && RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(_originalName);

  /// Get validation error message if invalid.
  String? get validationError {
    if (_originalName.isEmpty) {
      return 'Name cannot be empty';
    }
    if (!RegExp(r'^[a-z]').hasMatch(_originalName)) {
      return 'Name must start with a lowercase letter';
    }
    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(_originalName)) {
      return 'Name can only contain lowercase letters, numbers, and underscores';
    }
    return null;
  }
}
