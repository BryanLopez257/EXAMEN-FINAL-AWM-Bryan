import 'package:campustareas_app/models/tarea.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TODO 1: Tarea.fromJson lee todos los campos', () {
    final tarea = Tarea.fromJson({
      'id': 7,
      'titulo': 'Informe de Docker',
      'descripcion': 'Práctica 2',
      'fechaEntrega': '2026-12-04',
      'completada': true,
    });
    expect(tarea.id, 7);
    expect(tarea.titulo, 'Informe de Docker');
    expect(tarea.descripcion, 'Práctica 2');
    expect(tarea.fechaEntrega, DateTime(2026, 12, 4));
    expect(tarea.completada, isTrue);
  });

  test('TODO 1: Tarea.fromJson acepta una fecha nula', () {
    final tarea = Tarea.fromJson({
      'id': 1,
      'titulo': 'Sin fecha',
      'descripcion': '',
      'fechaEntrega': null,
      'completada': false,
    });
    expect(tarea.fechaEntrega, isNull);
  });

  test('TODO 2: NuevaTarea.toJson envía la fecha como AAAA-MM-DD', () {
    final json = NuevaTarea(
      titulo: 'Proyecto',
      fechaEntrega: DateTime(2026, 12, 4),
    ).toJson();
    expect(json, {
      'titulo': 'Proyecto',
      'descripcion': '',
      'fechaEntrega': '2026-12-04',
    });
  });

  test('TODO 2: NuevaTarea.toJson envía null si no hay fecha', () {
    final json = const NuevaTarea(titulo: 'Sin fecha').toJson();
    expect(json['fechaEntrega'], isNull);
  });
}
