import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/modules/perfil/pages/configuracoes/alterar_senha_page.dart';
import 'package:projeto_atual/app/modules/perfil/pages/configuracoes/central_ajuda_page.dart';
import 'package:projeto_atual/app/modules/perfil/pages/configuracoes/idioma_page.dart';
import 'package:projeto_atual/app/modules/perfil/pages/configuracoes/privacidade_page.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  final BabiesApiService _apiService = BabiesApiService();
  bool _lembretesVacina = true;
  bool _backupAutomatico = false;

  Future<void> _sincronizarPreferenciaSilenciosa() async {
    try {
      await _apiService.listarBebes();
      // Caso exista endpoint de preferências no backend futuramente, pode ser plugado aqui.
      // Mantém o estado local intacto se não houver rota ou se der erro.
    } catch (_) {
      // Fallback silencioso: as preferências locais continuam funcionando normalmente.
    }
  }

  void _alternarLembretesVacina(bool value) {
    setState(() => _lembretesVacina = value);
    _sincronizarPreferenciaSilenciosa();
  }

  void _alternarBackupAutomatico(bool value) {
    setState(() => _backupAutomatico = value);
    _sincronizarPreferenciaSilenciosa();
  }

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
          "Configurações",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.h),
            _buildSectionTitle("Preferências gerais"),
            SizedBox(height: 1.h),
            _buildCard([
              _buildSwitchTile(
                icon: Icons.vaccines_outlined,
                title: "Lembretes de vacinas e consultas",
                subtitle: "Alertas antecipados no calendário",
                value: _lembretesVacina,
                onChanged: _alternarLembretesVacina,
              ),
              const Divider(height: 1, color: Color(0xFFE2E2E2)),
              _buildSwitchTile(
                icon: Icons.cloud_upload_outlined,
                title: "Backup automático",
                subtitle: "Salvar registros e marcos na nuvem",
                value: _backupAutomatico,
                onChanged: _alternarBackupAutomatico,
              ),
              const Divider(height: 1, color: Color(0xFFE2E2E2)),
              _buildNavigationTile(
                icon: Icons.language_outlined,
                title: "Idioma",
                trailingText: "Português (BR)",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IdiomaPage()),
                ),
              ),
            ]),
            SizedBox(height: 3.h),
            _buildSectionTitle("Conta e privacidade"),
            SizedBox(height: 1.h),
            _buildCard([
              _buildNavigationTile(
                icon: Icons.lock_outline,
                title: "Alterar senha",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AlterarSenhaPage()),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E2E2)),
              _buildNavigationTile(
                icon: Icons.shield_outlined,
                title: "Privacidade e compartilhamento",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrivacidadePage()),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E2E2)),
              _buildNavigationTile(
                icon: Icons.help_outline,
                title: "Central de ajuda",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CentralAjudaPage()),
                ),
              ),
            ]),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 1.w),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.w),
        border: Border.all(
          color: const Color(0xFFE2E2E2),
          width: 0.3.w,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
      leading: Icon(icon, color: Colors.black87, size: 20.sp),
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

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    String? trailingText,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.4.h),
      leading: Icon(icon, color: Colors.black87, size: 20.sp),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14.5.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(width: 1.5.w),
          ],
          Icon(
            Icons.chevron_right,
            color: Colors.black45,
            size: 18.sp,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}