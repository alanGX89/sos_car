import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../tracking/tracking_provider.dart';

class MechanicHomeScreen extends StatefulWidget {
  const MechanicHomeScreen({super.key});

  @override
  State<MechanicHomeScreen> createState() => _MechanicHomeScreenState();
}

class _MechanicHomeScreenState extends State<MechanicHomeScreen> {
  int _navIndex = 0;
  bool _isAvailable = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final mechanic = auth.currentMechanic;

    // Mecánico no verificado — mostrar pantalla de espera
    if (mechanic != null && mechanic.verificationStatus == 'pending') {
      return _PendingVerificationScreen(mechanic: mechanic, auth: auth);
    }

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: IndexedStack(
        index: _navIndex,
        children: [
          _DashboardTab(
            mechanic: mechanic,
            isAvailable: _isAvailable,
            onAvailabilityChanged: (v) {
              setState(() => _isAvailable = v);
              if (v) context.read<TrackingProvider>().reportCurrentLocation();
            },
          ),
          const _RequestsTab(),
          _ProfileTab(mechanic: mechanic, auth: auth),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Panel',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build_outlined),
            activeIcon: Icon(Icons.build_rounded),
            label: 'Trabajos',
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

// ── Pantalla de verificación pendiente ────────────────────────────────────────
class _PendingVerificationScreen extends StatelessWidget {
  final AuthMechanic mechanic;
  final AuthProvider auth;
  const _PendingVerificationScreen({required this.mechanic, required this.auth});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110, height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                  ),
                  child: const Center(
                    child: Text('⏳', style: TextStyle(fontSize: 56)),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Verificación en proceso',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 22,
                      fontWeight: FontWeight.w700, color: AppColors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Hola ${mechanic.firstName}, tu solicitud está siendo revisada por el equipo SOS Car. Recibirás acceso en 24-48 horas.',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                      color: AppColors.white.withOpacity(0.7), height: 1.6),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                OutlinedButton(
                  onPressed: () async {
                    await auth.logout();
                    if (context.mounted) context.go(AppRoutes.roleSelection);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.white,
                    side: const BorderSide(color: AppColors.white),
                  ),
                  child: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Tab Dashboard ─────────────────────────────────────────────────────────────
class _DashboardTab extends StatelessWidget {
  final AuthMechanic? mechanic;
  final bool isAvailable;
  final ValueChanged<bool> onAvailabilityChanged;

  const _DashboardTab({
    required this.mechanic,
    required this.isAvailable,
    required this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: AppColors.charcoal,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: AppColors.white),
              onPressed: () {},
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.charcoal, AppColors.darkSlate],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('🔧', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          const Text('SOS Car',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 18, fontWeight: FontWeight.w800,
                                  color: AppColors.white)),
                          const Spacer(),
                          // Badge "Mecánico Pro"
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.greenPrimary.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: AppColors.greenMedium.withOpacity(0.5)),
                            ),
                            child: Text(
                              'Mecánico Pro',
                              style: TextStyle(fontFamily: 'Poppins',
                                  fontSize: 11, color: AppColors.greenLight,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Hola, ${mechanic?.firstName ?? 'Mecánico'} 🔧',
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 22, fontWeight: FontWeight.w700,
                            color: AppColors.white),
                      ),
                      Text(
                        'Listo para atender emergencias',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                            color: AppColors.greenLight.withOpacity(0.85)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              color: AppColors.charcoal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: _AvailabilityToggle(
                isAvailable: isAvailable,
                onChanged: onAvailabilityChanged,
              ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Stats
              _StatsRow(mechanic: mechanic),
              const SizedBox(height: 20),

              // Mis especialidades
              _SectionTitle('Mis especialidades'),
              const SizedBox(height: 12),
              _SpecialtiesSection(),
              const SizedBox(height: 20),

              // Trabajos recientes
              _SectionTitle('Solicitudes recientes'),
              const SizedBox(height: 12),
              _EmptyJobsCard(),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }
}

class _AvailabilityToggle extends StatelessWidget {
  final bool isAvailable;
  final ValueChanged<bool> onChanged;
  const _AvailabilityToggle({required this.isAvailable, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 10, height: 10,
            decoration: BoxDecoration(
              color: isAvailable ? AppColors.greenMedium : AppColors.midGray,
              shape: BoxShape.circle,
              boxShadow: isAvailable
                  ? [BoxShadow(color: AppColors.greenMedium.withOpacity(0.6),
                      blurRadius: 6)]
                  : [],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            isAvailable ? 'Disponible para trabajos' : 'No disponible ahora',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                color: AppColors.white.withOpacity(0.9), fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Switch.adaptive(
            value: isAvailable,
            onChanged: onChanged,
            activeThumbColor: AppColors.greenMedium,
            activeTrackColor: AppColors.greenPrimary.withOpacity(0.4),
            inactiveThumbColor: AppColors.midGray,
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AuthMechanic? mechanic;
  const _StatsRow({this.mechanic});

  @override
  Widget build(BuildContext context) {
    final stats = [
      {'label': 'Trabajos', 'value': '${mechanic?.jobsCompleted ?? 0}',
          'icon': Icons.build_rounded, 'color': AppColors.greenPrimary},
      {'label': 'Calificación', 'value': mechanic?.rating != null && mechanic!.rating > 0
          ? mechanic!.rating.toStringAsFixed(1) : '—',
          'icon': Icons.star_rounded, 'color': const Color(0xFFF57F17)},
      {'label': 'Ingresos', 'value': 'Bs 0',
          'icon': Icons.attach_money_rounded, 'color': AppColors.darkSlate},
    ];

    return Row(
      children: stats.asMap().entries.map((entry) {
        final i = entry.key;
        final s = entry.value;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < stats.length - 1 ? 10 : 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: (s['color'] as Color).withOpacity(0.08),
                  blurRadius: 8, offset: const Offset(0, 3)),
              ],
            ),
            child: Column(
              children: [
                Icon(s['icon'] as IconData, color: s['color'] as Color, size: 22),
                const SizedBox(height: 6),
                Text(s['value'] as String,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 16,
                        fontWeight: FontWeight.w700, color: AppColors.charcoal)),
                Text(s['label'] as String,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                        color: AppColors.darkGray)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SpecialtiesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: AppConstants.specialties.take(4).map((sp) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.greenSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.greenLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(sp.icon, size: 16, color: AppColors.greenDark),
              const SizedBox(width: 6),
              Text(sp.name,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                      fontWeight: FontWeight.w600, color: AppColors.greenDark)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _EmptyJobsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Text('📭', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          const Text('Sin solicitudes aún',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                  fontWeight: FontWeight.w600, color: AppColors.charcoal)),
          const SizedBox(height: 6),
          Text('Activa tu disponibilidad para recibir\nsolicitudes de clientes.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.darkGray, height: 1.4)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 16,
            fontWeight: FontWeight.w700, color: AppColors.charcoal));
  }
}

// ── Tab Trabajos ──────────────────────────────────────────────────────────────
class _RequestsTab extends StatelessWidget {
  const _RequestsTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Trabajos')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔧', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('Sin trabajos activos',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 20,
                    fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            const SizedBox(height: 8),
            Text('Activa tu disponibilidad para\nrecibir solicitudes.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                    color: AppColors.darkGray)),
          ],
        ),
      ),
    );
  }
}

// ── Tab Perfil ────────────────────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  final AuthMechanic? mechanic;
  final AuthProvider auth;
  const _ProfileTab({this.mechanic, required this.auth});

  @override
  Widget build(BuildContext context) {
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
            // Avatar con badge verificado
            Stack(
              children: [
                Container(
                  width: 90, height: 90,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.charcoal, AppColors.darkSlate],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      mechanic?.firstName.substring(0, 1).toUpperCase() ?? 'M',
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 36,
                          fontWeight: FontWeight.w700, color: AppColors.white),
                    ),
                  ),
                ),
                if (mechanic?.isVerified == true)
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                          color: AppColors.greenPrimary, shape: BoxShape.circle),
                      child: const Icon(Icons.verified_rounded,
                          color: AppColors.white, size: 16),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(mechanic?.fullName ?? 'Mecánico',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 20,
                    fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            Text(mechanic?.email ?? '',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                    color: AppColors.darkGray)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 18),
                const SizedBox(width: 4),
                Text(
                  mechanic?.rating != null && mechanic!.rating > 0
                      ? mechanic!.rating.toStringAsFixed(1)
                      : 'Sin calificaciones',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                      fontWeight: FontWeight.w600, color: AppColors.charcoal),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _ProfileOpt(icon: Icons.history_rounded, title: 'Historial de servicios', onTap: () {}),
            _ProfileOpt(icon: Icons.account_balance_wallet_outlined, title: 'Mis ingresos', onTap: () {}),
            _ProfileOpt(icon: Icons.star_outline_rounded, title: 'Mis calificaciones', onTap: () {}),
            _ProfileOpt(icon: Icons.settings_outlined, title: 'Configuración', onTap: () {}),
          ],
        ),
      ),
    );
  }
}

class _ProfileOpt extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _ProfileOpt({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.charcoal.withOpacity(0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.charcoal, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.charcoal)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: AppColors.midGray),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
