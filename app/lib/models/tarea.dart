/// Tarea tal como la devuelve la API de CampusTareas.
class Tarea {
  const Tarea({
    required this.id,
    required this.titulo,
    this.descripcion = '',
    this.fechaEntrega,
    this.completada = false,
  });

  final int id;
  final String titulo;
  final String descripcion;
  final DateTime? fechaEntrega;
  final bool completada;

  // TODO 1: construir una Tarea a partir del JSON de la API.
  // Ejemplo de lo que envía la API:
  //   {"id": 1, "titulo": "Informe", "descripcion": "",
  //    "fechaEntrega": "2026-12-04", "completada": false}
  // Cuidado: "fechaEntrega" puede venir como null.
  // Se comprueba con: flutter test test/tarea_test.dart
  factory Tarea.fromJson(Map<String, dynamic> json) {
    final fecha = json['fechaEntrega'] as String?;
    return Tarea(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      descripcion: (json['descripcion'] as String?) ?? '',
      fechaEntrega: fecha == null ? null : DateTime.parse(fecha),
      completada: (json['completada'] as bool?) ?? false,
    );
  }
}

/// Datos que se envían a la API para crear una tarea.
class NuevaTarea {
  const NuevaTarea({
    required this.titulo,
    this.descripcion = '',
    this.fechaEntrega,
  });

  final String titulo;
  final String descripcion;
  final DateTime? fechaEntrega;

  // TODO 2: convertir a JSON para enviarlo a la API.
  // Claves: "titulo", "descripcion" y "fechaEntrega".
  // La fecha va como texto "AAAA-MM-DD" o como null si no se eligió.
  Map<String, dynamic> toJson() {
    final fecha = fechaEntrega;
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'fechaEntrega': fecha == null ? null : _formatoFecha(fecha),
    };
  }

  /// AAAA-MM-DD con ceros a la izquierda (sin hora ni zona horaria).
  static String _formatoFecha(DateTime f) =>
      '${f.year.toString().padLeft(4, '0')}-'
      '${f.month.toString().padLeft(2, '0')}-'
      '${f.day.toString().padLeft(2, '0')}';
}

/// Respuesta de GET /v1/info.
class InfoApi {
  const InfoApi({required this.version, required this.replica});

  final String version;
  final String replica;

  factory InfoApi.fromJson(Map<String, dynamic> json) => InfoApi(
        version: json['version'] as String,
        replica: json['replica'] as String,
      );
}
