import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../datos/repositorio_auth.dart';
import 'pantalla_principal.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _repositorio = RepositorioAuth();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _cargando = false;
  String? _error;

  String _mensajeDeError(Object e) {
    if (e is DioException) {
      // Sin respuesta: el servidor no está al alcance
      if (e.response == null) {
        return 'No se pudo conectar con el servidor';
      }
      final datos = e.response?.data;
      // Cuenta o tienda desactivada: el servidor explica el motivo
      if (e.response?.statusCode == 403 &&
          datos is Map &&
          datos['error'] is String) {
        return datos['error'] as String;
      }
    }
    return 'Usuario o contraseña incorrectos';
  }

  Future<void> _iniciarSesion() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      await _repositorio.login(_usernameCtrl.text, _passwordCtrl.text);

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const PantallaPrincipal()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = _mensajeDeError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameCtrl,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Usuario'),
            ),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 16),
            _cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _iniciarSesion,
                    child: const Text('Ingresar'),
                  ),
          ],
        ),
      ),
    );
  }
}