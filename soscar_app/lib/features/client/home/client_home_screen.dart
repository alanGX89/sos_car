import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/providers/auth_provider.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final name = auth.currentUser?.firstName ?? 'Cliente';

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: IndexedStack(
        index: _navIndex,
        children: [
          _HomeTab(firstName: name),
          const _SearchTab(),
          const _ProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search_rounded),
            label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

// ── TAB INICIO ────────────────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  final String firstName;
  const _HomeTab({required this.firstName});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // App Bar con gradiente verde
        SliverAppBar(
          expandedHeight: 200,
          floating: false,
          pinned: true,
          backgroundColor: AppColors.greenDark,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: AppColors.white),
              onPressed: () {},
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(gradient: AppColors.headerGradient),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo text
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Text('🚗', style: TextStyle(fontSize: 18)),
                                SizedBox(width: 6),
                                Text(
                                  'SOS Car',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.white,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Hola, $firstName 👋',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                      Text(
                        '¿Necesitas auxilio para tu vehículo?',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppColors.greenLight.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Buscador fijo abajo del header
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              color: AppColors.greenDark,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.white.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: AppColors.white.withOpacity(0.7), size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Buscar mecánico...',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: AppColors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Botón SOS de emergencia
              _SosEmergencyButton(),
              const SizedBox(height: 20),

              // Sección servicios
              _SectionHeader(title: 'Servicios de auxilio', onSeeAll: () {}),
              const SizedBox(height: 12),
              _ServicesGrid(),
              const SizedBox(height: 20),

              // Mecánicos destacados
              _SectionHeader(title: 'Mecánicos disponibles', onSeeAll: () {}),
              const SizedBox(height: 12),
              _MechanicCards(),
              const SizedBox(height: 20),

              // Cómo funciona
              _HowItWorks(),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }
}

// ── Botón SOS ─────────────────────────────────────────────────────────────────
class _SosEmergencyButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: navegar al flujo de solicitud de emergencia
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFC62828), Color(0xFFD50000)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.emergency.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('🆘', style: TextStyle(fontSize: 32)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '¡Pedir Auxilio Ya!',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                  Text(
                    'Un mecánico llegará hasta tu ubicación',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: AppColors.white, size: 18),
          ],
        ),
      ),
    );
  }
}

