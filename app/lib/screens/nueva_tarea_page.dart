import 'package:flutter/material.dart';

import '../models/tarea.dart';
import '../services/tareas_service.dart';

class NuevaTareaPage extends StatefulWidget {
  const NuevaTareaPage({super.key, required this.servicio});

  final TareasService servicio;

  @override
  State<NuevaTareaPage> createState() => _NuevaTareaPageState();
}

class _NuevaTareaPageState extends State<NuevaTareaPage> {
  final _formulario = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _descripcion = TextEditingController();
  DateTime? _fechaEntrega;
  bool _guardando = false;

  @override
  void dispose() {
    _titulo.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    FocusScope.of(context).unfocus(); // cierra el teclado antes del calendario
    final hoy = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaEntrega ?? hoy,
      firstDate: hoy.subtract(const Duration(days: 365)),
      lastDate: hoy.add(const Duration(days: 730)),
    );
    if (!mounted) return;
    // Al cerrar el calendario Flutter devuelve el foco al último campo.
    FocusScope.of(context).unfocus();
    if (fecha != null) setState(() => _fechaEntrega = fecha);
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      await widget.servicio.crearTarea(
        NuevaTarea(
          titulo: _titulo.text.trim(),
          descripcion: _descripcion.text.trim(),
          fechaEntrega: _fechaEntrega,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('No se pudo guardar: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final fecha = _fechaEntrega;
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva tarea')),
      // Tocar fuera de los campos cierra el teclado.
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Form(
          key: _formulario,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                'Completa los datos de la entrega. Solo el título es obligatorio.',
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: colores.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titulo,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  hintText: 'Ej.: Informe de laboratorio',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (valor) => (valor == null || valor.trim().isEmpty)
                    ? 'El título es obligatorio'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcion,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Detalles opcionales',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 48),
                    child: Icon(Icons.notes_rounded),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Material(
                color: fecha == null
                    ? colores.surfaceContainerLow
                    : colores.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: fecha == null
                        ? colores.outlineVariant
                        : colores.primary,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _elegirFecha,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.event_rounded,
                            color: fecha == null
                                ? colores.onSurfaceVariant
                                : colores.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Fecha de entrega',
                                  style: tema.textTheme.labelMedium?.copyWith(
                                      color: colores.onSurfaceVariant)),
                              const SizedBox(height: 2),
                              Text(
                                fecha == null
                                    ? 'Elegir fecha de entrega'
                                    : 'Entrega: ${fecha.toIso8601String().substring(0, 10)}',
                                style: tema.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        if (fecha != null)
                          IconButton(
                            tooltip: 'Quitar fecha',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () =>
                                setState(() => _fechaEntrega = null),
                          )
                        else
                          Icon(Icons.chevron_right_rounded,
                              color: colores.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_guardando ? 'Guardando…' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
