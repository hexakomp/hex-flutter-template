import 'dart:io';

/// Scaffolds a new Lego-structured feature in the current Flutter project.
///
/// Usage:
///   `dart run hex_flutter_template:add_feature <feature_name>`
void main(List<String> args) {
  if (args.isEmpty || args.first.trim().isEmpty) {
    stderr.writeln('Usage: dart run hex_flutter_template:add_feature <feature_name>');
    exitCode = 64;
    return;
  }

  final rawName = args.first.trim();
  final validSnakeCase = RegExp(r'^[a-z][a-z0-9_]*$');
  if (!validSnakeCase.hasMatch(rawName)) {
    stderr.writeln(
      'Error: Feature name "$rawName" must be lowercase snake_case (e.g., orders, user_profile).',
    );
    exitCode = 64;
    return;
  }

  final pascalName = _toPascalCase(rawName);
  final featureDir = Directory('lib/features/$rawName');

  if (featureDir.existsSync()) {
    stderr.writeln('Error: Feature directory "${featureDir.path}" already exists.');
    exitCode = 1;
    return;
  }

  final dirs = [
    '${featureDir.path}/src/models',
    '${featureDir.path}/src/services',
    '${featureDir.path}/src/screens',
    '${featureDir.path}/src/widgets',
  ];

  for (final dir in dirs) {
    Directory(dir).createSync(recursive: true);
  }

  // 1. Barrel file
  File('${featureDir.path}/$rawName.dart').writeAsStringSync('''/// $pascalName feature public barrel export.
library;

export 'src/models/${rawName}_model.dart';
export 'src/services/${rawName}_repository.dart';
export 'src/${rawName}_provider.dart';
export 'src/screens/${rawName}_screen.dart';
''');

  // 2. Model
  File('${featureDir.path}/src/models/${rawName}_model.dart').writeAsStringSync('''/// Model representing a $pascalName item.
class ${pascalName}Model {
  final String id;
  final String name;

  const ${pascalName}Model({
    required this.id,
    required this.name,
  });

  factory ${pascalName}Model.fromJson(Map<String, dynamic> json) {
    return ${pascalName}Model(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}
''');

  // 3. Repository interface
  File('${featureDir.path}/src/services/${rawName}_repository.dart').writeAsStringSync('''import '../models/${rawName}_model.dart';

/// Repository contract for $pascalName data operations.
abstract class I${pascalName}Repository {
  Future<List<${pascalName}Model>> fetchAll();
}
''');

  // 4. Riverpod provider
  final camelName = _toCamelCase(rawName);
  File('${featureDir.path}/src/${rawName}_provider.dart').writeAsStringSync('''import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/${rawName}_model.dart';
import 'services/${rawName}_repository.dart';

class ${pascalName}State {
  final List<${pascalName}Model> items;
  final bool isLoading;
  final String? errorMessage;

  const ${pascalName}State({
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ${pascalName}State copyWith({
    List<${pascalName}Model>? items,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ${pascalName}State(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ${pascalName}Notifier extends StateNotifier<${pascalName}State> {
  final I${pascalName}Repository _repository;

  ${pascalName}Notifier(this._repository) : super(const ${pascalName}State());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final items = await _repository.fetchAll();
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

/// Override this provider in your host app's ProviderScope with a REST or SQLite implementation.
final ${camelName}RepositoryProvider = Provider<I${pascalName}Repository>((ref) {
  throw UnimplementedError(
    'Provide an I${pascalName}Repository implementation in ProviderScope.overrides',
  );
});

final ${camelName}Provider =
    StateNotifierProvider<${pascalName}Notifier, ${pascalName}State>((ref) {
  return ${pascalName}Notifier(ref.watch(${camelName}RepositoryProvider));
});
''');

  // 5. Screen
  File('${featureDir.path}/src/screens/${rawName}_screen.dart').writeAsStringSync('''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../${rawName}_provider.dart';

class ${pascalName}Screen extends ConsumerWidget {
  const ${pascalName}Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(${camelName}Provider);

    return Scaffold(
      appBar: AppBar(title: const Text('$pascalName')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: state.items.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(state.items[index].name),
              ),
            ),
    );
  }
}
''');

  stdout.writeln('Created Lego feature "$rawName" at ${featureDir.path}/');
  stdout.writeln('');
  stdout.writeln('Next steps to show "$pascalName" in your host app UI:');
  stdout.writeln('1. Import the barrel: features/$rawName/$rawName.dart');
  stdout.writeln('2. Add a menu item & route in your ProviderScope overrides:');
  stdout.writeln('   navItemsProvider.overrideWithValue([');
  stdout.writeln('     ...AppSidebar.defaultNavItems,');
  stdout.writeln("     const NavItem(label: '$pascalName', icon: Icons.extension_outlined, route: '/$rawName'),");
  stdout.writeln('   ]),');
  stdout.writeln('   routerProvider.overrideWith((ref) => createHexRouter(');
  stdout.writeln('     ref,');
  stdout.writeln('     extraShellRoutes: [');
  stdout.writeln("       GoRoute(path: '/$rawName', builder: (context, state) => const ${pascalName}Screen()),");
  stdout.writeln('     ],');
  stdout.writeln('   )),');
}

String _toPascalCase(String input) {
  return input
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join();
}

String _toCamelCase(String input) {
  final pascal = _toPascalCase(input);
  if (pascal.isEmpty) return pascal;
  return pascal[0].toLowerCase() + pascal.substring(1);
}
