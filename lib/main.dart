import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';
import 'src/core/theme/app_theme.dart';
import 'src/core/constants/app_strings.dart';
import 'src/features/splash/presentation/pages/splash_page.dart';
import 'src/features/auth/presentation/bloc/auth_bloc.dart';
import 'src/features/auth/presentation/bloc/auth_event.dart';
import 'src/features/auth/presentation/pages/login_page.dart';
import 'src/features/rankings/presentation/bloc/ranking_bloc.dart';
import 'src/features/core/presentation/pages/main_shell_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase inicializado');
    
    if (kIsWeb) {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    }
  } catch (e) {
    debugPrint('❌ Firebase erro: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => RankingBloc()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
        routes: {
          '/login': (context) => const LoginPage(),
          '/home': (context) => const MainShellPage(),
        },
      ),
    );
  }
}

/// Widget que observa o estado de autenticação do Firebase
/// e redireciona automaticamente
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    // Mostrar splash por 3 segundos
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const SplashPage();
    }

    // Usar StreamBuilder para observar mudanças de autenticação do Firebase
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Se ainda está verificando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashPage();
        }

        // Se tem usuário logado no Firebase
        if (snapshot.hasData && snapshot.data != null) {
          debugPrint('🔐 AuthWrapper: Usuário logado - ${snapshot.data!.email}');
          // Sincronizar com AuthBloc
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final authBloc = context.read<AuthBloc>();
            authBloc.add(const AuthCheckStatusEvent());
          });
          return const MainShellPage();
        }

        // Não tem usuário
        debugPrint('🔐 AuthWrapper: Usuário não logado');
        return const LoginPage();
      },
    );
  }
}
