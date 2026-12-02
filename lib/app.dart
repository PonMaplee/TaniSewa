import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'router.dart';

class TaniSewaApp extends StatelessWidget {
  const TaniSewaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider()..loadAll(),
      child: MaterialApp.router(
        title: 'TaniSewa',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32),
          ),
          scaffoldBackgroundColor: const Color(0xFFF7F8F4),
          cardTheme: const CardThemeData(
            elevation: 0,
            margin: EdgeInsets.zero,
          ),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
