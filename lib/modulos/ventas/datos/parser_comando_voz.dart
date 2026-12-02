import 'buscador_productos.dart';

class ComandoVoz {
  final int cantidad;
  final String producto;
  ComandoVoz(this.cantidad, this.producto);
}

class ParserComandoVoz {
  static const _unidades = {
    'un': 1, 'uno': 1, 'una': 1, 'dos': 2, 'tres': 3, 'cuatro': 4,
    'cinco': 5, 'seis': 6, 'siete': 7, 'ocho': 8, 'nueve': 9, 'diez': 10,
    'once': 11, 'doce': 12, 'trece': 13, 'catorce': 14, 'quince': 15,
    'veinte': 20, 'treinta': 30, 'cuarenta': 40, 'cincuenta': 50,
  };

  // Escritas ya normalizadas: la "v" pasa a "b" y la "h" desaparece
  static const _relleno = {
    'de', 'del', 'la', 'el', 'los', 'las', 'me', 'y', 'con', 'al',
    'por', 'fabor', 'porfabor', 'porfa', 'gracias',
    'dame', 'deme', 'regala', 'regalame', 'bendeme', 'quiero',
    'quisiera', 'necesito', 'ponme', 'agrega', 'agregame',
    'unos', 'unas',
  };

  static ComandoVoz? interpretar(String texto) {
    // 1. Se quita el relleno ANTES de buscar la cantidad
    final palabras = BuscadorProductos.normalizar(texto)
        .split(' ')
        .where((p) => p.isNotEmpty && !_relleno.contains(p))
        .toList();
    if (palabras.isEmpty) return null;

    // 2. La cantidad es una de las dos primeras palabras que quedan
    var cantidad = 1;
    int? posCantidad;
    for (var i = 0; i < palabras.length && i < 2; i++) {
      final n = int.tryParse(palabras[i]);
      final u = _unidades[palabras[i]];
      if (n != null || u != null) {
        cantidad = n ?? u!;
        posCantidad = i;
        break;
      }
    }

    // 3. El resto es el producto ("jugos" -> "jugo")
    final resto = <String>[];
    for (var i = 0; i < palabras.length; i++) {
      if (i == posCantidad) continue;
      var p = palabras[i];
      if (p.length > 4 && p.endsWith('s')) p = p.substring(0, p.length - 1);
      resto.add(p);
    }

    if (resto.isEmpty || cantidad < 1) return null;
    return ComandoVoz(cantidad, resto.join(' '));
  }
}