import 'package:dio/dio.dart';
import '../../../nucleo/red/cliente_http.dart';
import 'repositorio_auth.dart';
import 'modelo_tendero.dart';

/// Convierte el error del servidor en un texto para mostrar al usuario
String mensajeError(Object e) {
  if (e is DioException) {
    final d = e.response?.data;
    if (d is Map) {
      final partes = <String>[];
      d.forEach((k, v) {
        if (v is List) {
          partes.addAll(v.map((x) => '$x'));
        } else {
          partes.add('$v');
        }
      });
      if (partes.isNotEmpty) return partes.join('\n');
    }
  }
  return 'No se pudo completar la operación';
}

class RepositorioTenderos {
  final Dio _dio = ClienteHttp.dio;

  Future<Options> _opciones() async {
    final token = await RepositorioAuth().obtenerToken();
    return Options(headers: {'Authorization': 'Token $token'});
  }

  Future<List<ModeloTendero>> listar() async {
    final r = await _dio.get('/auth/tenderos/', options: await _opciones());
    return (r.data as List).map((j) => ModeloTendero.fromJson(j)).toList();
  }

  Future<ModeloTendero> crear({
    required String nombre,
    required String usuario,
    required String clave,
  }) async {
    final r = await _dio.post(
      '/auth/tenderos/',
      data: {'nombre': nombre, 'usuario': usuario, 'clave': clave},
      options: await _opciones(),
    );
    return ModeloTendero.fromJson(r.data);
  }

  Future<ModeloTendero> alternar(int id) async {
    final r = await _dio.patch('/auth/tenderos/$id/toggle/',
        options: await _opciones());
    return ModeloTendero.fromJson(r.data);
  }

  Future<void> cambiarClave(int id, String clave) async {
    await _dio.post('/auth/tenderos/$id/clave/',
        data: {'clave': clave}, options: await _opciones());
  }
}