import '../../inventario/datos/modelo_producto.dart';

/// Búsqueda aproximada de productos por nombre y sinónimos.
/// Tolera tildes, mayúsculas, errores de ortografía y pronunciación
/// ("koka" -> "Coca cola", "manzna" -> "Manzana").
class BuscadorProductos {
  /// Pasa a minúsculas, quita tildes y unifica letras que suenan igual.
  static String normalizar(String texto) {
    var t = texto.toLowerCase();
    const origen  = 'áàäâéèëêíìïîóòöôúùüûñ';
    const destino = 'aaaaeeeeiiiioooouuuun';
    for (var i = 0; i < origen.length; i++) {
      t = t.replaceAll(origen[i], destino[i]);
    }
    t = t
        .replaceAll('ll', 'y')
        .replaceAll('h', '')
        .replaceAll('v', 'b')
        .replaceAll('z', 's')
        .replaceAll('k', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
    return t;
  }

  static int _distancia(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var anterior = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final actual = List<int>.filled(b.length + 1, 0);
      actual[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final costo = a[i - 1] == b[j - 1] ? 0 : 1;
        final borrar = anterior[j] + 1;
        final insertar = actual[j - 1] + 1;
        final cambiar = anterior[j - 1] + costo;
        actual[j] = [borrar, insertar, cambiar].reduce((x, y) => x < y ? x : y);
      }
      anterior = actual;
    }
    return anterior[b.length];
  }

  /// Parecido entre dos palabras sueltas, de 0 a 1.
  static double _similitudPalabra(String q, String t) {
    if (q == t || t.startsWith(q)) return 1.0;
    if (q.length < 3) return 0.0; // palabras muy cortas: solo coincidencia exacta
    if (t.contains(q)) return 0.9;

    final completa = 1 - _distancia(q, t) / (q.length > t.length ? q.length : t.length);

    // Para cuando el usuario aún no terminó de escribir la palabra
    final prefijo = t.substring(0, q.length < t.length ? q.length : t.length);
    final parcial = (1 - _distancia(q, prefijo) / q.length) * 0.95;

    return completa > parcial ? completa : parcial;
  }

  /// Puntaje de una consulta contra un texto (nombre o sinónimo), de 0 a 1.
  static double _puntuar(String consulta, String candidato) {
    if (consulta.isEmpty || candidato.isEmpty) return 0;

    // "cocacola" debe encontrar "coca cola"
    final qJunta = consulta.replaceAll(' ', '');
    final cJunta = candidato.replaceAll(' ', '');
    if (qJunta.length >= 3 && cJunta.contains(qJunta)) return 0.9;

    final qPalabras = consulta.split(' ');
    final cPalabras = candidato.split(' ');

    var suma = 0.0;
    for (final q in qPalabras) {
      var mejor = 0.0;
      for (final c in cPalabras) {
        final s = _similitudPalabra(q, c);
        if (s > mejor) mejor = s;
      }
      suma += mejor;
    }
    return suma / qPalabras.length;
  }

  /// Devuelve los productos que se parecen a la consulta, del más al menos parecido.
  static List<ModeloProducto> buscar(
    List<ModeloProducto> productos,
    String consulta, {
    double umbral = 0.75,
  }) {
    final q = normalizar(consulta);
    if (q.isEmpty) return productos;

    final resultados = <MapEntry<ModeloProducto, double>>[];
    for (final p in productos) {
      var mejor = _puntuar(q, normalizar(p.nombre));
      for (final s in p.sinonimos) {
        final puntaje = _puntuar(q, normalizar(s));
        if (puntaje > mejor) mejor = puntaje;
      }
      if (mejor >= umbral) resultados.add(MapEntry(p, mejor));
    }

    resultados.sort((a, b) {
      final c = b.value.compareTo(a.value);
      return c != 0 ? c : a.key.nombre.compareTo(b.key.nombre);
    });
    return resultados.map((e) => e.key).toList();
  }
}