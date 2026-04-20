import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import 'tracking_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MechanicTrackingScreen extends StatefulWidget {
  final String requestId;
  final double clientLat;
  final double clientLng;

  const MechanicTrackingScreen({
    super.key,
    required this.requestId,
    required this.clientLat,
    required this.clientLng,
  });

  @override
  State<MechanicTrackingScreen> createState() => _MechanicTrackingScreenState();
}

class _MechanicTrackingScreenState extends State<MechanicTrackingScreen> {
  late LatLng _clientLocation;
  bool _arrived = false;

  @override
  void initState() {
    super.initState();
    _clientLocation = LatLng(widget.clientLat, widget.clientLng);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TrackingProvider>().startSendingLocation(
            jobId: widget.requestId,
          );
    });
  }

  @override
  void dispose() {
    context.read<TrackingProvider>().stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracking = context.watch<TrackingProvider>();
    final myPos  = tracking.mechanicLocation ?? _clientLocation;
    final etaMins = tracking.etaMinutes;
    final distKm  = tracking.distanceKm;

    return Scaffold(
      body: Stack(
        children: [
          // ── Mapa ──────────────────────────────────────────────────────────
          FlutterMap(
            options: MapOptions(
              initialCenter: _clientLocation,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'bo.soscar.app',
              ),
              MarkerLayer(
                markers: [
                  // Cliente varado
                  Marker(
                    point: _clientLocation,
                    width: 50, height: 50,
                    child: _ClientMarker(),
                  ),
                  // Mi posición (mecánico)
                  Marker(
                    point: myPos,
                    width: 50, height: 50,
                    child: _MyMechanicMarker(),
                  ),
                ],
              ),
              PolylineLayer<Object>(
                polylines: [
                  Polyline(
                    points: [myPos, _clientLocation],
                    strokeWidth: 3,
                    color: AppColors.greenPrimary.withOpacity(0.6),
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
                  colors: [AppColors.charcoal, AppColors.charcoal.withOpacity(0)],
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
                    'Navegando hacia el cliente',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 17,
                        fontWeight: FontWeight.w700, color: AppColors.white),
                  ),
                  const Spacer(),
                  // Indicador GPS activo
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.greenPrimary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.greenLight.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(
                              color: AppColors.greenMedium, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 5),
                        const Text('GPS', style: TextStyle(fontFamily: 'Poppins',
                            fontSize: 11, color: AppColors.greenLight,
                            fontWeight: FontWeight.w600)),
                      ],
                    ),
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
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: AppColors.lightGray,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 16),

                  // Dirección al cliente
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.emergency.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(FontAwesomeIcons.car, size: 22, color: AppColors.emergency),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Cliente varado',
                                style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                                    fontWeight: FontWeight.w700, color: AppColors.charcoal)),
                            Text('Llanta pinchada · Honda Civic 2019',
                                style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                                    color: AppColors.darkGray)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ETA y distancia
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          label: 'Distancia', icon: '📍',
                          value: distKm != null
                              ? '${distKm.toStringAsFixed(1)} km'
                              : '—',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatBox(
                          label: 'ETA', icon: '⏱️',
                          value: etaMins != null ? '$etaMins min' : '—',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Botones de acción
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.phone_rounded, size: 18),
                          label: const Text('Llamar'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _arrived ? null : () => setState(() => _arrived = true),
                          icon: Icon(_arrived
                              ? Icons.check_circle_rounded
                              : Icons.location_on_rounded, size: 18),
                          label: Text(_arrived ? '¡Llegué!' : 'Llegué'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: _arrived
                                ? AppColors.greenDark
                                : AppColors.greenPrimary,
                          ),
                        ),
                      ),
                    ],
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

class _ClientMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.emergency.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.emergency, width: 2.5),
      ),
      child: const Center(
          child: Icon(FontAwesomeIcons.car, color: AppColors.emergency, size: 20)),
    );
  }
}

class _MyMechanicMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.greenPrimary,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 2.5),
        boxShadow: [BoxShadow(
            color: AppColors.greenPrimary.withOpacity(0.4), blurRadius: 8)],
      ),
      child: const Center(
          child: Icon(FontAwesomeIcons.wrench, color: AppColors.white, size: 20)),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String icon;
  final String value;
  const _StatBox({required this.label, required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                      color: AppColors.darkGray)),
              Text(value,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 15,
                      fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            ],
          ),
        ],
      ),
    );
  }
}
