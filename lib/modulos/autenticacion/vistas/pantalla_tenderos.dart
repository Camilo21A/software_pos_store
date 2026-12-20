import 'package:flutter/material.dart';
import '../datos/modelo_tendero.dart';
import '../datos/repositorio_tenderos.dart';

class PantallaTenderos extends StatefulWidget {
  const PantallaTenderos({super.key});

  @override
  State<PantallaTenderos> createState() => _PantallaTenderosState();
}

class _PantallaTenderosState extends State<PantallaTenderos> {
  final _repo = RepositorioTenderos();
  List<ModeloTendero> _tenderos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista = await _repo.listar();
      if (!mounted) return;
      setState(() {
        _tenderos = lista;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = mensajeError(e);
        _cargando = false;
      });
    }
  }

  void _aviso(String texto, {Color color = Colors.green}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: color),
    );
  }

  Future<void> _nuevoTendero() async {
    final nombre  = TextEditingController();
    final usuario = TextEditingController();
    final clave   = TextEditingController();
    String? error;
    bool guardando = false;

    final creado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Nuevo tendero'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombre,
                  decoration: const InputDecoration(
                      labelText: 'Nombre', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: usuario,
                  autocorrect: false,
                  decoration: const InputDecoration(
                      labelText: 'Usuario', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: clave,
                  decoration: const InputDecoration(
                      labelText: 'Contraseña (mínimo 8)',
                      border: OutlineInputBorder()),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(error!,
                        style: const TextStyle(color: Colors.red)),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: guardando ? null : () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: guardando
                  ? null
                  : () async {
                      setD(() {
                        guardando = true;
                        error = null;
                      });
                      try {
                        await _repo.crear(
                          nombre:  nombre.text.trim(),
                          usuario: usuario.text.trim(),
                          clave:   clave.text,
                        );
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        setD(() {
                          guardando = false;
                          error = mensajeError(e);
                        });
                      }
                    },
              child: guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Crear'),
            ),
          ],
        ),
      ),
    );

    if (creado == true) {
      _aviso('Tendero creado');
      _cargar();
    }
  }

  Future<void> _cambiarClave(ModeloTendero t) async {
    final clave = TextEditingController();
    String? error;
    bool guardando = false;

    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text('Nueva contraseña para ${t.nombreVisible}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: clave,
                decoration: const InputDecoration(
                    labelText: 'Contraseña (mínimo 8)',
                    border: OutlineInputBorder()),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(error!,
                      style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: guardando ? null : () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: guardando
                  ? null
                  : () async {
                      setD(() {
                        guardando = true;
                        error = null;
                      });
                      try {
                        await _repo.cambiarClave(t.id, clave.text);
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        setD(() {
                          guardando = false;
                          error = mensajeError(e);
                        });
                      }
                    },
              child: const Text('Cambiar'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      _aviso('Contraseña cambiada. Se cerró su sesión.');
    }
  }

  Future<void> _alternar(ModeloTendero t) async {
    final desactivar = t.activo;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(desactivar
            ? '¿Desactivar a ${t.nombreVisible}?'
            : '¿Reactivar a ${t.nombreVisible}?'),
        content: Text(desactivar
            ? 'No podrá iniciar sesión y se cerrará su sesión actual. '
              'Sus ventas anteriores se conservan.'
            : 'Podrá volver a iniciar sesión con su contraseña.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: desactivar
                ? FilledButton.styleFrom(backgroundColor: Colors.red)
                : null,
            child: Text(desactivar ? 'Desactivar' : 'Reactivar'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _repo.alternar(t.id);
      _aviso(desactivar ? 'Tendero desactivado' : 'Tendero reactivado',
          color: desactivar ? Colors.orange : Colors.green);
      _cargar();
    } catch (e) {
      _aviso(mensajeError(e), color: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tenderos'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargar),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo tendero'),
        onPressed: _nuevoTendero,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _tenderos.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.people_outline,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('Aún no tienes tenderos',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                      itemCount: _tenderos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final t = _tenderos[i];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: t.activo
                                  ? Colors.green.withOpacity(0.4)
                                  : Colors.red.withOpacity(0.3),
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: t.activo
                                  ? Colors.green.withOpacity(0.15)
                                  : Colors.red.withOpacity(0.1),
                              child: Icon(Icons.person,
                                  color: t.activo ? Colors.green : Colors.red),
                            ),
                            title: Text(t.nombreVisible,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                            subtitle: Text(
                                '${t.usuario}  ·  ${t.activo ? 'Activo' : 'Desactivado'}'),
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'clave') _cambiarClave(t);
                                if (v == 'toggle') _alternar(t);
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                    value: 'clave',
                                    child: Text('Cambiar contraseña')),
                                PopupMenuItem(
                                    value: 'toggle',
                                    child: Text(
                                        t.activo ? 'Desactivar' : 'Reactivar')),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}