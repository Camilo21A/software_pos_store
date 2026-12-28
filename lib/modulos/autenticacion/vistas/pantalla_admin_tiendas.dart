// lib/modulos/autenticacion/vistas/pantalla_admin_tiendas.dart
import 'package:flutter/material.dart';
import '../datos/modelo_tienda.dart';
import '../datos/repositorio_admin.dart';
import '../datos/repositorio_tenderos.dart' show mensajeError;
import 'pantalla_nueva_tienda.dart';

class PantallaAdminTiendas extends StatefulWidget {
  const PantallaAdminTiendas({super.key});

  @override
  State<PantallaAdminTiendas> createState() => _PantallaAdminTiendasState();
}

class _PantallaAdminTiendasState extends State<PantallaAdminTiendas> {
  final RepositorioAdmin _repo = RepositorioAdmin();
  late Future<List<ModeloTienda>> _futureTiendas;

  @override
  void initState() {
    super.initState();
    _cargarTiendas();
  }

  void _cargarTiendas() {
    setState(() {
      _futureTiendas = _repo.obtenerTiendas();
    });
  }

  void _aviso(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: color),
    );
  }

  Future<void> _nuevaTienda() async {
    final creada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PantallaNuevaTienda()),
    );
    if (creada == true) _cargarTiendas();
  }

  Future<void> _cambiarEstado(ModeloTienda tienda) async {
    final reactivar = tienda.enModoConsulta || tienda.desactivacionProgramada;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          tienda.enModoConsulta
              ? '¿Reactivar tienda?'
              : tienda.desactivacionProgramada
                  ? '¿Cancelar la desactivación?'
                  : '¿Programar desactivación?',
        ),
        content: Text(
          reactivar
              ? 'La tienda "${tienda.nombre}" volverá a operar con normalidad.'
              : 'La tienda "${tienda.nombre}" seguirá operando durante 15 días '
                  'y verá un aviso. Después pasará a modo consulta: podrá ver '
                  'sus registros, pero no registrar ventas ni modificar datos. '
                  'Puedes cancelarlo antes de esa fecha.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: reactivar
                ? null
                : FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(reactivar ? 'Confirmar' : 'Programar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final actualizada = await _repo.toggleTienda(tienda.id);
      _cargarTiendas();
      if (!mounted) return;
      if (actualizada.desactivacionProgramada) {
        _aviso(
          'Desactivación programada: ${actualizada.diasRestantes ?? 15} días',
          Colors.orange,
        );
      } else {
        _aviso('Tienda "${tienda.nombre}" reactivada', Colors.green);
      }
    } catch (e) {
      if (mounted) _aviso(mensajeError(e), Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración de tiendas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: _cargarTiendas,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_business),
        label: const Text('Nueva tienda'),
        onPressed: _nuevaTienda,
      ),
      body: FutureBuilder<List<ModeloTienda>>(
        future: _futureTiendas,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('Error al cargar tiendas:\n${snapshot.error}',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _cargarTiendas,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final tiendas = snapshot.data ?? [];

          if (tiendas.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No hay tiendas registradas',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: tiendas.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final tienda = tiendas[index];
              return _TarjetaTienda(
                tienda: tienda,
                onCambiarEstado: () => _cambiarEstado(tienda),
              );
            },
          );
        },
      ),
    );
  }
}

class _TarjetaTienda extends StatelessWidget {
  final ModeloTienda tienda;
  final VoidCallback onCambiarEstado;

  const _TarjetaTienda({required this.tienda, required this.onCambiarEstado});

  Color get _color {
    if (tienda.enModoConsulta) return Colors.red;
    if (tienda.desactivacionProgramada) return Colors.orange;
    return Colors.green;
  }

  String get _textoAccion {
    if (tienda.enModoConsulta) return 'Reactivar';
    if (tienda.desactivacionProgramada) return 'Cancelar desactivación';
    return 'Programar desactivación';
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(Icons.store, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tienda.nombre,
                        style: const TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 16),
                      ),
                      if (tienda.direccion != null &&
                          tienda.direccion!.isNotEmpty)
                        Text(tienda.direccion!,
                            style: const TextStyle(fontSize: 12)),
                      if (tienda.telefono != null &&
                          tienda.telefono!.isNotEmpty)
                        Text(tienda.telefono!,
                            style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    tienda.estadoTexto,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onCambiarEstado,
                  child: Text(_textoAccion),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}