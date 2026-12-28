// lib/modulos/autenticacion/datos/modelo_tienda.dart
class ModeloTienda {
  final int id;
  final String nombre;
  final String? direccion;
  final String? telefono;
  final bool activa;
  final bool enModoConsulta;
  final int? diasRestantes;
  final String? fechaDesactivacion;
  final bool desactivacionProgramada;

  ModeloTienda({
    required this.id,
    required this.nombre,
    this.direccion,
    this.telefono,
    required this.activa,
    this.enModoConsulta = false,
    this.diasRestantes,
    this.fechaDesactivacion,
    this.desactivacionProgramada = false,
  });

  factory ModeloTienda.fromJson(Map<String, dynamic> json) {
    return ModeloTienda(
      id:        json['id'],
      nombre:    json['nombre'],
      direccion: json['direccion'],
      telefono:  json['telefono'],
      activa:    json['activa'],
      enModoConsulta: json['en_modo_consulta'] ?? false,
      diasRestantes: json['dias_restantes'] as int?,
      fechaDesactivacion: json['fecha_desactivacion'] as String?,
      desactivacionProgramada: json['desactivacion_programada'] ?? false,
    );
  }

  /// Texto corto del estado, para la lista del administrador
  String get estadoTexto {
    if (enModoConsulta) return 'Modo consulta';
    if (desactivacionProgramada) {
      final d = diasRestantes;
      if (d == null) return 'Desactivación programada';
      return 'Se desactiva en $d ${d == 1 ? 'día' : 'días'}';
    }
    return 'Activa';
  }
}