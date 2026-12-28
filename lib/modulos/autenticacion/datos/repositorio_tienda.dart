import 'package:dio/dio.dart';
import '../../../nucleo/red/cliente_http.dart';
import 'modelo_tienda.dart';
import 'repositorio_auth.dart';

class RepositorioTienda {
  final Dio _dio = ClienteHttp.dio;

  Future<ModeloTienda> obtenerMiTienda() async {
    final token = await RepositorioAuth().obtenerToken();
    final r = await _dio.get(
      '/auth/mi-tienda/',
      options: Options(headers: {'Authorization': 'Token $token'}),
    );
    return ModeloTienda.fromJson(r.data);
  }
}