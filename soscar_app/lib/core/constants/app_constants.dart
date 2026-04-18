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
      icon: '🛞',
      description: 'Cambio y reparación de neumáticos',
    ),
    MechanicSpecialty(
      id: 'bateria',
      name: 'Batería',
      icon: '🔋',
      description: 'Arranque y reemplazo de batería',
    ),
    MechanicSpecialty(
      id: 'motor',
      name: 'Motor',
      icon: '⚙️',
      description: 'Diagnóstico y reparación de motor',
    ),
    MechanicSpecialty(
      id: 'frenos',
      name: 'Frenos',
      icon: '🛑',
      description: 'Pastillas, discos y sistema de frenos',
    ),
    MechanicSpecialty(
      id: 'carroceria',
      name: 'Carrocería',
      icon: '🚗',
      description: 'Golpes, pintura y chapa',
    ),
    MechanicSpecialty(
      id: 'diagnostico',
      name: 'Diagnóstico',
      icon: '🔍',
      description: 'Scanner electrónico OBD',
    ),
    MechanicSpecialty(
      id: 'remolque',
      name: 'Remolque',
      icon: '🚛',
      description: 'Servicio de grúa y remolque',
    ),
    MechanicSpecialty(
      id: 'combustible',
      name: 'Combustible',
      icon: '⛽',
      description: 'Abastecimiento de emergencia',
    ),
    MechanicSpecialty(
      id: 'electrico_automotriz',
      name: 'Eléctrico',
      icon: '⚡',
      description: 'Sistema eléctrico del vehículo',
    ),
  ];

  // ── Tipos de problema ────────────────────────────────────────────────────
  static const List<ProblemType> problemTypes = [
    ProblemType(id: 'llanta', label: 'Llanta pinchada', icon: '🛞'),
    ProblemType(id: 'bateria', label: 'Batería descargada', icon: '🔋'),
    ProblemType(id: 'motor', label: 'Falla de motor', icon: '⚙️'),
    ProblemType(id: 'combustible', label: 'Sin combustible', icon: '⛽'),
    ProblemType(id: 'frenos', label: 'Problema de frenos', icon: '🛑'),
    ProblemType(id: 'otro', label: 'Otro problema', icon: '🔧'),
  ];

  // ── Tipos de vehículo ────────────────────────────────────────────────────
  static const List<String> vehicleTypes = ['auto', 'moto', 'camion', 'furgoneta'];
}

class MechanicSpecialty {
  final String id;
  final String name;
  final String icon;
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
  final String icon;
  const ProblemType({required this.id, required this.label, required this.icon});
}
