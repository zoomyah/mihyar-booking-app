import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/local/local_cache.dart';
import 'providers/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cache = await LocalCache.init();
  runApp(
    ProviderScope(
      overrides: [
        localCacheProvider.overrideWithValue(cache),
      ],
      child: const MihyarApp(),
    ),
  );
}
