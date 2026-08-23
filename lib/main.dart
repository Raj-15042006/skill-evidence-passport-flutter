import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/passport_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/auth/login_screen.dart';
import 'widgets/layout/app_layout.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SkillEvidencePassportApp());
}

class SkillEvidencePassportApp extends StatelessWidget {
  const SkillEvidencePassportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PassportProvider>(
      create: (_) => PassportProvider(),
      child: Consumer<PassportProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Skill Evidence Passport',
            debugShowCheckedModeBanner: false,
            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const MainViewSelector(),
          );
        },
      ),
    );
  }
}

class MainViewSelector extends StatelessWidget {
  const MainViewSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();

    if (!provider.isAuthenticated) {
      return const LoginScreen();
    }

    return const AppLayout();
  }
}
