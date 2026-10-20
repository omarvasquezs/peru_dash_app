import 'dart:math' as math;
import 'package:flutter/material.dart';

// -----------------------------------------------------------------
// WIDGET DE MAPA EN VIVO ESTILO GOOGLE MAPS (GPS LIVE TRACKING)
// -----------------------------------------------------------------
class LiveTrackingMapWidget extends StatefulWidget {
  final String originName;
  final String destinationName;
  final String driverName;
  final String driverVehicle;
  final bool isDriverView;
  final double height;
  final int statusStep;

  const LiveTrackingMapWidget({
    super.key,
    required this.originName,
    required this.destinationName,
    required this.driverName,
    required this.driverVehicle,
    this.isDriverView = false,
    this.height = 360,
    this.statusStep = 3,
  });

  @override
  State<LiveTrackingMapWidget> createState() => _LiveTrackingMapWidgetState();
}

class _LiveTrackingMapWidgetState extends State<LiveTrackingMapWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _isTrafficVisible = true;
  bool _isSatellite = false;
  double _zoomLevel = 1.0;
  int _currentEtaMinutes = 5;
  double _remainingKm = 1.6;

  bool get _isBeachDestination =>
      widget.destinationName.toLowerCase().contains('playa') ||
      widget.destinationName.toLowerCase().contains('hermosa');

  List<Offset> get _routeWaypoints {
    if (_isBeachDestination) {
      // Ruta desde Restaurante en Lima bajando por la Panamericana Sur hacia Punta Hermosa / Playa
      return const [
        Offset(0.18, 0.22), // Restaurante (Lima)
        Offset(0.28, 0.32),
        Offset(0.36, 0.44), // Intercambio Panamericana Sur
        Offset(0.46, 0.56),
        Offset(0.58, 0.68), // Peaje Villa / Lurín
        Offset(0.70, 0.78), // Carretera Panamericana Sur km 43
        Offset(0.84, 0.86), // Casa de Playa (Punta Hermosa)
      ];
    }
    // Ruta estándar urbana (San Isidro -> San Borja)
    return const [
      Offset(0.12, 0.78), // Origen (Restaurante San Isidro)
      Offset(0.24, 0.74),
      Offset(0.36, 0.62),
      Offset(0.48, 0.58),
      Offset(0.56, 0.44),
      Offset(0.68, 0.38),
      Offset(0.80, 0.26),
      Offset(0.90, 0.18), // Destino (Cliente)
    ];
  }

  @override
  void initState() {
    super.initState();
    final maxMinutes = _isBeachDestination ? 14 : 5;
    final maxKm = _isBeachDestination ? 8.4 : 1.6;

    _animController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _isBeachDestination ? 18 : 14),
    )..addListener(() {
        setState(() {
          final progress = _animController.value;
          _remainingKm = (maxKm * (1.0 - progress)).clamp(0.1, maxKm);
          _currentEtaMinutes = (maxMinutes * (1.0 - progress)).ceil().clamp(1, maxMinutes);
        });
      });

    _animController.repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getDriverPositionAndHeading(double t) {
    if (widget.statusStep <= 2) {
      // Motorizado en el restaurante (recibido, cocinando o recogiendo)
      return {'pos': _routeWaypoints.first, 'angle': 0.0};
    }
    if (widget.statusStep >= 4) {
      // Motorizado en destino (entregado)
      return {'pos': _routeWaypoints.last, 'angle': 0.0};
    }

    if (_routeWaypoints.length < 2) {
      return {'pos': const Offset(0.5, 0.5), 'angle': 0.0};
    }

    final totalSegments = _routeWaypoints.length - 1;
    final scaled = t * totalSegments;
    final segIndex = scaled.floor().clamp(0, totalSegments - 1);
    final segT = scaled - segIndex;

    final p1 = _routeWaypoints[segIndex];
    final p2 = _routeWaypoints[segIndex + 1];

    final currentPos = Offset(
      p1.dx + (p2.dx - p1.dx) * segT,
      p1.dy + (p2.dy - p1.dy) * segT,
    );

    final angle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
    return {'pos': currentPos, 'angle': angle};
  }

  void _openFullScreenMap(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGoogleMapsWatermark(false),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'Tracking GPS',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(ctx),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF16A34A)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.fiber_manual_record, color: Color(0xFF16A34A), size: 10),
                  SizedBox(width: 4),
                  Text('GPS ACTIVO', style: TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) {
                  return LiveTrackingMapWidget(
                    originName: widget.originName,
                    destinationName: widget.destinationName,
                    driverName: widget.driverName,
                    driverVehicle: widget.driverVehicle,
                    isDriverView: widget.isDriverView,
                    height: box.maxHeight,
                  );
                },
              ),
            ),
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 18, offset: Offset(0, 4))],
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.two_wheeler, color: Colors.orange, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(widget.driverName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                          Text('En camino • Llega en $_currentEtaMinutes min (${_remainingKm.toStringAsFixed(1)} km)', style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(widget.driverVehicle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.phone, color: Color(0xFF16A34A), size: 26),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: _isSatellite
            ? (isDark ? const Color(0xFF131F2E) : const Color(0xFF2C3E50))
            : (isDark ? const Color(0xFF182230) : const Color(0xFFF4F3F0)), // Fondo Google Maps Día
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFCBD5E1), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mapW = constraints.maxWidth;
            final mapH = constraints.maxHeight.isFinite ? constraints.maxHeight : widget.height;

            return Stack(
              children: [
                // 1. Capa Vectorial de Google Maps (Calles, Manzanas, Parques y Ruta)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LimaGoogleMapPainter(
                      waypoints: _routeWaypoints,
                      driverProgress: _animController.value,
                      isTrafficVisible: _isTrafficVisible,
                      isSatellite: _isSatellite,
                      isDarkMode: isDark,
                      zoomLevel: _zoomLevel,
                    ),
                  ),
                ),

                // 2. Pin de Origen (Restaurante)
                Positioned(
                  left: (_routeWaypoints.first.dx * mapW) - 16,
                  top: (_routeWaypoints.first.dy * mapH) - 34,
                  child: _buildMapPin(
                    title: widget.originName,
                    icon: Icons.storefront,
                    color: Colors.orange,
                    isDark: isDark,
                  ),
                ),

                // 3. Pin de Destino (Cliente / Casa de Playa)
                Positioned(
                  left: (_routeWaypoints.last.dx * mapW) - 16,
                  top: (_routeWaypoints.last.dy * mapH) - 34,
                  child: _buildMapPin(
                    title: _isBeachDestination
                        ? '🏖️ Casa de Playa (Punta Hermosa)'
                        : widget.destinationName,
                    icon: _isBeachDestination ? Icons.beach_access : Icons.home_filled,
                    color: _isBeachDestination ? const Color(0xFF0284C7) : const Color(0xFFEA4335), // Azul costa o Rojo Teardrop
                    isDark: isDark,
                  ),
                ),

                // 4. Marcador del Repartidor (Moto con radar GPS pulsante y ángulo de giro)
                AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    final curState = _getDriverPositionAndHeading(_animController.value);
                    final curPos = curState['pos'] as Offset;
                    final curAngle = curState['angle'] as double;

                    return Positioned(
                      left: (curPos.dx * mapW) - 22,
                      top: (curPos.dy * mapH) - 22,
                      child: Transform.rotate(
                        angle: curAngle,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Pulso radar de señal GPS
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF4285F4).withValues(alpha: 0.22),
                                border: Border.all(color: const Color(0xFF4285F4).withValues(alpha: 0.7), width: 1.5),
                              ),
                            ),
                            // Ícono de moto Google Blue
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF1A73E8), // Azul Google
                                boxShadow: [
                                  BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2)),
                                ],
                              ),
                              child: const Icon(Icons.two_wheeler, color: Colors.white, size: 18),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                // 5. Header Superior: Turn-by-Turn o Info de Llegada Google Maps
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: widget.isDriverView
                      ? _buildDriverGpsNavigationHeader(isDark)
                      : _buildCustomerTrackingHeader(isDark),
                ),

                // 6. Controles flotantes oficiales de Google Maps (Zoom, Tráfico, Satélite, Pantalla completa, Recenter)
                Positioned(
                  right: 10,
                  bottom: 34,
                  child: Column(
                    children: [
                      // Botón Expandir a Pantalla Completa
                      _buildMapIconButton(
                        icon: Icons.fullscreen,
                        color: const Color(0xFF1A73E8),
                        tooltip: 'Ampliar mapa completo',
                        isDark: isDark,
                        onTap: () => _openFullScreenMap(context),
                      ),
                      const SizedBox(height: 6),
                      // Controles Zoom (+) y (-)
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () => setState(() => _zoomLevel = (_zoomLevel + 0.15).clamp(0.8, 1.6)),
                              child: const Padding(
                                padding: EdgeInsets.all(7.0),
                                child: Icon(Icons.add, size: 18, color: Color(0xFF5F6368)),
                              ),
                            ),
                            Container(height: 1, width: 22, color: const Color(0xFFE2E8F0)),
                            InkWell(
                              onTap: () => setState(() => _zoomLevel = (_zoomLevel - 0.15).clamp(0.8, 1.6)),
                              child: const Padding(
                                padding: EdgeInsets.all(7.0),
                                child: Icon(Icons.remove, size: 18, color: Color(0xFF5F6368)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Capa Tráfico
                      _buildMapIconButton(
                        icon: _isTrafficVisible ? Icons.traffic : Icons.traffic_outlined,
                        color: _isTrafficVisible ? const Color(0xFF16A34A) : Colors.grey,
                        tooltip: 'Tráfico en tiempo real',
                        isDark: isDark,
                        onTap: () => setState(() => _isTrafficVisible = !_isTrafficVisible),
                      ),
                      const SizedBox(height: 6),
                      // Capa Satélite
                      _buildMapIconButton(
                        icon: _isSatellite ? Icons.layers : Icons.layers_outlined,
                        color: _isSatellite ? Colors.orange : Colors.grey,
                        tooltip: 'Satélite / Mapa',
                        isDark: isDark,
                        onTap: () => setState(() => _isSatellite = !_isSatellite),
                      ),
                      const SizedBox(height: 6),
                      // Pegman Street View (Ícono clásico Google Maps en amarillo)
                      _buildMapIconButton(
                        icon: Icons.person_pin_circle,
                        color: const Color(0xFFF9AB00),
                        tooltip: 'Street View',
                        isDark: isDark,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Street View disponible en Lima (San Isidro / San Borja)'), duration: Duration(seconds: 2)),
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      // Recenter GPS
                      _buildMapIconButton(
                        icon: Icons.my_location,
                        color: const Color(0xFF1A73E8),
                        tooltip: 'Centrar en el repartidor',
                        isDark: isDark,
                        onTap: () {
                          _animController.forward(from: 0.45);
                        },
                      ),
                    ],
                  ),
                ),

                // 7. Logo Google Oficial e indicador GPS en vivo
                Positioned(
                  bottom: 8,
                  left: 10,
                  child: Row(
                    children: [
                      _buildGoogleMapsWatermark(isDark),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black54 : Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.5)),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.fiber_manual_record, color: Color(0xFF16A34A), size: 8),
                            SizedBox(width: 4),
                            Text(
                              'GPS Activo (Lima, PE)',
                              style: TextStyle(color: Color(0xFF16A34A), fontSize: 9.5, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 8. Barra de escala Google Maps en la esquina inferior derecha
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black45 : Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('200 m ⎸', style: TextStyle(color: Color(0xFF5F6368), fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Logo oficial multicolor de Google Maps
  Widget _buildGoogleMapsWatermark(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? Colors.black87 : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('G', style: TextStyle(color: Color(0xFF4285F4), fontWeight: FontWeight.w900, fontSize: 12)),
          Text('o', style: TextStyle(color: Color(0xFFEA4335), fontWeight: FontWeight.w900, fontSize: 12)),
          Text('o', style: TextStyle(color: Color(0xFFFBBC05), fontWeight: FontWeight.w900, fontSize: 12)),
          Text('g', style: TextStyle(color: Color(0xFF4285F4), fontWeight: FontWeight.w900, fontSize: 12)),
          Text('l', style: TextStyle(color: Color(0xFF34A853), fontWeight: FontWeight.w900, fontSize: 12)),
          Text('e', style: TextStyle(color: Color(0xFFEA4335), fontWeight: FontWeight.w900, fontSize: 12)),
          SizedBox(width: 4),
          Text('Maps', style: TextStyle(color: Color(0xFF5F6368), fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCustomerTrackingHeader(bool isDark) {
    String titleText = 'En camino • $_currentEtaMinutes min';
    String subText = '${_remainingKm.toStringAsFixed(1)} km restantes • ${widget.driverVehicle}';
    IconData headerIcon = Icons.two_wheeler;
    Color headerColor = Colors.orange;

    if (widget.statusStep == 0) {
      titleText = 'Pedido Confirmado';
      subText = 'Enviado a cocina de ${widget.originName}';
      headerIcon = Icons.receipt_long;
      headerColor = Colors.blueGrey;
    } else if (widget.statusStep == 1) {
      titleText = '👨‍🍳 Cocinando en ${widget.originName}';
      subText = 'Preparando orden • ${widget.driverName} notificado';
      headerIcon = Icons.soup_kitchen;
      headerColor = Colors.orange;
    } else if (widget.statusStep == 2) {
      titleText = '🛵 Motorizado en el Restaurante';
      subText = '${widget.driverName} recogiendo pedido en ${widget.originName}';
      headerIcon = Icons.storefront;
      headerColor = const Color(0xFF2563EB);
    } else if (widget.statusStep == 3) {
      titleText = _isBeachDestination
          ? '🚀 En Ruta a la Playa • $_currentEtaMinutes min'
          : '🚀 En camino • $_currentEtaMinutes min';
      subText = _isBeachDestination
          ? 'Panamericana Sur km 43 • ${_remainingKm.toStringAsFixed(1)} km restantes'
          : '${_remainingKm.toStringAsFixed(1)} km restantes • ${widget.driverVehicle}';
      headerIcon = Icons.two_wheeler;
      headerColor = const Color(0xFF16A34A);
    } else if (widget.statusStep >= 4) {
      titleText = '✅ ¡Entregado con Éxito!';
      subText = _isBeachDestination
          ? 'Entregado en Casa de Playa, Punta Hermosa'
          : 'Entregado en ${widget.destinationName}';
      headerIcon = Icons.check_circle;
      headerColor = const Color(0xFF16A34A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.96) : Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: headerColor.withValues(alpha: 0.15),
            ),
            child: Icon(headerIcon, color: headerColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        titleText,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: headerColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: headerColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.statusStep == 3 ? 'GPS EN VIVO' : 'ACTIVO',
                        style: TextStyle(color: headerColor, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                Text(
                  subText,
                  style: TextStyle(color: isDark ? Colors.white60 : const Color(0xFF64748B), fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.fullscreen, color: Color(0xFF1A73E8), size: 22),
            tooltip: 'Pantalla completa',
            onPressed: () => _openFullScreenMap(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverGpsNavigationHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.96) : Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981), width: 1.2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.green.withValues(alpha: 0.15),
            ),
            child: const Icon(Icons.turn_right, color: Colors.green, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'En 150m gire a la derecha',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  'Hacia Av. Javier Prado Este • ${_remainingKm.toStringAsFixed(1)} km ($_currentEtaMinutes min)',
                  style: const TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('GPS ON', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPin({
    required String title,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: isDark ? Colors.black87 : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color, width: 1.2),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Text(
            title.split('(').first.trim(),
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Icon(icon, color: color, size: 24),
      ],
    );
  }

  Widget _buildMapIconButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.94) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------
// PAINTER VECTORIAL DE MAPA DE LIMA (Estilo Google Maps Oficial)
// -----------------------------------------------------------------
class _LimaGoogleMapPainter extends CustomPainter {
  final List<Offset> waypoints;
  final double driverProgress;
  final bool isTrafficVisible;
  final bool isSatellite;
  final bool isDarkMode;
  final double zoomLevel;

  _LimaGoogleMapPainter({
    required this.waypoints,
    required this.driverProgress,
    required this.isTrafficVisible,
    required this.isSatellite,
    required this.isDarkMode,
    this.zoomLevel = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Color de Fondo del Mapa (Google Maps Beige / Dark Navy)
    final bgPaint = Paint()
      ..color = isSatellite
          ? (isDarkMode ? const Color(0xFF121E2C) : const Color(0xFF263238))
          : (isDarkMode ? const Color(0xFF182230) : const Color(0xFFF4F3F0));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Costa Verde / Océano Pacífico o Canal (Esquina inferior izquierda)
    final oceanPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF0F263B) : const Color(0xFFC5E1F9) // Azul agua Google Maps
      ..style = PaintingStyle.fill;
    final oceanPath = Path();
    oceanPath.moveTo(0, size.height * 0.92);
    oceanPath.quadraticBezierTo(size.width * 0.08, size.height * 0.90, size.width * 0.14, size.height);
    oceanPath.lineTo(0, size.height);
    oceanPath.close();
    canvas.drawPath(oceanPath, oceanPaint);

    // 3. Manzanas urbanas (Bloques de la ciudad - San Isidro / San Borja)
    final blockPaint = Paint()
      ..color = isSatellite
          ? const Color(0xFF1A2938)
          : (isDarkMode ? const Color(0xFF223042) : Colors.white)
      ..style = PaintingStyle.fill;

    final blockBorderPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF2A3A4E) : const Color(0xFFE5E2DA)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    void drawBlock(Rect rect, {double radius = 4}) {
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
      canvas.drawRRect(rrect, blockPaint);
      canvas.drawRRect(rrect, blockBorderPaint);
    }

    drawBlock(Rect.fromLTWH(size.width * 0.04, size.height * 0.08, size.width * 0.22, size.height * 0.26));
    drawBlock(Rect.fromLTWH(size.width * 0.30, size.height * 0.10, size.width * 0.28, size.height * 0.22));
    drawBlock(Rect.fromLTWH(size.width * 0.63, size.height * 0.06, size.width * 0.32, size.height * 0.26));
    drawBlock(Rect.fromLTWH(size.width * 0.06, size.height * 0.44, size.width * 0.24, size.height * 0.38));
    drawBlock(Rect.fromLTWH(size.width * 0.36, size.height * 0.42, size.width * 0.22, size.height * 0.40));
    drawBlock(Rect.fromLTWH(size.width * 0.65, size.height * 0.44, size.width * 0.28, size.height * 0.38));

    // Edificaciones 3D sutiles dentro de las manzanas (estilo Google Maps edificios)
    final buildingPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF27384D) : const Color(0xFFECE9E2)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.06, size.height * 0.10, size.width * 0.08, size.height * 0.09), const Radius.circular(2)),
      buildingPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.38, size.height * 0.46, size.width * 0.12, size.height * 0.08), const Radius.circular(2)),
      buildingPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.70, size.height * 0.12, size.width * 0.10, size.height * 0.10), const Radius.circular(2)),
      buildingPaint,
    );

    // 4. Parques verdes icónicos (Bosque El Olivar de San Isidro / Parque Castilla)
    final parkPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF1B3D2F) : const Color(0xFFCEEAD6) // Verde Google Maps
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.10, size.height * 0.14, size.width * 0.12, size.height * 0.14), const Radius.circular(6)),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.68, size.height * 0.54, size.width * 0.15, size.height * 0.16), const Radius.circular(6)),
      parkPaint,
    );

    // 5. Calles secundarias (Blancas con borde fino en modo día)
    final streetBorderPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF2C3E55) : const Color(0xFFDDD8D0)
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke;

    final streetPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF243346) : Colors.white
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    void drawStreet(Offset from, Offset to) {
      canvas.drawLine(from, to, streetBorderPaint);
      canvas.drawLine(from, to, streetPaint);
    }

    drawStreet(Offset(0, size.height * 0.38), Offset(size.width, size.height * 0.38));
    drawStreet(Offset(0, size.height * 0.68), Offset(size.width, size.height * 0.68));
    drawStreet(Offset(size.width * 0.28, 0), Offset(size.width * 0.28, size.height));
    drawStreet(Offset(size.width * 0.60, 0), Offset(size.width * 0.60, size.height));

    // 6. Gran Vía Expresa / Paseo de la República con Metropolitano
    final viaExpresaBorder = Paint()
      ..color = isDarkMode ? const Color(0xFF334155) : const Color(0xFFD6D3CD)
      ..strokeWidth = 10.0
      ..style = PaintingStyle.stroke;
    final viaExpresaFill = Paint()
      ..color = isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1EFEA)
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.32, 0), Offset(size.width * 0.32, size.height), viaExpresaBorder);
    canvas.drawLine(Offset(size.width * 0.32, 0), Offset(size.width * 0.32, size.height), viaExpresaFill);

    // Línea de bus central del Metropolitano (roja fina)
    final metroPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.32, 0), Offset(size.width * 0.32, size.height), metroPaint);

    // 7. Gran Avenida Principal (Av. Javier Prado) en Amarillo Google Maps
    final mainAvenueBorder = Paint()
      ..color = isDarkMode ? const Color(0xFF384C66) : const Color(0xFFF3C769)
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final mainAvenueFill = Paint()
      ..color = isDarkMode ? const Color(0xFF4A6282) : const Color(0xFFFCE7A2) // Amarillo Google Maps
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final avenuePath = Path();
    avenuePath.moveTo(0, size.height * 0.88);
    avenuePath.lineTo(size.width * 0.50, size.height * 0.50);
    avenuePath.lineTo(size.width, size.height * 0.12);

    canvas.drawPath(avenuePath, mainAvenueBorder);
    canvas.drawPath(avenuePath, mainAvenueFill);

    // 8. Rótulos de Calles y Parques en el Mapa
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    void drawStreetLabel(String text, Offset pos, {double angle = 0.0, Color? customColor, double fontSize = 8.5}) {
      textPainter.text = TextSpan(
        text: text,
        style: TextStyle(
          color: customColor ?? (isDarkMode ? Colors.white38 : const Color(0xFF78716C)),
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      );
      textPainter.layout();
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      if (angle != 0) canvas.rotate(angle);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }

    drawStreetLabel('AV. JAVIER PRADO ESTE', Offset(size.width * 0.28, size.height * 0.69), angle: -0.62);
    drawStreetLabel('VÍA EXPRESA / METROPOLITANO', Offset(size.width * 0.33, size.height * 0.82), angle: -1.57, fontSize: 7.5);
    drawStreetLabel('AV. RIVERA NAVARRETE', Offset(size.width * 0.62, size.height * 0.78), angle: -1.57);
    drawStreetLabel('🌳 Bosque El Olivar', Offset(size.width * 0.105, size.height * 0.19), customColor: isDarkMode ? const Color(0xFF4ADE80) : const Color(0xFF166534), fontSize: 7.5);
    drawStreetLabel('🌲 Parque Castilla', Offset(size.width * 0.685, size.height * 0.59), customColor: isDarkMode ? const Color(0xFF4ADE80) : const Color(0xFF166534), fontSize: 7.5);

    // 9. RUTA CALCULADA GOOGLE MAPS (Polyline Azul con borde nítido)
    final routePath = Path();
    for (int i = 0; i < waypoints.length; i++) {
      final pt = Offset(waypoints[i].dx * size.width, waypoints[i].dy * size.height);
      if (i == 0) {
        routePath.moveTo(pt.dx, pt.dy);
      } else {
        routePath.lineTo(pt.dx, pt.dy);
      }
    }

    // Borde exterior azul oscuro Google
    final routeBorderPaint = Paint()
      ..color = const Color(0xFF1967D2)
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(routePath, routeBorderPaint);

    // Relleno de ruta Google Blue brillante
    final routePaint = Paint()
      ..color = const Color(0xFF4285F4) // Google Blue
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(routePath, routePaint);

    // Chevrons direccionales (> > >) animados a lo largo de la ruta
    final chevronPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < waypoints.length - 1; i++) {
      final p1 = Offset(waypoints[i].dx * size.width, waypoints[i].dy * size.height);
      final p2 = Offset(waypoints[i + 1].dx * size.width, waypoints[i + 1].dy * size.height);
      final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
      final ang = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);

      canvas.save();
      canvas.translate(mid.dx, mid.dy);
      canvas.rotate(ang);
      final chPath = Path()
        ..moveTo(-4, -3)
        ..lineTo(0, 0)
        ..lineTo(-4, 3);
      canvas.drawPath(chPath, chevronPaint);
      canvas.restore();
    }

    // 10. Segmento de Tráfico en Tiempo Real
    if (isTrafficVisible && waypoints.length >= 5) {
      // Segmento Moderado (Naranja Google)
      final trafficPath = Path();
      final pA = Offset(waypoints[3].dx * size.width, waypoints[3].dy * size.height);
      final pB = Offset(waypoints[4].dx * size.width, waypoints[4].dy * size.height);
      trafficPath.moveTo(pA.dx, pA.dy);
      trafficPath.lineTo(pB.dx, pB.dy);

      final trafficBorder = Paint()
        ..color = const Color(0xFFE65100)
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(trafficPath, trafficBorder);

      final trafficPaint = Paint()
        ..color = const Color(0xFFFB8C00) // Tráfico Naranja Google
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(trafficPath, trafficPaint);

      // Segmento Fluido (Verde Google en la recta final)
      if (waypoints.length >= 7) {
        final greenPath = Path();
        final pG1 = Offset(waypoints[5].dx * size.width, waypoints[5].dy * size.height);
        final pG2 = Offset(waypoints[6].dx * size.width, waypoints[6].dy * size.height);
        greenPath.moveTo(pG1.dx, pG1.dy);
        greenPath.lineTo(pG2.dx, pG2.dy);

        final greenBorder = Paint()
          ..color = const Color(0xFF1B5E20)
          ..strokeWidth = 6.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawPath(greenPath, greenBorder);

        final greenPaint = Paint()
          ..color = const Color(0xFF34A853) // Verde Google Maps
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawPath(greenPath, greenPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LimaGoogleMapPainter oldDelegate) {
    return oldDelegate.driverProgress != driverProgress ||
        oldDelegate.isTrafficVisible != isTrafficVisible ||
        oldDelegate.isSatellite != isSatellite ||
        oldDelegate.isDarkMode != isDarkMode ||
        oldDelegate.zoomLevel != zoomLevel;
  }
}
