import 'core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class NyarukaApp extends StatelessWidget {
  const NyarukaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Nyaruka Transport',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark, // default dark; individual screens override
      routerConfig: appRouter,
    );
  }
}