import 'package:flutter/material.dart';
import '../datos/repositorio_admin.dart';
import '../datos/repositorio_tenderos.dart' show mensajeError;

class PantallaNuevaTienda extends StatefulWidget {
  const PantallaNuevaTienda({super.key});

  @override
  State<PantallaNuevaTienda> createState() => _PantallaNuevaTiendaState();
}

class _PantallaNuevaTiendaState extends State<PantallaNuevaTienda> {
  final _formKey = GlobalKey<FormState>();
  final _repo = RepositorioAdmin();

  final _nombre     = TextEditingController();
  final _direccion  = TextEditingController();
  final _telefono   = TextEditingController();
  final _propNombre = TextEditingController();
  final _propUsuario = TextEditingController();
  final _propClave  = TextEditingController();

  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _direccion.dispose();
    _telefono.dispose();
    _propNombre.dispose();
    _propUsuario.dispose();
    _propClave.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      await _repo.crearTienda(
        nombre: _nombre.text.trim(),
        direccion: _direccion.text.trim(),
        telefono: _telefono.text.trim(),
        propietarioNombre: _propNombre.text.trim(),
        propietarioUsuario: _propUsuario.text.trim(),
        propietarioClave: _propClave.text,
      );
      if (!mounted) return;

      // No hay auto-registro: el administrador entrega estas credenciales
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
          title: const Text('Tienda registrada'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Entrega estas credenciales al propietario:'),
              const SizedBox(height: 12),
              SelectableText('Usuario: ${_propUsuario.text.trim()}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              SelectableText('Contraseña: ${_propClave.text}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Listo'),
            ),
          ],
        ),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = mensajeError(e);
      });
    }
  }

  String? _obligatorio(String? v, String campo) =>
      (v == null || v.trim().isEmpty) ? '$campo es obligatorio' : null;

  InputDecoration _decoracion(String etiqueta) => InputDecoration(
        labelText: etiqueta,
        border: const OutlineInputBorder(),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva tienda')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Datos de la tienda',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombre,
              decoration: _decoracion('Nombre de la tienda *'),
              validator: (v) => _obligatorio(v, 'El nombre'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _direccion,
              decoration: _decoracion('Dirección'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telefono,
              keyboardType: TextInputType.phone,
              decoration: _decoracion('Teléfono'),
            ),
            const SizedBox(height: 24),
            Text('Propietario',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _propNombre,
              decoration: _decoracion('Nombre del propietario *'),
              validator: (v) => _obligatorio(v, 'El nombre'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _propUsuario,
              autocorrect: false,
              decoration: _decoracion('Usuario *'),
              validator: (v) => _obligatorio(v, 'El usuario'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _propClave,
              decoration: _decoracion('Contraseña (mínimo 8) *'),
              validator: (v) => _obligatorio(v, 'La contraseña'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: _guardando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Registrar tienda'),
            ),
          ],
        ),
      ),
    );
  }
}