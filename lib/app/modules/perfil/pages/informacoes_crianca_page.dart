import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/core/theme/app_typography.dart';
import 'package:projeto_atual/app/data/models/perfil_crianca_model.dart';
import 'package:projeto_atual/app/widgets/cartao_secao_perfil.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class InformacoesCriancaPage extends StatelessWidget {
  final PerfilCriancaModel crianca;

  const InformacoesCriancaPage({
    super.key,
    required this.crianca,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: 10.h,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24.sp, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Informações da criança",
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
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 1.h),
              CartaoSecaoPerfil(
                tituloSecao: "Dados pessoais",
                filhos: [
                  LinhaInfoPerfil(
                    icone: Icons.badge_outlined,
                    rotulo: "Nome completo",
                    valor: crianca.nomeCompleto,
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E2E2)),
                  LinhaInfoPerfil(
                    icone: Icons.cake_outlined,
                    rotulo: "Data de nascimento",
                    valor: "${crianca.dataNascimento} (${crianca.idadeTexto})",
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E2E2)),
                  LinhaInfoPerfil(
                    icone: Icons.credit_card_outlined,
                    rotulo: "CPF",
                    valor: crianca.cpf,
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              CartaoSecaoPerfil(
                tituloSecao: "Plano de saúde",
                filhos: crianca.possuiPlanoSaude
                    ? [
                        LinhaInfoPerfil(
                          icone: Icons.local_hospital_outlined,
                          rotulo: "Operadora / Plano",
                          valor: crianca.nomePlanoSaude ?? "Não informado",
                        ),
                        const Divider(height: 1, color: Color(0xFFE2E2E2)),
                        LinhaInfoPerfil(
                          icone: Icons.numbers_outlined,
                          rotulo: "Número da carteirinha",
                          valor: crianca.numeroCarteirinha ?? "Não informado",
                        ),
                      ]
                    : [
                        const LinhaInfoPerfil(
                          icone: Icons.local_hospital_outlined,
                          rotulo: "Situação",
                          valor: "Não possui plano de saúde cadastrado",
                        ),
                      ],
              ),
              SizedBox(height: 3.h),
              CartaoSecaoPerfil(
                tituloSecao: "Cartão de vacinação",
                filhos: [
                  LinhaInfoPerfil(
                    icone: Icons.vaccines_outlined,
                    rotulo: "Status do cartão",
                    valor: crianca.cartaoVacinacaoAtualizado
                        ? "Atualizado"
                        : "Pendente",
                    selo: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 3.w,
                        vertical: 0.6.h,
                      ),
                      decoration: BoxDecoration(
                        color: crianca.cartaoVacinacaoAtualizado
                            ? const Color(0xFFE0F7F1)
                            : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        crianca.cartaoVacinacaoAtualizado ? "Em dia" : "Atenção",
                        style: AppTypography.bodySmall.copyWith(
                          color: crianca.cartaoVacinacaoAtualizado
                              ? const Color(0xFF00897B)
                              : Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E2E2)),
                  LinhaInfoPerfil(
                    icone: Icons.event_available_outlined,
                    rotulo: "Último registro",
                    valor: crianca.ultimaVacina,
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              CartaoSecaoPerfil(
                tituloSecao: "Histórico médico e observações",
                filhos: crianca.historicoMedico.isEmpty
                    ? [
                        const LinhaInfoPerfil(
                          icone: Icons.medical_information_outlined,
                          rotulo: "Registros",
                          valor: "Nenhum histórico médico registrado",
                        ),
                      ]
                    : List.generate(crianca.historicoMedico.length, (index) {
                        final item = crianca.historicoMedico[index];
                        return Column(
                          children: [
                            if (index > 0)
                              const Divider(height: 1, color: Color(0xFFE2E2E2)),
                            LinhaInfoPerfil(
                              icone: Icons.medical_information_outlined,
                              rotulo: "Registro ${index + 1}",
                              valor: item,
                            ),
                          ],
                        );
                      }),
              ),
              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }
}