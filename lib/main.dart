// Punto de entrada de la app. Inicializa TaskProvider (carga las tareas)
// y monta TaskFlowApp con el tema y la pantalla principal.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  // Muestra el error real en lugar de un bloque gris vacío.
  ErrorWidget.builder = (FlutterErrorDetails d) => Material(
        child: Container(
          color: const Color(0xFFFEE2E2),
          padding: const EdgeInsets.all(8),
          child: Text(
            d.exception.toString(),
            style: const TextStyle(color: Color(0xFF991B1B), fontSize: 11),
          ),
        ),
      );

  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskProvider()..loadTasks(),
      child: const TaskFlowApp(),
    ),
  );
}

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const HomeScreen(),
    );
  }
}
