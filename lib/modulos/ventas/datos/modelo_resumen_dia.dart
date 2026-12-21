class ModeloResumenDia {
  final double totalVendido;
  final int cantidadTransacciones;
  final double gananciaEstimada;
  final String? nombreProductoMasVendido;
  final int unidadesProductoMasVendido;
  final int cantidadProductosStockBajo;

  ModeloResumenDia({
    required this.totalVendido,
    required this.cantidadTransacciones,
    required this.gananciaEstimada,
    required this.nombreProductoMasVendido,
    required this.unidadesProductoMasVendido,
    required this.cantidadProductosStockBajo,
  });

  factory ModeloResumenDia.fromJson(Map<String, dynamic> json) {
    final productoMasVendido = json['producto_mas_vendido'];

    return ModeloResumenDia(
      totalVendido: double.parse(json['total_vendido'].toString()),
      cantidadTransacciones: json['cantidad_transacciones'] as int,
      gananciaEstimada: json['ganancia_estimada'] == null
          ? 0
          : double.parse(json['ganancia_estimada'].toString()),
      nombreProductoMasVendido:
      productoMasVendido != null ? productoMasVendido['nombre'] : null,
      unidadesProductoMasVendido:
      productoMasVendido != null ? productoMasVendido['unidades'] as int : 0,
      cantidadProductosStockBajo:
          (json['cantidad_productos_stock_bajo'] ?? 0) as int,
    );
  }
}