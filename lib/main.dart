import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/login_page.dart';
import 'pages/inventario_pagina.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://aafkhozmllxvrgszlflp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFhZmtob3ptbGx4dnJnc3psZmxwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg0OTY5ODYsImV4cCI6MjA5NDA3Mjk4Nn0.fl2U9WpMLEyho7A8Qs6K2VL85lrM_iP4uowm0Zr9gpc',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Verifica se já existe uma sessão ativa (usuário logado)
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      title: 'Sistema de Inventário',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      home: session != null ? const InventarioPagina() : const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}