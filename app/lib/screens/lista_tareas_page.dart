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
    _cargarVersion(); // actualiza también el indicador de conexión
  }

  /// Para "deslizar hacia abajo": recarga y espera a que termine.
  Future<void> _recargarYEsperar() async {
    _recargar();
    try {
      await _tareas;
    } catch (_) {
      // El error lo muestra el FutureBuilder.
    }
  }

  Future<void> _cargarVersion() async {
    try {
      final info = await _servicio.obtenerInfo();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (_) {
      // Si la API no responde, se oculta el indicador de conexión.
      if (mounted) setState(() => _version = '');
    }
  }

  Future<void> _abrirFormulario() async {
    final creada = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NuevaTareaPage(servicio: _servicio)),
    );
    if (creada == true) {
      _recargar();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Tarea creada'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CampusTareas'),
            Text(
              'Tus entregas del semestre',
              style: tema.textTheme.bodyMedium
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _recargar,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva'),
      ),
      bottomNavigationBar: _version.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.circle, size: 8, color: Colors.green.shade600),
                    const SizedBox(width: 6),
                    Text(
                      'API conectada · versión $_version',
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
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
            return _EstadoMensaje(
              icono: Icons.cloud_off_rounded,
              colorIcono: tema.colorScheme.error,
              titulo: 'No se pudieron cargar las tareas',
              detalle: '${snapshot.error}',
              accion: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(180, 48),
                ),
                onPressed: _recargar,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            );
          }
          final tareas = snapshot.data ?? [];
          // Estado 3: lista vacía
          if (tareas.isEmpty) {
            return RefreshIndicator(
              onRefresh: _recargarYEsperar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  _EstadoMensaje(
                    icono: Icons.task_alt_rounded,
                    titulo: 'No hay tareas',
                    detalle: 'Crea la primera con el botón "Nueva".',
                  ),
                ],
              ),
            );
          }
          // Estado 4: con datos
          return RefreshIndicator(
            onRefresh: _recargarYEsperar,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              itemCount: tareas.length + 1,
              separatorBuilder: (_, i) => SizedBox(height: i == 0 ? 20 : 10),
              itemBuilder: (context, i) => i == 0
                  ? _Resumen(tareas: tareas)
                  : TareaTile(tarea: tareas[i - 1]),
            ),
          );
        },
      ),
    );
  }
}

/// Mensaje centrado para los estados de error y lista vacía.
class _EstadoMensaje extends StatelessWidget {
  const _EstadoMensaje({
    required this.icono,
    required this.titulo,
    this.detalle,
    this.accion,
    this.colorIcono,
  });

  final IconData icono;
  final String titulo;
  final String? detalle;
  final Widget? accion;
  final Color? colorIcono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = colorIcono ?? tema.colorScheme.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 48, color: color),
            ),
            const SizedBox(height: 20),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (detalle != null) ...[
              const SizedBox(height: 8),
              Text(
                detalle!,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
            ],
            if (accion != null) ...[
              const SizedBox(height: 24),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Tarjetas con el total, las pendientes y las vencidas.
class _Resumen extends StatelessWidget {
  const _Resumen({required this.tareas});

  final List<Tarea> tareas;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final pendientes = tareas.where((t) => !t.completada).length;
    final vencidas = tareas.where(TareaTile.estaVencida).length;
    return Row(
      children: [
        _Dato(valor: tareas.length, etiqueta: 'Total', color: colores.primary),
        const SizedBox(width: 10),
        _Dato(
            valor: pendientes, etiqueta: 'Pendientes', color: colores.tertiary),
        const SizedBox(width: 10),
        _Dato(valor: vencidas, etiqueta: 'Vencidas', color: colores.error),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(
      {required this.valor, required this.etiqueta, required this.color});

  final int valor;
  final String etiqueta;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$valor',
              style: tema.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800, color: color),
            ),
            Text(
              etiqueta,
              style: tema.textTheme.labelMedium
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila de la lista.
/// VARIANTE "Vencidas en rojo": si la fecha de entrega ya pasó y la tarea no
/// está completada, la tarjeta se marca en rojo (barra lateral, ícono, fecha
/// y etiqueta "Vencida").
class TareaTile extends StatelessWidget {
  const TareaTile({super.key, required this.tarea});

  final Tarea tarea;

  static String formatoFecha(DateTime fecha) =>
      fecha.toIso8601String().substring(0, 10);

  static DateTime _hoy() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day);
  }

  static bool estaVencida(Tarea t) {
    final fecha = t.fechaEntrega;
    return fecha != null && !t.completada && fecha.isBefore(_hoy());
  }

  /// Texto relativo: "Hoy", "Mañana", "En 5 días", "Hace 3 días".
  static String _relativo(DateTime fecha) {
    final dias =
        DateTime(fecha.year, fecha.month, fecha.day).difference(_hoy()).inDays;
    if (dias == 0) return 'Hoy';
    if (dias == 1) return 'Mañana';
    if (dias == -1) return 'Ayer';
    return dias > 0 ? 'En $dias días' : 'Hace ${-dias} días';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final fecha = tarea.fechaEntrega;
    final vencida = estaVencida(tarea);
    final rojo = colores.error;

    final Color acento = tarea.completada
        ? Colors.green.shade600
        : vencida
            ? rojo
            : colores.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: vencida ? rojo.withValues(alpha: 0.5) : colores.outlineVariant,
        ),
      ),
      color: vencida ? colores.errorContainer.withValues(alpha: 0.25) : null,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: acento),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      tarea.completada
                          ? Icons.check_circle_rounded
                          : vencida
                              ? Icons.error_rounded
                              : Icons.radio_button_unchecked_rounded,
                      color: acento,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tarea.titulo,
                                  style: tema.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    decoration: tarea.completada
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              if (vencida)
                                _Etiqueta(texto: 'Vencida', color: rojo),
                            ],
                          ),
                          if (tarea.descripcion.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              tarea.descripcion,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tema.textTheme.bodyMedium?.copyWith(
                                color: colores.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          if (fecha == null)
                            Text(
                              'Sin fecha de entrega',
                              style: tema.textTheme.bodySmall
                                  ?.copyWith(color: colores.onSurfaceVariant),
                            )
                          else
                            Row(
                              children: [
                                Icon(
                                  Icons.event_rounded,
                                  size: 16,
                                  color:
                                      vencida ? rojo : colores.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Entrega: ${formatoFecha(fecha)}',
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: vencida
                                        ? rojo
                                        : colores.onSurfaceVariant,
                                    fontWeight: vencida
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _relativo(fecha),
                                  style: tema.textTheme.labelMedium?.copyWith(
                                    color: vencida ? rojo : acento,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto, required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
