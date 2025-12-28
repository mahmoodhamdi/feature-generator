# Flutter Feature Generator

A powerful CLI tool to generate Flutter features following Clean Architecture patterns.

> **للدليل باللغة العربية**: راجع [HOW_TO_USE.md](./HOW_TO_USE.md)

## Features

- **Clean Architecture Structure**: Generates complete Domain, Data, and Presentation layers
- **CRUD Operations**: Full create, read, update, delete use cases
- **Multiple Options**: Support for Freezed, Pagination, Hive caching
- **DI Ready**: Generates dependency injection setup files
- **Test Ready**: Optional test file generation
- **Interactive Mode**: Step-by-step feature configuration
- **Dry Run**: Preview changes before creating files

## Installation

### Option 1: Global Activation (Recommended)

```bash
cd tools/flutter_feature_generator
dart pub get
dart pub global activate --source path .
```

Now you can use `fgen` from anywhere:
```bash
fgen user_profile
```

### Option 2: Direct Run

```bash
cd tools/flutter_feature_generator
dart pub get
dart run bin/fgen.dart <feature_name>
```

### Option 3: Using Installation Scripts

**Windows:**
```cmd
.\tools\flutter_feature_generator\install\install.bat
```

**macOS/Linux:**
```bash
chmod +x ./tools/flutter_feature_generator/install/install.sh
./tools/flutter_feature_generator/install/install.sh
```

## Usage

### Basic Usage

```bash
# Generate a simple feature
fgen user_profile

# With pagination support
fgen product --pagination

# With Hive local caching
fgen order --hive

# With Freezed immutability
fgen cart --freezed

# Combine options
fgen notification --pagination --hive --freezed
```

### Interactive Mode

```bash
fgen --interactive
# or
fgen -i
```

This will prompt you for each option step by step.

### All Options

| Option | Short | Description |
|--------|-------|-------------|
| `--help` | `-h` | Show help information |
| `--version` | `-v` | Show version |
| `--interactive` | `-i` | Run in interactive mode |
| `--freezed` | `-f` | Use Freezed for immutability |
| `--pagination` | `-p` | Add pagination support |
| `--hive` | | Use Hive for local storage |
| `--no-tests` | | Skip generating test files |
| `--no-crud` | | Skip generating CRUD use cases |
| `--force` | | Overwrite existing files |
| `--dry-run` | | Preview without creating files |
| `--path` | | Specify project path |

### Feature Name Formats

All these formats are accepted and normalized automatically:

```bash
fgen user_profile    # snake_case
fgen UserProfile     # PascalCase
fgen user-profile    # kebab-case
fgen "user profile"  # with spaces
```

## Generated Structure

```
lib/features/<feature>/
├── data/
│   ├── datasources/
│   │   ├── <feature>_remote_datasource.dart
│   │   └── <feature>_local_datasource.dart (if --hive)
│   ├── models/
│   │   └── <feature>_model.dart
│   ├── mappers/
│   │   └── <feature>_mapper.dart
│   └── repositories/
│       └── <feature>_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── <feature>_entity.dart
│   ├── repositories/
│   │   └── <feature>_repository.dart
│   └── usecases/
│       ├── get_all_<features>_usecase.dart
│       ├── get_<feature>_by_id_usecase.dart
│       ├── create_<feature>_usecase.dart
│       ├── update_<feature>_usecase.dart
│       ├── delete_<feature>_usecase.dart
│       └── usecases.dart
├── presentation/
│   ├── cubit/
│   │   ├── <feature>_cubit.dart
│   │   └── <feature>_state.dart
│   ├── screens/
│   │   └── <feature>_screen.dart
│   └── widgets/
│       └── <feature>_appbar.dart
├── di/
│   └── <feature>_di.dart
└── INJECTION.txt

test/features/<feature>/ (if tests enabled)
├── <feature>_test.dart
├── domain/
├── data/
└── presentation/
```

## After Generation

After generating a feature, follow these steps:

### 1. Review INJECTION.txt

The generated `INJECTION.txt` file contains copy-paste ready code for:
- Import statements
- DI registration
- Endpoint definition
- Route registration

### 2. Add to Service Locator

```dart
// lib/core/dependency_injection/service_locator.dart
import 'package:your_app/features/user_profile/di/user_profile_di.dart';

Future<void> initializeServiceLocator() async {
  // ... other setups ...

  setupUserProfileDI();
}
```

### 3. Add Endpoint

```dart
// lib/core/api/end_points.dart
class EndPoints {
  // ...
  static const String userProfiles = '$baseUrl/user-profiles';
}
```

### 4. Add Route

```dart
// lib/core/routes/app_router.dart
GoRoute(
  path: '/user-profile',
  name: 'userProfile',
  builder: (context, state) => const UserProfileScreen(),
),
```

### 5. Run Build Runner (if using Freezed)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Required Dependencies

Ensure your project has these dependencies:

```yaml
dependencies:
  flutter_bloc: ^8.0.0
  dartz: ^0.10.0
  equatable: ^2.0.0
  get_it: ^7.0.0

  # Optional: if using --freezed
  freezed_annotation: ^2.0.0

  # Optional: if using --hive
  hive: ^2.0.0
  hive_flutter: ^1.0.0

dev_dependencies:
  # Optional: if using --freezed
  freezed: ^2.0.0
  build_runner: ^2.0.0

  # Optional: if using --hive
  hive_generator: ^2.0.0
```

## Configuration File (.fgenrc)

Create a `.fgenrc` file in your project root to set defaults:

```yaml
# .fgenrc
freezed: false
pagination: false
hive: false
tests: true
crud: true
```

## Troubleshooting

### "Not a Flutter project" error

Make sure you're running the command from your Flutter project root (where `pubspec.yaml` is located).

### "Feature already exists" error

Use `--force` to overwrite:
```bash
fgen user_profile --force
```

### Import errors after generation

Run:
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Missing dependencies warning

Install the suggested dependencies:
```bash
flutter pub add flutter_bloc dartz equatable get_it
```

## Examples

### E-commerce App

```bash
# Core features
fgen product --pagination --hive
fgen category
fgen cart --hive
fgen order --pagination
fgen payment

# User features
fgen user_profile --hive
fgen address
fgen wishlist --hive
```

### Social Media App

```bash
# Posts
fgen post --pagination --hive
fgen comment --pagination
fgen like

# User
fgen user_profile --hive
fgen follower --pagination
fgen notification --pagination --hive
```

## Quick Start

```bash
# 1. Navigate to the tool directory
cd tools/flutter_feature_generator

# 2. Get dependencies
dart pub get

# 3. Run the tool (from project root)
cd ../..
dart run tools/flutter_feature_generator/bin/fgen.dart my_feature

# Or install globally for easier access
cd tools/flutter_feature_generator
dart pub global activate --source path .
fgen my_feature  # Now works from anywhere
```

## Related Documentation

- [HOW_TO_USE.md](./HOW_TO_USE.md) - Arabic usage guide
- [ARCHITECTURE.md](../../docs/ARCHITECTURE.md) - Project architecture overview
- [ADDING_NEW_FEATURE.md](../../docs/ADDING_NEW_FEATURE.md) - Complete feature creation guide
- [CODE_PATTERNS.md](../../docs/CODE_PATTERNS.md) - Code patterns reference

## Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.

## License

MIT License
