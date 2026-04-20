import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Constantes globales de SOS Car
class AppConstants {
  AppConstants._();

  static const String appName = 'SOS Car';
  static const String logoPath = 'assets/images/logo.png';

  // ── Especialidades del mecánico ──────────────────────────────────────────
  static const List<MechanicSpecialty> specialties = [
    MechanicSpecialty(
      id: 'llantas',
      name: 'Llantas',
      icon: FontAwesomeIcons.carBurst,
      description: 'Cambio y reparación de neumáticos',
    ),
    MechanicSpecialty(
      id: 'bateria',
      name: 'Batería',
      icon: FontAwesomeIcons.carBattery,
      description: 'Arranque y reemplazo de batería',
    ),
    MechanicSpecialty(
      id: 'motor',
      name: 'Motor',
      icon: FontAwesomeIcons.gear,
      description: 'Diagnóstico y reparación de motor',
    ),
    MechanicSpecialty(
      id: 'frenos',
      name: 'Frenos',
      icon: FontAwesomeIcons.circleExclamation,
      description: 'Pastillas, discos y sistema de frenos',
    ),
    MechanicSpecialty(
      id: 'carroceria',
      name: 'Carrocería',
      icon: FontAwesomeIcons.carOn,
      description: 'Golpes, pintura y chapa',
    ),
    MechanicSpecialty(
      id: 'diagnostico',
      name: 'Diagnóstico',
      icon: FontAwesomeIcons.magnifyingGlassChart,
      description: 'Scanner electrónico OBD',
    ),
    MechanicSpecialty(
      id: 'remolque',
      name: 'Remolque',
      icon: FontAwesomeIcons.truckFront,
      description: 'Servicio de grúa y remolque',
    ),
    MechanicSpecialty(
      id: 'combustible',
      name: 'Combustible',
      icon: FontAwesomeIcons.gasPump,
      description: 'Abastecimiento de emergencia',
    ),
    MechanicSpecialty(
      id: 'electrico_automotriz',
      name: 'Eléctrico',
      icon: FontAwesomeIcons.bolt,
      description: 'Sistema eléctrico del vehículo',
    ),
  ];

  // ── Tipos de problema ────────────────────────────────────────────────────
  static const List<ProblemType> problemTypes = [
    ProblemType(id: 'llanta', label: 'Llanta pinchada', icon: FontAwesomeIcons.carBurst),
    ProblemType(id: 'bateria', label: 'Batería descargada', icon: FontAwesomeIcons.carBattery),
    ProblemType(id: 'motor', label: 'Falla de motor', icon: FontAwesomeIcons.gear),
    ProblemType(id: 'combustible', label: 'Sin combustible', icon: FontAwesomeIcons.gasPump),
    ProblemType(id: 'frenos', label: 'Problema de frenos', icon: FontAwesomeIcons.circleExclamation),
    ProblemType(id: 'otro', label: 'Otro problema', icon: FontAwesomeIcons.wrench),
  ];

  // ── Tipos de vehículo ────────────────────────────────────────────────────
  static const List<String> vehicleTypes = ['auto', 'moto', 'camion', 'furgoneta'];
}

class MechanicSpecialty {
  final String id;
  final String name;
  final IconData icon;
  final String description;
  const MechanicSpecialty({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
  });
}

class ProblemType {
  final String id;
  final String label;
  final IconData icon;
  const ProblemType({required this.id, required this.label, required this.icon});
}
