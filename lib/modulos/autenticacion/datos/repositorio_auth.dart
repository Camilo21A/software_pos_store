import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../nucleo/red/cliente_http.dart';
import 'modelo_usuario.dart';

class RepositorioAuth {
  final _storage = const FlutterSecureStorage();

  Future<SesionUsuario> login(String username, String password) async {
    final respuesta = await ClienteHttp.dio.post('/auth/login/', data: {
      'username': username,
      'password': password,
    });

    final token   = respuesta.data['token'] as String;
    final esAdmin = respuesta.data['es_admin'] as bool;
    final rol     = respuesta.data['rol'] as String?;

    await _storage.write(key: 'token',    value: token);
    await _storage.write(key: 'es_admin', value: esAdmin.toString());
    if (rol != null) {
      await _storage.write(key: 'rol', value: rol);
    } else {
      await _storage.delete(key: 'rol');
    }

    return SesionUsuario(
      token:   token,
      esAdmin: esAdmin,
      rol:     rol,
      tienda:  respuesta.data['tienda'] != null
          ? ModeloTienda.fromJson(respuesta.data['tienda'])
          : null,
    );
  }

  Future<void> logout() async {
    final token = await _storage.read(key: 'token');
    try {
      await ClienteHttp.dio.post(
        '/auth/logout/',
        options: Options(headers: {'Authorization': 'Token $token'}),
      );
    } catch (_) {
      // Si el token ya no sirve (por ejemplo, cuenta desactivada),
      // igual se limpia la sesión local para que no quede atrapado
    } finally {
      await _storage.delete(key: 'token');
      await _storage.delete(key: 'es_admin');
      await _storage.delete(key: 'rol');
    }
  }

  Future<bool> haySesionActiva() async {
    final token = await _storage.read(key: 'token');
    return token != null;
  }

  Future<String?> obtenerToken() async {
    return await _storage.read(key: 'token');
  }

  Future<SesionUsuario?> obtenerSesionActual() async {
    final token   = await _storage.read(key: 'token');
    final esAdmin = await _storage.read(key: 'es_admin');
    final rol     = await _storage.read(key: 'rol');

    if (token == null) return null;

    return SesionUsuario(
      token:   token,
      esAdmin: esAdmin == 'true',
      rol:     rol,
      tienda:  null,
    );
  }
}