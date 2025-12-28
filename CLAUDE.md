# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Dart CLI tool (`fgen`) that generates Flutter features following Clean Architecture patterns. It creates complete Domain, Data, and Presentation layers with optional support for Freezed, Pagination, and Hive caching.

## Commands

```bash
# Install dependencies
dart pub get

# Run the tool directly
dart run bin/fgen.dart <feature_name> [options]

# Install globally
dart pub global activate --source path .

# After global install, run from anywhere
fgen <feature_name> [options]
```

## Architecture

The codebase follows a template-based generator pattern:

```
lib/
├── flutter_feature_generator.dart    # Library exports
├── src/
│   ├── core/
│   │   ├── config.dart              # FeatureConfig class with all generation options
│   │   ├── console.dart             # Terminal output formatting utilities
│   │   ├── name_converter.dart      # Converts feature names between cases (snake, Pascal, etc.)
│   │   └── validators.dart          # Project and feature name validation
│   ├── generators/
│   │   └── feature_generator.dart   # Main orchestrator that calls all templates
│   └── templates/
│       ├── di_template.dart         # Dependency injection setup generator
│       ├── data/                    # Data layer templates (model, mapper, datasource, repo impl)
│       ├── domain/                  # Domain layer templates (entity, repository, usecases)
│       └── presentation/            # Presentation layer templates (cubit, state, screen)
```

## Key Classes

- **FeatureConfig** (`lib/src/core/config.dart`): Holds all configuration for feature generation (feature name, package name, flags for freezed/hive/pagination/tests/crud)
- **NameConverter** (`lib/src/core/name_converter.dart`): Converts a feature name to all required formats (snakeCase, PascalCase, pluralCase, etc.)
- **FeatureGenerator** (`lib/src/generators/feature_generator.dart`): Orchestrates the generation process, creates directories and writes files using templates

## Adding New Templates

1. Create template class in appropriate folder under `lib/src/templates/`
2. Template should accept `NameConverter` and config options
3. Implement `generate()` method returning the file content as string
4. Add the template call in `FeatureGenerator._generate*Layer()` methods

## CLI Flags

| Flag | Short | Description |
|------|-------|-------------|
| `--freezed` | `-f` | Use Freezed for immutability |
| `--pagination` | `-p` | Add pagination support |
| `--hive` | | Use Hive for local storage |
| `--no-tests` | | Skip test file generation |
| `--no-crud` | | Skip CRUD use case generation |
| `--force` | | Overwrite existing files |
| `--dry-run` | | Preview without creating files |
| `--interactive` | `-i` | Step-by-step configuration mode |
| `--path` | | Specify target Flutter project path |

## Generated Feature Structure

The tool generates features into a target Flutter project with this structure:
```
lib/features/<feature>/
├── data/           # Models, DataSources, Mappers, Repository Impl
├── domain/         # Entities, Repository Interface, UseCases
├── presentation/   # Cubit, State, Screens, Widgets
└── di/             # Dependency injection setup + INJECTION.txt
```
