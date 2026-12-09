import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hex_flutter_template/hex_flutter_template.dart';

void main() async {
  // For SQLite local mode (default):
  await HexTemplate.init();

  // For REST API host apps (no SQLite):
  // await HexTemplate.init(
  //   config: const HexTemplateConfig(
  //     useLocalDatabase: false,
  //     apiBaseUrl: 'https://api.example.com',
  //   ),
  // );

  runApp(
    const ProviderScope(
      // For REST API host apps, override repositories here:
      // overrides: [
      //   authRepositoryProvider.overrideWithValue(MyRestAuthRepository()),
      //   entityRepositoryProvider.overrideWithValue(MyRestEntityRepository()),
      // ],
      child: HexApp(),
    ),
  );
}
