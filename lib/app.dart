import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/scan_provider.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/firebase/history_service.dart';
import 'services/sign_catalog_repository.dart';

class SignAiApp extends StatelessWidget {
  const SignAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        Provider(create: (_) => HistoryService()),
        Provider(create: (_) => SignCatalogRepository()),
        ChangeNotifierProvider(
          create: (context) => ScanProvider(context.read<HistoryService>()),
        ),
        ChangeNotifierProvider(
          create: (context) => QuizProvider(
            context.read<SignCatalogRepository>(),
            context.read<HistoryService>(),
          ),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'SignAI',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF176B5B),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF6F8F7),
              cardTheme: CardThemeData(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Color(0xFFE7ECE9)),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            home: auth.isLoading
                ? const _StartupScreen()
                : auth.user == null
                    ? const LoginScreen()
                    : const HomeShell(),
          );
        },
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}
