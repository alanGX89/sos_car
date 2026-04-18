import 'package:flutter/material.dart';

/// Paleta de colores SOS Car
/// Inspirada en el logo: verde oscuro + negro carbón + blanco
class AppColors {
  AppColors._();

  // ── Verdes primarios (engranaje y texto del logo) ──────────────────────────
  static const Color greenDark    = Color(0xFF1B5E20); // verde muy oscuro
  static const Color greenPrimary = Color(0xFF2E7D32); // verde principal
  static const Color greenMedium  = Color(0xFF43A047); // verde medio
  static const Color greenLight   = Color(0xFF81C784); // verde claro
  static const Color greenSurface = Color(0xFFE8F5E9); // fondo suave verde

  // ── Oscuros / Carbón (ruedas, mecánica) ───────────────────────────────────
  static const Color charcoal   = Color(0xFF1C1C1E); // casi negro
  static const Color darkSlate  = Color(0xFF263238); // gris azulado oscuro
  static const Color darkGray   = Color(0xFF37474F); // gris oscuro

  // ── Neutros ───────────────────────────────────────────────────────────────
  static const Color white      = Color(0xFFFFFFFF);
  static const Color offWhite   = Color(0xFFF5F5F5);
  static const Color lightGray  = Color(0xFFECEFF1);
  static const Color midGray    = Color(0xFF90A4AE);

  // ── Semánticos ────────────────────────────────────────────────────────────
  static const Color success  = Color(0xFF2E7D32);
  static const Color warning  = Color(0xFFFF8F00);  // naranja ámbar
  static const Color error    = Color(0xFFC62828);
  static const Color emergency = Color(0xFFD32F2F); // rojo SOS

  // ── Gradientes ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [greenDark, greenMedium],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [charcoal, darkSlate],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [greenDark, Color(0xFF1E7D32)],
  );

  static const LinearGradient emergencyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC62828), Color(0xFFD50000)],
  );
}
