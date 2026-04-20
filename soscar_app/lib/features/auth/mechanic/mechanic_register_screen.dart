import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/api_service.dart';
import 'identity_verification_widget.dart';

class MechanicRegisterScreen extends StatefulWidget {
  const MechanicRegisterScreen({super.key});

  @override
  State<MechanicRegisterScreen> createState() => _MechanicRegisterScreenState();
}

class _MechanicRegisterScreenState extends State<MechanicRegisterScreen> {
  final _api = ApiService();
  int _step = 0;

  // Paso 1: datos básicos
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl  = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _ciCtrl    = TextEditingController();
  bool _obscure = true;

  // Paso 2: especialidades
  final Set<String> _selectedSpecialties = {};

  // Paso 3: experiencia
  final _bioCtrl  = TextEditingController();
  final _expCtrl  = TextEditingController();
  final _rateCtrl = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _phoneCtrl.dispose();
    _cityCtrl.dispose(); _passCtrl.dispose(); _ciCtrl.dispose();
    _bioCtrl.dispose(); _expCtrl.dispose(); _rateCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await _api.registerMechanic({
        'full_name':   _nameCtrl.text.trim(),
        'email':       _emailCtrl.text.trim(),
        'phone':       _phoneCtrl.text.trim(),
        'city':        _cityCtrl.text.trim(),
        'password':    _passCtrl.text,
        'ci_number':   _ciCtrl.text.trim(),
        'bio':         _bioCtrl.text.trim(),
        'experience_years': _expCtrl.text.trim(),
        'hourly_rate': _rateCtrl.text.trim(),
        'specialties': _selectedSpecialties.toList(),
      });
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text('¡Registro enviado!',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
            content: const Text(
              'Tu solicitud está en revisión. El equipo SOS Car verificará tus datos y recibirás confirmación pronto.',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.go(AppRoutes.mechanicLogin);
                },
                child: const Text('Entendido',
                    style: TextStyle(color: AppColors.greenPrimary,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Registro Mecánico'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            if (_step > 0) setState(() => _step--);
            else context.go(AppRoutes.mechanicLogin);
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_step + 1) / 4,
            backgroundColor: AppColors.darkSlate,
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppColors.greenMedium),
          ),
        ),
      ),
      body: [_step1(), _step2(), _step3(), _step4()][_step],
    );
  }

  // ── Paso 1: Datos personales ───────────────────────────────────────────────
  Widget _step1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepTitle('Paso 1 de 3', 'Datos personales'),
          const SizedBox(height: 20),
          _field(_nameCtrl, 'Nombre completo *', Icons.person_outline),
          _gap(),
          _field(_emailCtrl, 'Correo electrónico *', Icons.email_outlined,
              type: TextInputType.emailAddress),
          _gap(),
          _field(_phoneCtrl, 'Teléfono', Icons.phone_outlined,
              type: TextInputType.phone),
          _gap(),
          _field(_cityCtrl, 'Ciudad', Icons.location_city_outlined),
          _gap(),
          _field(_ciCtrl, 'Número de CI *', Icons.badge_outlined),
          _gap(),
          TextField(
            controller: _passCtrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Contraseña *',
              prefixIcon: const Icon(Icons.lock_outlined,
                  color: AppColors.greenPrimary),
              suffixIcon: IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                    color: AppColors.midGray),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty ||
                  _passCtrl.text.isEmpty || _ciCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Completa los campos obligatorios (*)'),
                      backgroundColor: AppColors.warning),
                );
                return;
              }
              setState(() => _step = 1);
            },
            child: const Text('Continuar →'),
          ),
        ],
      ),
    );
  }

  // ── Paso 2: Especialidades ────────────────────────────────────────────────
  Widget _step2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepTitle('Paso 2 de 3', 'Mis especialidades'),
          const SizedBox(height: 6),
          Text('Selecciona al menos una.',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.darkGray)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: AppConstants.specialties.map((sp) {
              final selected = _selectedSpecialties.contains(sp.id);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) _selectedSpecialties.remove(sp.id);
                    else _selectedSpecialties.add(sp.id);
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.greenPrimary : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.greenPrimary : AppColors.lightGray,
                      width: 1.5,
                    ),
                    boxShadow: selected
                        ? [BoxShadow(
                            color: AppColors.greenPrimary.withOpacity(0.25),
                            blurRadius: 8, offset: const Offset(0, 3))]
                        : [],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(sp.icon, size: 20, color: selected ? AppColors.white : AppColors.greenPrimary),
                      const SizedBox(width: 8),
                      Text(
                        sp.name,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected ? AppColors.white : AppColors.darkGray,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _selectedSpecialties.isEmpty
                ? null
                : () => setState(() => _step = 2),
            child: const Text('Continuar →'),
          ),
        ],
      ),
    );
  }

  // ── Paso 3: Experiencia y confirmación ────────────────────────────────────
  Widget _step3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepTitle('Paso 3 de 3', 'Experiencia'),
          const SizedBox(height: 20),
          _field(_expCtrl, 'Años de experiencia', Icons.work_history_outlined,
              type: TextInputType.number),
          _gap(),
          _field(_rateCtrl, 'Tarifa por hora (Bs)', Icons.attach_money_rounded,
              type: TextInputType.number),
          _gap(),
          TextField(
            controller: _bioCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Descripción / bio',
              prefixIcon: Icon(Icons.description_outlined,
                  color: AppColors.greenPrimary),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.greenSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.greenLight),
            ),
            child: Text(
              'Deberás presentar fotos de tu CI y foto de rostro durante la verificación. El equipo SOS Car revisará tu solicitud en 24–48 horas.',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                  color: AppColors.greenDark, height: 1.5),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => setState(() => _step = 3),
            child: const Text('Continuar a Verificación →'),
          ),
        ],
      ),
    );
  }

  // ── Paso 4: Verificación de Identidad (ML Kit) ────────────────────────────
  Widget _step4() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IdentityVerificationWidget(onVerificationSuccess: _submit),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.greenPrimary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stepTitle(String step, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.greenSurface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(step, style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 12,
              color: AppColors.greenPrimary, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 22, fontWeight: FontWeight.w700,
            color: AppColors.charcoal)),
      ],
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.greenPrimary),
      ),
    );
  }

  Widget _gap() => const SizedBox(height: 14);
}
