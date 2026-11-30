import 'package:flutter/material.dart';

import 'screens/lista_tareas_page.dart';

void main() => runApp(const CampusTareasApp());

class CampusTareasApp extends StatelessWidget {
  const CampusTareasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusTareas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1F4E79),
        useMaterial3: true,
      ),
      home: const ListaTareasPage(),
    );
  }
}
