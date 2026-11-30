import 'package:flutter/material.dart';

import '../models/tarea.dart';
import '../services/tareas_service.dart';
import 'nueva_tarea_page.dart';

class ListaTareasPage extends StatefulWidget {
  const ListaTareasPage({super.key});

  @override
  State<ListaTareasPage> createState() => _ListaTareasPageState();
}

class _ListaTareasPageState extends State<ListaTareasPage> {
  final _servicio = TareasService();
  late Future<List<Tarea>> _tareas;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _tareas = _servicio.obtenerTareas();
    _cargarVersion();
  }

  void _recargar() {
    setState(() {
      _tareas = _servicio.obtenerTareas();
    });
  }

  Future<void> _cargarVersion() async {
    try {
      final info = await _servicio.obtenerInfo();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (_) {
      // Si la API no responde, la versión simplemente no se muestra.
    }
  }

  Future<void> _abrirFormulario() async {
    final creada = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NuevaTareaPage(servicio: _servicio)),
    );
    if (creada == true) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusTareas'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            icon: const Icon(Icons.refresh),
            onPressed: _recargar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      bottomNavigationBar: _version.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text('API $_version', textAlign: TextAlign.center),
              ),
            ),
      body: FutureBuilder<List<Tarea>>(
        future: _tareas,
        builder: (context, snapshot) {
          // TODO 6 (resuelto): estados de la pantalla.
          // Estado 1: cargando
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          // Estado 2: error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudieron cargar las tareas:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _recargar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }
          final tareas = snapshot.data ?? [];
          // Estado 3: lista vacía
          if (tareas.isEmpty) {
            return const Center(child: Text('No hay tareas'));
          }
          // Estado 4: con datos
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: tareas.length,
            itemBuilder: (context, i) => TareaTile(tarea: tareas[i]),
          );
        },
      ),
    );
  }
}

/// Fila de la lista.
/// VARIANTE: implemente aquí el cambio visual que indica su tarjeta de variante.
class TareaTile extends StatelessWidget {
  const TareaTile({super.key, required this.tarea});

  final Tarea tarea;

  static String formatoFecha(DateTime fecha) =>
      fecha.toIso8601String().substring(0, 10);

  @override
  Widget build(BuildContext context) {
    final fecha = tarea.fechaEntrega;
    // VARIANTE "Vencidas en rojo": la fecha de entrega se pinta en rojo
    // cuando ya pasó (antes de hoy) y la tarea no está completada.
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final vencida =
        fecha != null && !tarea.completada && fecha.isBefore(hoy);
    final rojo = Theme.of(context).colorScheme.error;
    return ListTile(
      leading: Icon(
        tarea.completada ? Icons.check_circle : Icons.radio_button_unchecked,
        color: vencida ? rojo : null,
      ),
      title: Text(tarea.titulo),
      subtitle: fecha == null
          ? null
          : Text(
              vencida
                  ? 'Entrega: ${formatoFecha(fecha)} (vencida)'
                  : 'Entrega: ${formatoFecha(fecha)}',
              style: vencida
                  ? TextStyle(color: rojo, fontWeight: FontWeight.bold)
                  : null,
            ),
    );
  }
}
