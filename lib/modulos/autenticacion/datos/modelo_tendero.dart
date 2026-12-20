class ModeloTendero {
  final int id;
  final String nombre;
  final String usuario;
  final bool activo;

  ModeloTendero({
    required this.id,
    required this.nombre,
    required this.usuario,
    required this.activo,
  });

  factory ModeloTendero.fromJson(Map<String, dynamic> json) => ModeloTendero(
        id:      json['id'],
        nombre:  json['nombre'] ?? '',
        usuario: json['usuario'],
        activo:  json['activo'],
      );

  String get nombreVisible => nombre.isEmpty ? usuario : nombre;
}