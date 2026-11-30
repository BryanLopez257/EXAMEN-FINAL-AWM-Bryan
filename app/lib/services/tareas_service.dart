import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/tarea.dart';

/// Error que se muestra al usuario cuando la API no responde como se espera.
class ApiException implements Exception {
  ApiException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

class TareasService {
  TareasService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;
  static const _tiempoMaximo = Duration(seconds: 5);

  Uri _uri(String ruta) => Uri.parse('$apiUrl$ruta');

  dynamic _leerJson(http.Response respuesta) =>
      jsonDecode(utf8.decode(respuesta.bodyBytes));

  /// Ejemplo resuelto: GET /v1/info.
  Future<InfoApi> obtenerInfo() async {
    final respuesta = await _cliente.get(_uri('/v1/info')).timeout(_tiempoMaximo);
    if (respuesta.statusCode != 200) {
      throw ApiException('La API respondió ${respuesta.statusCode}');
    }
    return InfoApi.fromJson(_leerJson(respuesta) as Map<String, dynamic>);
  }

  // TODO 3: GET /v1/tareas.
  // - Si el código de respuesta no es 200, lance ApiException.
  // - La respuesta es una lista JSON: conviértala con _leerJson y Tarea.fromJson.
  // Siga el mismo patrón que obtenerInfo().
  // Se comprueba con: flutter test test/tareas_service_test.dart
  Future<List<Tarea>> obtenerTareas() async {
    final respuesta =
        await _cliente.get(_uri('/v1/tareas')).timeout(_tiempoMaximo);
    if (respuesta.statusCode != 200) {
      throw ApiException('La API respondió ${respuesta.statusCode}');
    }
    final lista = _leerJson(respuesta) as List<dynamic>;
    return lista
        .map((e) => Tarea.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // TODO 4: POST /v1/tareas.
  // - Envíe nueva.toJson() codificado con jsonEncode.
  // - Incluya la cabecera Content-Type: application/json.
  // - La API responde 201 con la tarea creada; si no, lance ApiException.
  Future<Tarea> crearTarea(NuevaTarea nueva) async {
    final respuesta = await _cliente
        .post(
          _uri('/v1/tareas'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(nueva.toJson()),
        )
        .timeout(_tiempoMaximo);
    if (respuesta.statusCode != 201) {
      throw ApiException('La API respondió ${respuesta.statusCode}');
    }
    return Tarea.fromJson(_leerJson(respuesta) as Map<String, dynamic>);
  }
}
