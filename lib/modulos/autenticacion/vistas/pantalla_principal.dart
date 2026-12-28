import 'package:flutter/material.dart';
import '../datos/repositorio_auth.dart';
import '../datos/modelo_usuario.dart' show SesionUsuario;
import '../datos/modelo_tienda.dart';
import '../datos/repositorio_tienda.dart';
import 'pantalla_login.dart';
import 'pantalla_admin_tiendas.dart';
import 'pantalla_tenderos.dart';
import '../../inventario/vistas/pantalla_inventario.dart';
import '../../ventas/vistas/pantalla_nueva_venta.dart';
import '../../ventas/vistas/pantalla_historial_ventas.dart';
import '../../inventario/vistas/pantalla_nueva_entrada.dart';
import '../../ventas/datos/repositorio_ventas.dart';
import '../../ventas/datos/modelo_resumen_dia.dart';

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  final _repositorio = RepositorioAuth();
  final _repositorioVentas = RepositorioVentas();

  bool _cerrandoSesion = false;
  SesionUsuario? _sesion;
  ModeloTienda? _tienda;

  ModeloResumenDia? _resumenDelDia;
  bool _cargandoResumen = false;
  String? _errorResumen;

  @override
  void initState() {
    super.initState();
    _cargarSesion();
  }

  Future<void> _cargarSesion() async {
    final sesion = await _repositorio.obtenerSesionActual();
    if (!mounted) return;
    setState(() => _sesion = sesion);

    // El admin no tiene tienda, así que solo cargamos el resumen para tiendas
    if (sesion != null && !sesion.esAdmin) {
      await _cargarTienda();
      await _cargarResumen();
    }
  }

  Future<void> _cargarResumen() async {
    setState(() {
      _cargandoResumen = true;
      _errorResumen = null;
    });

    try {
      final resumen = await _repositorioVentas.obtenerResumenDia();
      if (!mounted) return;
      setState(() => _resumenDelDia = resumen);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorResumen = 'No se pudo cargar el resumen del día');
    } finally {
      if (mounted) setState(() => _cargandoResumen = false);
    }
  }

  Future<void> _cargarTienda() async {
    try {
      final t = await RepositorioTienda().obtenerMiTienda();
      if (mounted) setState(() => _tienda = t);
    } catch (_) {
      // Si falla, la app sigue sin aviso; el servidor igual bloquea la escritura
    }
  }

  Future<void> _cerrarSesion() async {
    setState(() => _cerrandoSesion = true);
    await _repositorio.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PantallaLogin()),
        (route) => false,
      );
    }
  }

  // Abre una pantalla y, al volver, refresca el dashboard
  Future<void> _abrirPantalla(Widget pantallaDestino) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => pantallaDestino),
    );
    if (mounted && _sesion != null && !_sesion!.esAdmin) {
      _cargarResumen();
      _cargarTienda();
    }
  }

  // Convierte 50808.0 en "$50.808"
  String _formatearPesos(double valor) {
    final textoConPuntos = valor.round().toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (coincidencia) => '.',
        );
    return '\$$textoConPuntos';
  }

  @override
  Widget build(BuildContext context) {
    if (_sesion == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel principal'),
        actions: [
          _cerrandoSesion
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Cerrar sesión',
                  onPressed: _cerrarSesion,
                ),
        ],
      ),
      body: _sesion!.esAdmin ? _construirVistaAdmin() : _construirVistaTienda(),
    );
  }

  Widget _construirVistaAdmin() {
    return Center(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.store),
        label: const Text('Administrar tiendas'),
        onPressed: () => _abrirPantalla(const PantallaAdminTiendas()),
      ),
    );
  }

  Widget _construirAvisoTienda() {
    final t = _tienda;
    if (t == null) return const SizedBox.shrink();

    final String texto;
    final Color color;
    if (t.enModoConsulta) {
      texto = 'Tu tienda está en modo consulta: puedes ver tus registros, '
          'pero no registrar ventas ni modificar datos. '
          'Habla con el administrador.';
      color = Colors.red;
    } else if (t.desactivacionProgramada && t.diasRestantes != null) {
      texto = 'Tu tienda pasará a modo consulta en ${t.diasRestantes} '
          '${t.diasRestantes == 1 ? 'día' : 'días'}. '
          'Después podrás ver tus registros, pero no modificarlos.';
      color = Colors.orange;
    } else {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: color.withValues(alpha: 0.1),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: color),
              const SizedBox(width: 12),
              Expanded(child: Text(texto)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirVistaTienda() {
    final sesion = _sesion!;
    return RefreshIndicator(
      onRefresh: () async {
        await _cargarTienda();
        await _cargarResumen();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _construirAvisoTienda(),
          // Sesión guardada antes de existir los roles
          if (sesion.rol == null)
            const Card(
              color: Color(0xFFFFF3E0),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Cierra sesión y vuelve a entrar para actualizar tus permisos.',
                ),
              ),
            ),
          Text(
            sesion.esPropietario ? 'Resumen de hoy' : 'Mis ventas de hoy',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _construirSeccionResumen(),
          const SizedBox(height: 24),
          _construirBotonesNavegacion(),
        ],
      ),
    );
  }

  Widget _construirSeccionResumen() {
    if (_cargandoResumen && _resumenDelDia == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorResumen != null && _resumenDelDia == null) {
      return Column(
        children: [
          Text(_errorResumen!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            onPressed: _cargarResumen,
          ),
        ],
      );
    }

    final resumen = _resumenDelDia!;
    final esPropietario = _sesion!.esPropietario;
    final hayStockBajo = resumen.cantidadProductosStockBajo > 0;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.25,
      children: [
        _TarjetaResumen(
          icono: Icons.attach_money,
          titulo: esPropietario ? 'Vendido hoy' : 'Vendiste hoy',
          valor: _formatearPesos(resumen.totalVendido),
          colorIcono: Colors.green,
        ),
        _TarjetaResumen(
          icono: Icons.receipt_long,
          titulo: 'Transacciones',
          valor: '${resumen.cantidadTransacciones}',
          colorIcono: Colors.blue,
        ),
        // La ganancia y el stock bajo son solo del propietario
        if (esPropietario)
          _TarjetaResumen(
            icono: Icons.trending_up,
            titulo: 'Ganancia estimada',
            valor: _formatearPesos(resumen.gananciaEstimada),
            colorIcono: Colors.teal,
          ),
        _TarjetaResumen(
          icono: Icons.star,
          titulo: 'Más vendido',
          valor: resumen.nombreProductoMasVendido ?? 'Sin ventas',
          detalle: resumen.nombreProductoMasVendido != null
              ? '${resumen.unidadesProductoMasVendido} uds.'
              : null,
          colorIcono: Colors.orange,
        ),
        if (esPropietario)
          _TarjetaResumen(
            icono: hayStockBajo ? Icons.warning_amber : Icons.check_circle,
            titulo: 'Stock bajo',
            valor: hayStockBajo
                ? '${resumen.cantidadProductosStockBajo} productos'
                : 'Todo en orden',
            colorIcono: hayStockBajo ? Colors.red : Colors.green,
            alPresionar: () => _abrirPantalla(const PantallaInventario()),
          ),
      ],
    );
  }

  Widget _construirBotonesNavegacion() {
    final esPropietario = _sesion!.esPropietario;
    final enConsulta = _tienda?.enModoConsulta ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.point_of_sale),
          label: const Text('Nueva venta'),
          onPressed: enConsulta
              ? null
              : () => _abrirPantalla(const PantallaNuevaVenta()),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.inventory_2),
          label: Text(esPropietario ? 'Inventario' : 'Consultar inventario'),
          onPressed: () => _abrirPantalla(const PantallaInventario()),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.receipt_long),
          label: Text(esPropietario ? 'Historial de ventas' : 'Mis ventas'),
          onPressed: () => _abrirPantalla(const PantallaHistorialVentas()),
        ),
        if (esPropietario) ...[
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.local_shipping),
            label: const Text('Entrada de mercancía'),
            onPressed: enConsulta
                ? null
                : () => _abrirPantalla(const PantallaNuevaEntrada()),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.people),
            label: const Text('Mis tenderos'),
            onPressed: () => _abrirPantalla(const PantallaTenderos()),
          ),
        ],
      ],
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final String? detalle;
  final Color colorIcono;
  final VoidCallback? alPresionar;

  const _TarjetaResumen({
    required this.icono,
    required this.titulo,
    required this.valor,
    required this.colorIcono,
    this.detalle,
    this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: alPresionar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icono, color: colorIcono, size: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    valor,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (detalle != null)
                    Text(detalle!, style: const TextStyle(fontSize: 12)),
                  Text(
                    titulo,
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}