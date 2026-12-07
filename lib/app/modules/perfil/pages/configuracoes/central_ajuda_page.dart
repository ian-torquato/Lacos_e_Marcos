import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class CentralAjudaPage extends StatelessWidget {
  const CentralAjudaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        'pergunta': 'Como adicionar outro cuidador ao perfil?',
        'resposta':
            'Acesse Perfil da criança > Cuidadores e toque no botão para convidar um responsável por e-mail ou código.'
      },
      {
        'pergunta': 'Como registrar um novo marco de desenvolvimento?',
        'resposta':
            'Na aba Marcos, selecione a faixa etária correspondente e marque os marcos alcançados ou adicione uma foto e data.'
      },
      {
        'pergunta': 'Posso cadastrar mais de uma criança?',
        'resposta':
            'Sim. e ai rapaziada vamo colocar essa funcao quando'
      },
    ];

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
          "Central de ajuda",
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Perguntas frequentes",
              style: GoogleFonts.poppins(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 1.5.h),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5.w),
                border: Border.all(
                  color: const Color(0xFFE2E2E2),
                  width: 0.3.w,
                ),
              ),
              child: Column(
                children: List.generate(faqs.length, (index) {
                  final item = faqs[index];
                  return Column(
                    children: [
                      ExpansionTile(
                        tilePadding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 0.4.h,
                        ),
                        title: Text(
                          item['pergunta']!,
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 2.h),
                            child: Text(
                              item['resposta']!,
                              style: GoogleFonts.poppins(
                                fontSize: 13.sp,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (index < faqs.length - 1)
                        const Divider(height: 1, color: Color(0xFFE2E2E2)),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}