// ── Grid de servicios ─────────────────────────────────────────────────────────
class _ServicesGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      {'id': 'llantas',    'name': 'Llantas',    'icon': FontAwesomeIcons.carBurst,  'color': const Color(0xFF1565C0)},
      {'id': 'bateria',    'name': 'Batería',     'icon': FontAwesomeIcons.carBattery,  'color': const Color(0xFFF57F17)},
      {'id': 'motor',      'name': 'Motor',       'icon': FontAwesomeIcons.gear,  'color': AppColors.greenDark},
      {'id': 'frenos',     'name': 'Frenos',      'icon': FontAwesomeIcons.circleExclamation,  'color': const Color(0xFFC62828)},
      {'id': 'remolque',   'name': 'Remolque',    'icon': FontAwesomeIcons.truckFront,  'color': AppColors.darkSlate},
      {'id': 'diagnostico','name': 'Diagnóstico', 'icon': FontAwesomeIcons.magnifyingGlassChart,  'color': AppColors.greenMedium},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final svc = items[i];
        final color = svc['color'] as Color;
        return GestureDetector(
          onTap: () {},
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(svc['icon'] as IconData, size: 24, color: color),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  svc['name'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Mecánicos mock ────────────────────────────────────────────────────────────
class _MechanicCards extends StatelessWidget {
  final List<Map<String, dynamic>> _mechanics = const [
    {'name': 'Carlos Rojas',   'specialty': 'Motor · Frenos',   'city': 'Santa Cruz', 'rating': 4.9, 'jobs': 142, 'icon': FontAwesomeIcons.gear, 'available': true},
    {'name': 'Pedro Mamani',   'specialty': 'Llantas · Batería', 'city': 'La Paz',    'rating': 4.8, 'jobs': 98,  'icon': FontAwesomeIcons.carBurst, 'available': true},
    {'name': 'Raúl Torrez',    'specialty': 'Diagnóstico',       'city': 'Cochabamba', 'rating': 4.7, 'jobs': 67,  'icon': FontAwesomeIcons.magnifyingGlassChart, 'available': false},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _mechanics.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final m = _mechanics[i];
          final isAvailable = m['available'] as bool;
          return Container(
            width: 165,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.greenPrimary.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.greenSurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Icon(m['icon'] as IconData,
                            size: 20, color: AppColors.greenPrimary),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? AppColors.greenSurface
                            : AppColors.lightGray,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isAvailable ? 'Disponible' : 'Ocupado',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: isAvailable ? AppColors.greenPrimary : AppColors.midGray,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  m['name'] as String,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
                Text(
                  m['specialty'] as String,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.darkGray,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Color(0xFFFFC107), size: 14),
                    const SizedBox(width: 3),
                    Text(
                      '${m['rating']}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${m['jobs']} trabajos',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: AppColors.midGray,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Cómo funciona ─────────────────────────────────────────────────────────────
class _HowItWorks extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenPrimary.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¿Cómo funciona SOS Car?',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 16),
          _HowStep(step: '1', icon: FontAwesomeIcons.locationDot, title: 'Tu ubicación',
              subtitle: 'Compartimos tu GPS con el mecánico más cercano'),
          _HowStep(step: '2', icon: FontAwesomeIcons.wrench, title: 'Mecánico en camino',
              subtitle: 'Sigue el recorrido de tu mecánico en tiempo real'),
          _HowStep(step: '3', icon: FontAwesomeIcons.circleCheck, title: 'Servicio completado',
              subtitle: 'Pago acordado y califica al mecánico'),
        ],
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  final String step, title, subtitle;
  final IconData icon;
  const _HowStep({
    required this.step, required this.icon,
    required this.title, required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 14, color: AppColors.charcoal),
                    const SizedBox(width: 6),
                    Text(title,
                        style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 14,
                          fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                  ],
                ),
                Text(subtitle,
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 12,
                      color: AppColors.darkGray, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 16,
              fontWeight: FontWeight.w700, color: AppColors.charcoal)),
        TextButton(
          onPressed: onSeeAll,
          child: const Text('Ver todos',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.greenPrimary)),
        ),
      ],
    );
  }
}

// ── TAB BUSCAR ────────────────────────────────────────────────────────────────
class _SearchTab extends StatelessWidget {
  const _SearchTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar mecánico')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: AppColors.greenSurface,
                shape: BoxShape.circle,
              ),
              child: const Center(
                  child: Text('🔍', style: TextStyle(fontSize: 50))),
            ),
            const SizedBox(height: 16),
            const Text('Busca mecánicos',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 20,
                    fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            const SizedBox(height: 8),
            Text('Filtra por ciudad o especialidad',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                    color: AppColors.darkGray)),
          ],
        ),
      ),
    );
  }
}

// ── TAB PERFIL ────────────────────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) context.go(AppRoutes.roleSelection);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  user?.firstName.substring(0, 1).toUpperCase() ?? 'C',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 36,
                      fontWeight: FontWeight.w700, color: AppColors.white),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(user?.fullName ?? 'Cliente',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 20,
                    fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            Text(user?.email ?? '',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                    color: AppColors.darkGray)),
            const SizedBox(height: 32),
            _ProfileOption(icon: Icons.history_rounded, title: 'Mis solicitudes', subtitle: 'Historial de servicios', onTap: () {}),
            _ProfileOption(icon: Icons.star_outline_rounded, title: 'Mis calificaciones', subtitle: 'Valoraciones realizadas', onTap: () {}),
            _ProfileOption(icon: Icons.directions_car_outlined, title: 'Mis vehículos', subtitle: 'Autos registrados', onTap: () {}),
            _ProfileOption(icon: Icons.settings_outlined, title: 'Configuración', subtitle: 'Preferencias de cuenta', onTap: () {}),
          ],
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.icon, required this.title,
    required this.subtitle, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenPrimary.withOpacity(0.05),
            blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.greenSurface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.greenPrimary, size: 22),
        ),
        title: Text(title,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                fontWeight: FontWeight.w600, color: AppColors.charcoal)),
        subtitle: Text(subtitle,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                color: AppColors.darkGray)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: AppColors.midGray),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
