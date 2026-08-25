import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/medicine_provider.dart';
import 'router/app_router.dart';
import 'theme/theme.dart';
import 'utils/constant.dart';

/// Root application widget for Hippo.
class HippoApp extends StatelessWidget {
  const HippoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MedicineProvider(),
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
