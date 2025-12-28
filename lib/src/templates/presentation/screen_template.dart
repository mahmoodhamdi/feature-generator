/// Template for generating screen files.
library;

import '../../core/name_converter.dart';

/// Generates screen file content.
class ScreenTemplate {
  final NameConverter name;
  final String packageName;
  final bool supportPagination;

  ScreenTemplate(
    this.name, {
    required this.packageName,
    this.supportPagination = false,
  });

  String generate() {
    final buffer = StringBuffer();

    // Imports
    buffer.writeln("import 'package:flutter/material.dart';");
    buffer.writeln("import 'package:flutter_bloc/flutter_bloc.dart';");
    buffer.writeln();
    buffer.writeln("import 'package:$packageName/core/dependency_injection/service_locator.dart';");
    buffer.writeln("import '../cubit/${name.cubitFilePath}';");
    buffer.writeln("import '../cubit/${name.stateFilePath}';");
    buffer.writeln("import '../widgets/${name.snakeCase}_appbar.dart';");
    buffer.writeln();

    // Screen class
    buffer.writeln('/// Screen for displaying ${name.titleCase} list.');
    buffer.writeln('class ${name.screenName} extends StatelessWidget {');
    buffer.writeln('  const ${name.screenName}({super.key});');
    buffer.writeln();

    // Route name
    buffer.writeln("  /// Route name for navigation.");
    buffer.writeln("  static const String routeName = '/${name.kebabCase}';");
    buffer.writeln();

    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    return BlocProvider(');
    buffer.writeln('      create: (_) => sl<${name.cubitName}>()..getAll${name.pluralPascalCase}(),');
    buffer.writeln('      child: const _${name.pascalCase}View(),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // Private view widget
    buffer.writeln('class _${name.pascalCase}View extends StatelessWidget {');
    buffer.writeln('  const _${name.pascalCase}View();');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    return Scaffold(');
    buffer.writeln('      appBar: const ${name.pascalCase}AppBar(),');
    buffer.writeln('      body: BlocConsumer<${name.cubitName}, ${name.stateName}>(');
    buffer.writeln('        listener: _handleStateChanges,');
    buffer.writeln('        builder: (context, state) {');
    buffer.writeln('          return switch (state) {');
    buffer.writeln('            ${name.pascalCase}Initial() => const _InitialView(),');
    buffer.writeln('            ${name.pascalCase}Loading() => const _LoadingView(),');
    buffer.writeln('            ${name.pascalCase}Loaded() => _LoadedView(state: state),');
    buffer.writeln('            ${name.pascalCase}DetailLoaded() => _DetailView(state: state),');
    buffer.writeln('            ${name.pascalCase}Success() => const _InitialView(),');
    buffer.writeln('            ${name.pascalCase}Error() => _ErrorView(state: state),');
    buffer.writeln('          };');
    buffer.writeln('        },');
    buffer.writeln('      ),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln();
    buffer.writeln('  void _handleStateChanges(BuildContext context, ${name.stateName} state) {');
    buffer.writeln('    if (state is ${name.pascalCase}Success) {');
    buffer.writeln('      ScaffoldMessenger.of(context).showSnackBar(');
    buffer.writeln('        SnackBar(');
    buffer.writeln('          content: Text(state.message),');
    buffer.writeln('          backgroundColor: Colors.green,');
    buffer.writeln('        ),');
    buffer.writeln('      );');
    buffer.writeln('      // Refresh list after success');
    if (supportPagination) {
      buffer.writeln('      context.read<${name.cubitName}>().getAll${name.pluralPascalCase}(refresh: true);');
    } else {
      buffer.writeln('      context.read<${name.cubitName}>().getAll${name.pluralPascalCase}();');
    }
    buffer.writeln('    } else if (state is ${name.pascalCase}Error) {');
    buffer.writeln('      ScaffoldMessenger.of(context).showSnackBar(');
    buffer.writeln('        SnackBar(');
    buffer.writeln('          content: Text(state.message),');
    buffer.writeln('          backgroundColor: Colors.red,');
    buffer.writeln('        ),');
    buffer.writeln('      );');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // Initial view
    buffer.writeln('class _InitialView extends StatelessWidget {');
    buffer.writeln('  const _InitialView();');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    return const Center(');
    buffer.writeln("      child: Text('Welcome to ${name.titleCase}'),");
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // Loading view
    buffer.writeln('class _LoadingView extends StatelessWidget {');
    buffer.writeln('  const _LoadingView();');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    return const Center(');
    buffer.writeln('      child: CircularProgressIndicator(),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // Loaded view
    buffer.writeln('class _LoadedView extends StatelessWidget {');
    buffer.writeln('  final ${name.pascalCase}Loaded state;');
    buffer.writeln();
    buffer.writeln('  const _LoadedView({required this.state});');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    if (state.${name.pluralCamelCase}.isEmpty) {');
    buffer.writeln('      return Center(');
    buffer.writeln('        child: Column(');
    buffer.writeln('          mainAxisAlignment: MainAxisAlignment.center,');
    buffer.writeln('          children: [');
    buffer.writeln('            Icon(');
    buffer.writeln('              Icons.inbox_outlined,');
    buffer.writeln('              size: 64,');
    buffer.writeln('              color: Theme.of(context).colorScheme.outline,');
    buffer.writeln('            ),');
    buffer.writeln('            const SizedBox(height: 16),');
    buffer.writeln("            Text('No ${name.pluralCamelCase} found'),");
    buffer.writeln('          ],');
    buffer.writeln('        ),');
    buffer.writeln('      );');
    buffer.writeln('    }');
    buffer.writeln();

    if (supportPagination) {
      buffer.writeln('    return NotificationListener<ScrollNotification>(');
      buffer.writeln('      onNotification: (notification) {');
      buffer.writeln('        if (notification is ScrollEndNotification &&');
      buffer.writeln('            notification.metrics.extentAfter < 200) {');
      buffer.writeln('          context.read<${name.cubitName}>().loadMore();');
      buffer.writeln('        }');
      buffer.writeln('        return false;');
      buffer.writeln('      },');
      buffer.writeln('      child: RefreshIndicator(');
      buffer.writeln('        onRefresh: () async {');
      buffer.writeln('          await context.read<${name.cubitName}>().getAll${name.pluralPascalCase}(refresh: true);');
      buffer.writeln('        },');
      buffer.writeln('        child: ListView.builder(');
      buffer.writeln('          itemCount: state.${name.pluralCamelCase}.length + (state.isLoadingMore ? 1 : 0),');
      buffer.writeln('          itemBuilder: (context, index) {');
      buffer.writeln('            if (index >= state.${name.pluralCamelCase}.length) {');
      buffer.writeln('              return const Center(');
      buffer.writeln('                child: Padding(');
      buffer.writeln('                  padding: EdgeInsets.all(16),');
      buffer.writeln('                  child: CircularProgressIndicator(),');
      buffer.writeln('                ),');
      buffer.writeln('              );');
      buffer.writeln('            }');
      buffer.writeln();
      buffer.writeln('            final ${name.camelCase} = state.${name.pluralCamelCase}[index];');
      buffer.writeln('            return _${name.pascalCase}ListTile(');
      buffer.writeln('              ${name.camelCase}: ${name.camelCase},');
      buffer.writeln('              onTap: () {');
      buffer.writeln('                context.read<${name.cubitName}>().get${name.pascalCase}ById(${name.camelCase}.id);');
      buffer.writeln('              },');
      buffer.writeln('            );');
      buffer.writeln('          },');
      buffer.writeln('        ),');
      buffer.writeln('      ),');
      buffer.writeln('    );');
    } else {
      buffer.writeln('    return RefreshIndicator(');
      buffer.writeln('      onRefresh: () async {');
      buffer.writeln('        await context.read<${name.cubitName}>().getAll${name.pluralPascalCase}();');
      buffer.writeln('      },');
      buffer.writeln('      child: ListView.builder(');
      buffer.writeln('        itemCount: state.${name.pluralCamelCase}.length,');
      buffer.writeln('        itemBuilder: (context, index) {');
      buffer.writeln('          final ${name.camelCase} = state.${name.pluralCamelCase}[index];');
      buffer.writeln('          return _${name.pascalCase}ListTile(');
      buffer.writeln('            ${name.camelCase}: ${name.camelCase},');
      buffer.writeln('            onTap: () {');
      buffer.writeln('              context.read<${name.cubitName}>().get${name.pascalCase}ById(${name.camelCase}.id);');
      buffer.writeln('            },');
      buffer.writeln('          );');
      buffer.writeln('        },');
      buffer.writeln('      ),');
      buffer.writeln('    );');
    }
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // List tile
    buffer.writeln('class _${name.pascalCase}ListTile extends StatelessWidget {');
    buffer.writeln('  final dynamic ${name.camelCase};');
    buffer.writeln('  final VoidCallback onTap;');
    buffer.writeln();
    buffer.writeln('  const _${name.pascalCase}ListTile({');
    buffer.writeln('    required this.${name.camelCase},');
    buffer.writeln('    required this.onTap,');
    buffer.writeln('  });');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    return ListTile(');
    buffer.writeln('      title: Text(${name.camelCase}.name),');
    buffer.writeln('      subtitle: ${name.camelCase}.description != null');
    buffer.writeln('          ? Text(');
    buffer.writeln('              ${name.camelCase}.description!,');
    buffer.writeln('              maxLines: 2,');
    buffer.writeln('              overflow: TextOverflow.ellipsis,');
    buffer.writeln('            )');
    buffer.writeln('          : null,');
    buffer.writeln('      trailing: const Icon(Icons.chevron_right),');
    buffer.writeln('      onTap: onTap,');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // Detail view
    buffer.writeln('class _DetailView extends StatelessWidget {');
    buffer.writeln('  final ${name.pascalCase}DetailLoaded state;');
    buffer.writeln();
    buffer.writeln('  const _DetailView({required this.state});');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    final ${name.camelCase} = state.${name.camelCase};');
    buffer.writeln();
    buffer.writeln('    return SingleChildScrollView(');
    buffer.writeln('      padding: const EdgeInsets.all(16),');
    buffer.writeln('      child: Column(');
    buffer.writeln('        crossAxisAlignment: CrossAxisAlignment.start,');
    buffer.writeln('        children: [');
    buffer.writeln('          Text(');
    buffer.writeln('            ${name.camelCase}.name,');
    buffer.writeln('            style: Theme.of(context).textTheme.headlineMedium,');
    buffer.writeln('          ),');
    buffer.writeln('          if (${name.camelCase}.description != null) ...[');
    buffer.writeln('            const SizedBox(height: 16),');
    buffer.writeln('            Text(${name.camelCase}.description!),');
    buffer.writeln('          ],');
    buffer.writeln('          const SizedBox(height: 24),');
    buffer.writeln('          // TODO: Add more detail fields');
    buffer.writeln('        ],');
    buffer.writeln('      ),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // Error view
    buffer.writeln('class _ErrorView extends StatelessWidget {');
    buffer.writeln('  final ${name.pascalCase}Error state;');
    buffer.writeln();
    buffer.writeln('  const _ErrorView({required this.state});');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  Widget build(BuildContext context) {');
    buffer.writeln('    return Center(');
    buffer.writeln('      child: Padding(');
    buffer.writeln('        padding: const EdgeInsets.all(16),');
    buffer.writeln('        child: Column(');
    buffer.writeln('          mainAxisAlignment: MainAxisAlignment.center,');
    buffer.writeln('          children: [');
    buffer.writeln('            Icon(');
    buffer.writeln('              Icons.error_outline,');
    buffer.writeln('              size: 64,');
    buffer.writeln('              color: Theme.of(context).colorScheme.error,');
    buffer.writeln('            ),');
    buffer.writeln('            const SizedBox(height: 16),');
    buffer.writeln('            Text(');
    buffer.writeln('              state.message,');
    buffer.writeln('              textAlign: TextAlign.center,');
    buffer.writeln('              style: TextStyle(');
    buffer.writeln('                color: Theme.of(context).colorScheme.error,');
    buffer.writeln('              ),');
    buffer.writeln('            ),');
    buffer.writeln('            const SizedBox(height: 24),');
    buffer.writeln('            ElevatedButton.icon(');
    buffer.writeln('              onPressed: () {');
    if (supportPagination) {
      buffer.writeln('                context.read<${name.cubitName}>().getAll${name.pluralPascalCase}(refresh: true);');
    } else {
      buffer.writeln('                context.read<${name.cubitName}>().getAll${name.pluralPascalCase}();');
    }
    buffer.writeln('              },');
    buffer.writeln('              icon: const Icon(Icons.refresh),');
    buffer.writeln("              label: const Text('Retry'),");
    buffer.writeln('            ),');
    buffer.writeln('          ],');
    buffer.writeln('        ),');
    buffer.writeln('      ),');
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln('}');

    return buffer.toString();
  }
}

/// Generates appbar widget file content.
class AppBarTemplate {
  final NameConverter name;

  AppBarTemplate(this.name);

  String generate() {
    return '''
import 'package:flutter/material.dart';

/// AppBar for ${name.titleCase} screen.
class ${name.pascalCase}AppBar extends StatelessWidget implements PreferredSizeWidget {
  const ${name.pascalCase}AppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('${name.titleCase}'),
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            // TODO: Navigate to create ${name.camelCase} screen
          },
        ),
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            // TODO: Implement search
          },
        ),
      ],
    );
  }
}
''';
  }
}
