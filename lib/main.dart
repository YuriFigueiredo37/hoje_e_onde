import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/event_provider.dart';
// Adicione a importação do Login:
import 'screens/login_screen.dart';

void main() {
  runApp(const HojeEondeApp());
}

class HojeEondeApp extends StatelessWidget {
  const HojeEondeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider()),
      ],
      child: MaterialApp(
        title: 'HojeÉOnde',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        // Mude aqui! Agora o app começa pela LoginScreen
        home: LoginScreen(),
      ),
    );
  }
}
