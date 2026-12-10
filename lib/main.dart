import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const GerenciadorTreinosApp());
}

class GerenciadorTreinosApp extends StatelessWidget {
  const GerenciadorTreinosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gerenciador de Treinos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}