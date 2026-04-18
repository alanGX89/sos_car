import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/services/api_service.dart';

/// Tracking en tiempo real para SOS Car.
///
/// Mecánico: envía GPS al backend cada vez que se mueve ≥ 10m (o cada 5s).
/// Cliente:  hace polling cada 5s para ver dónde está su mecánico.
class TrackingProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  LatLng? _mechanicLocation;
  LatLng? _clientLocation;
  bool _isTracking = false;
  String? _activeJobId;
  StreamSubscription<Position>? _positionStream;
  Timer? _pollingTimer;

  LatLng? get mechanicLocation => _mechanicLocation;
  LatLng? get clientLocation => _clientLocation;
  bool get isTracking => _isTracking;
  String? get activeJobId => _activeJobId;

  // ── Mecánico: iniciar envío de ubicación ───────────────────────────────────
  Future<bool> startSendingLocation({required String jobId}) async {
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) return false;

    _activeJobId = jobId;
    _isTracking = true;
    notifyListeners();

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // enviar solo si se movió ≥ 10 metros
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: settings).listen(
      (Position pos) async {
        _mechanicLocation = LatLng(pos.latitude, pos.longitude);
        notifyListeners();
        await _api.sendLocation(pos.latitude, pos.longitude);
      },
    );

    return true;
  }

  /// Reporta la ubicación actual del mecánico una sola vez
  /// (al abrir la app o activar disponibilidad).
  Future<void> reportCurrentLocation() async {
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) return;

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _mechanicLocation = LatLng(pos.latitude, pos.longitude);
      notifyListeners();
      await _api.sendLocation(pos.latitude, pos.longitude);
    } catch (_) {}
  }

  void stopTracking() {
    _positionStream?.cancel();
    _positionStream = null;
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isTracking = false;
    _activeJobId = null;
    notifyListeners();
  }

  // ── Cliente: polling de ubicación del mecánico ─────────────────────────────
  void startPollingMechanicLocation(String mechanicId, LatLng myLocation) {
    _clientLocation = myLocation;
    notifyListeners();

    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      try {
        final data = await _api.getMechanicLocation(mechanicId);
        if (data['latitude'] != null && data['longitude'] != null) {
          _mechanicLocation = LatLng(
            (data['latitude'] as num).toDouble(),
            (data['longitude'] as num).toDouble(),
          );
          notifyListeners();
        }
      } catch (_) {}
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void setClientLocation(LatLng location) {
    _clientLocation = location;
    notifyListeners();
  }

  // ── Cálculos ───────────────────────────────────────────────────────────────
  double? get distanceKm {
    if (_mechanicLocation == null || _clientLocation == null) return null;
    const calc = Distance();
    return calc.as(LengthUnit.Kilometer, _mechanicLocation!, _clientLocation!);
  }

  /// ETA estimado asumiendo velocidad promedio urbana de 30 km/h
  int? get etaMinutes {
    final d = distanceKm;
    if (d == null) return null;
    return ((d / 30) * 60).ceil();
  }

  // ── Permisos ───────────────────────────────────────────────────────────────
  Future<bool> _ensureLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return perm == LocationPermission.always ||
        perm == LocationPermission.whileInUse;
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _pollingTimer?.cancel();
    super.dispose();
  }
}
