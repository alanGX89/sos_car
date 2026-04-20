import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import 'tracking_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ClientTrackingScreen extends StatefulWidget {
  final String requestId;
  final String mechanicId;

  const ClientTrackingScreen({
    super.key,
    required this.requestId,
    required this.mechanicId,
  });

  @override
  State<ClientTrackingScreen> createState() => _ClientTrackingScreenState();
}

class _ClientTrackingScreenState extends State<ClientTrackingScreen> {
  final _mapController = MapController();

  // Ubicación del cliente (debería venir del GPS del dispositivo)
  static const LatLng _myLocation = LatLng(-17.7833, -63.1821);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TrackingProvider>().startPollingMechanicLocation(
            widget.mechanicId,
            _myLocation,
          );
    });
  }

  @override
  void dispose() {
    context.read<TrackingProvider>().stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracking = context.watch<TrackingProvider>();
    final mechPos  = tracking.mechanicLocation;
    final etaMins  = tracking.etaMinutes;
    final distKm   = tracking.distanceKm;

    return Scaffold(
      body: Stack(
        children: [
          // ── Mapa ──────────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _myLocation,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'bo.soscar.app',
              ),
              MarkerLayer(
                markers: [
                  // Marcador del cliente (mi posición)
                  Marker(
                    point: _myLocation,
                    width: 50,
                    height: 50,
                    child: _PulsingMarker(color: AppColors.greenPrimary),
                  ),
                  // Marcador del mecánico
                  if (mechPos != null)
                    Marker(
                      point: mechPos,
                      width: 50,
                      height: 50,
                      child: const _MechanicMarker(),
                    ),
                ],
              ),
              // Línea mecánico → cliente
              if (mechPos != null)
                PolylineLayer<Object>(
                  polylines: [
                    Polyline(
                      points: [mechPos, _myLocation],
                      strokeWidth: 3,
                      color: AppColors.greenPrimary.withOpacity(0.7),
                      pattern: const StrokePattern.dotted(),
                    ),
                  ],
                ),
            ],
          ),

          // ── Header ─────────────────────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(16,
                  MediaQuery.of(context).padding.top + 12, 16, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.charcoal,
                    AppColors.charcoal.withOpacity(0),
                  ],
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_rounded,
                          color: AppColors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Tu mecánico en camino',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 17,
                        fontWeight: FontWeight.w700, color: AppColors.white),
                  ),
                ],
              ),
            ),
          ),

          // ── Panel inferior ──────────────────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20,
                  MediaQuery.of(context).padding.bottom + 20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1),
                      blurRadius: 20),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Barra indicadora
                  Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.lightGray,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Estado
                  Row(
                    children: [
                      Container(
                        width: 14, height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.greenPrimary,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(
                              color: AppColors.greenPrimary.withOpacity(0.5),
                              blurRadius: 8)],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'En camino hacia ti',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
                            fontWeight: FontWeight.w700, color: AppColors.charcoal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ETA y distancia
                  Row(
                    children: [
                      Expanded(
                        child: _InfoChip(
                          icon: Icons.timer_outlined,
                          label: 'ETA',
                          value: etaMins != null ? '$etaMins min' : '—',
                          color: AppColors.greenPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoChip(
                          icon: Icons.social_distance_outlined,
                          label: 'Distancia',
                          value: distKm != null
                              ? '${distKm.toStringAsFixed(1)} km'
                              : '—',
                          color: AppColors.darkSlate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Mecánico info
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.greenSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48, height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.greenPrimary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                              child: Icon(FontAwesomeIcons.wrench, size: 22, color: AppColors.greenDark)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Carlos Rojas',
                                  style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                                      fontWeight: FontWeight.w700, color: AppColors.charcoal)),
                              const Text('Motor · Frenos',
                                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                                      color: AppColors.darkGray)),
                            ],
                          ),
                        ),
                        // Botón llamar
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.greenPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.phone_rounded,
                              color: AppColors.white, size: 20),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets del mapa ──────────────────────────────────────────────────────────
class _PulsingMarker extends StatefulWidget {
  final Color color;
  const _PulsingMarker({required this.color});

  @override
  State<_PulsingMarker> createState() => _PulsingMarkerState();
}

class _PulsingMarkerState extends State<_PulsingMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.5, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withOpacity(0.2 * _anim.value),
        ),
        child: Center(
          child: Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}

class _MechanicMarker extends StatelessWidget {
  const _MechanicMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.charcoal,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.greenMedium, width: 2.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 6)],
      ),
      child: const Center(child: Icon(FontAwesomeIcons.wrench, color: AppColors.white, size: 20)),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoChip({
    required this.icon, required this.label,
    required this.value, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                      color: AppColors.darkGray)),
              Text(value,
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
                      fontWeight: FontWeight.w700, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
