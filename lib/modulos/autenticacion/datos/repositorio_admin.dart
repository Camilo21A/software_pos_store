// lib/modulos/autenticacion/datos/repositorio_admin.dart
import 'package:dio/dio.dart';

import '../../../nucleo/constantes/constantes_api.dart';
import '../../../nucleo/red/cliente_http.dart';
import 'modelo_tienda.dart';
import 'repositorio_auth.dart';

class RepositorioAdmin {
  final Dio _dio = ClienteHttp.dio;

  Future<Options> _opcionesConToken() async {
    final token = await RepositorioAuth().obtenerToken();
    return Options(headers: {'Authorization': 'Token $token'});
  }

  Future<List<ModeloTienda>> obtenerTiendas() async {
    final opciones = await _opcionesConToken();
    final respuesta = await _dio.get(
      ConstantesApi.tiendasUrl,
      options: opciones,
    );
    final List lista = respuesta.data;
    return lista.map((json) => ModeloTienda.fromJson(json)).toList();
  }

  /// Programa la desactivación (aviso de 15 días), la cancela o reactiva
  Future<ModeloTienda> toggleTienda(int id) async {
    final opciones = await _opcionesConToken();
    final respuesta = await _dio.patch(
      ConstantesApi.toggleTiendaUrl(id),
      options: opciones,
    );
    return ModeloTienda.fromJson(respuesta.data);
  }

  /// Registra una tienda junto con su propietario (HU-02)
  Future<ModeloTienda> crearTienda({
    required String nombre,
    String direccion = '',
    String telefono = '',
    required String propietarioNombre,
    required String propietarioUsuario,
    required String propietarioClave,
  }) async {
    final opciones = await _opcionesConToken();
    final respuesta = await _dio.post(
      ConstantesApi.tiendasUrl,
      data: {
        'nombre': nombre,
        'direccion': direccion,
        'telefono': telefono,
        'propietario_nombre': propietarioNombre,
        'propietario_usuario': propietarioUsuario,
        'propietario_clave': propietarioClave,
      },
      options: opciones,
    );
    return ModeloTienda.fromJson(respuesta.data);
  }
}