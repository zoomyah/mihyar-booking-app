import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'providers/providers.dart';

class MihyarApp extends ConsumerWidget {
  const MihyarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    final theme = appTheme(isDark ? Brightness.dark : Brightness.light,
        isRtl: locale.isRtl);

    return MaterialApp.router(
      title: 'محيّار — Mihyar',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: appTheme(Brightness.dark, isRtl: locale.isRtl),
      themeMode: themeMode,
      locale: locale.flutterLocale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // RTL is driven by the active locale automatically.
      builder: (context, child) {
        return Directionality(
          textDirection: locale.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      routerConfig: router,
    );
  }
}
