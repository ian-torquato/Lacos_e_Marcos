import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class PrivacidadePage extends StatefulWidget {
  const PrivacidadePage({super.key});

  @override
  State<PrivacidadePage> createState() => _PrivacidadePageState();
}

class _PrivacidadePageState extends State<PrivacidadePage> {
  bool _cuidadoresEditam = true;
  bool _compartilharHistoricoMedico = true;
  bool _autenticacaoBiometrica = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: 10.h,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Privacidade",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.w),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.3.w),
          ),
          child: Column(
            children: [
              _buildSwitch(
                title: "Permitir edição por cuidadores",
                subtitle: "Cuidadores convidados podem registrar marcos e vacinas",
                value: _cuidadoresEditam,
                onChanged: (v) => setState(() => _cuidadoresEditam = v),
              ),
              const Divider(height: 1, color: Color(0xFFE2E2E2)),
              _buildSwitch(
                title: "Compartilhar histórico de saúde",
                subtitle: "Exibir alergias e medicamentos para todos os cuidadores",
                value: _compartilharHistoricoMedico,
                onChanged: (v) =>
                    setState(() => _compartilharHistoricoMedico = v),
              ),
              const Divider(height: 1, color: Color(0xFFE2E2E2)),
              _buildSwitch(
                title: "Bloqueio por biometria",
                subtitle: "Exigir digital ou reconhecimento facial ao abrir",
                value: _autenticacaoBiometrica,
                onChanged: (v) => setState(() => _autenticacaoBiometrica = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.6.h),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14.5.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12.5.sp,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: Transform.scale(
        scale: 0.85,
        child: Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.primaryButton,
          onChanged: onChanged,
        ),
      ),
    );
  }
}