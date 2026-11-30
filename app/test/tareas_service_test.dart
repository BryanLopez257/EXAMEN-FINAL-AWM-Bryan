import 'dart:convert';

import 'package:campustareas_app/models/tarea.dart';
import 'package:campustareas_app/services/tareas_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Estas pruebas no necesitan la API: un cliente simulado responde en su lugar.
void main() {
  final tareaJson = {
    'id': 1,
    'titulo': 'Informe',
    'descripcion': '',
    'fechaEntrega': null,
    'completada': false,
  };

  test('TODO 3: obtenerTareas hace GET /v1/tareas y convierte la lista', () async {
    final cliente = MockClient((peticion) async {
      expect(peticion.method, 'GET');
      expect(peticion.url.path, '/v1/tareas');
      return http.Response(jsonEncode([tareaJson]), 200);
    });
    final tareas = await TareasService(cliente: cliente).obtenerTareas();
    expect(tareas, hasLength(1));
    expect(tareas.first.titulo, 'Informe');
  });

  test('TODO 3: obtenerTareas lanza ApiException si la API falla', () async {
    final cliente = MockClient((_) async => http.Response('error', 500));
    await expectLater(
      TareasService(cliente: cliente).obtenerTareas(),
      throwsA(isA<ApiException>()),
    );
  });

  test('TODO 4: crearTarea hace POST con JSON y devuelve la tarea', () async {
    final cliente = MockClient((peticion) async {
      expect(peticion.method, 'POST');
      expect(peticion.url.path, '/v1/tareas');
      expect(peticion.headers['content-type'], contains('application/json'));
      final cuerpo = jsonDecode(peticion.body) as Map<String, dynamic>;
      expect(cuerpo['titulo'], 'Nueva');
      return http.Response(jsonEncode({...tareaJson, 'id': 9, 'titulo': 'Nueva'}), 201);
    });
    final tarea = await TareasService(cliente: cliente)
        .crearTarea(const NuevaTarea(titulo: 'Nueva'));
    expect(tarea.id, 9);
  });

  test('TODO 4: crearTarea lanza ApiException si la API no responde 201', () async {
    final cliente = MockClient((_) async => http.Response('{"error":"x"}', 400));
    await expectLater(
      TareasService(cliente: cliente).crearTarea(const NuevaTarea(titulo: 'X')),
      throwsA(isA<ApiException>()),
    );
  });
}
