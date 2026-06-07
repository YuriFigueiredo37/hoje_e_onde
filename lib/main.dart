import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/event_provider.dart';
import 'core/providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell_screen.dart';

void main() {
  runApp(const HojeEondeApp());
}

class HojeEondeApp extends StatelessWidget {
  const HojeEondeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Adicionamos o cascade operator (..) para chamar checkSession()
        // assim que o provider for criado.
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkSession()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
      ],
      child: MaterialApp(
        title: 'HojeÉOnde',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

/// Widget que decide qual tela mostrar baseado no estado da sessão
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Enquanto está checando a sessão no SharedPreferences
        if (!authProvider.isInitialized) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        // Se já inicializou e tem usuário logado, vai pro app
        if (authProvider.isAuthenticated) {
          return const MainShellScreen();
        } else {
          // Senão, vai pro login
          return const LoginScreen();
        }
      },
    );
  }
}
