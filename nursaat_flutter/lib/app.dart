import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/app_provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_screen.dart';

class NurSaatApp extends StatelessWidget {
  const NurSaatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return MaterialApp(
          title: 'NurSaat',
          debugShowCheckedModeBanner: false,
          theme: lightTheme(),
          darkTheme: darkTheme(),
          themeMode: appProvider.themeMode,
          home: appProvider.isOnboardingComplete
              ? const MainScreen()
              : const OnboardingScreen(),
        );
      },
    );
  }
}
