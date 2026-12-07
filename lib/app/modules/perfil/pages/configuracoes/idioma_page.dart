import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class IdiomaPage extends StatefulWidget {
  const IdiomaPage({super.key});

  @override
  State<IdiomaPage> createState() => _IdiomaPageState();
}

class _IdiomaPageState extends State<IdiomaPage> {
  String _idiomaSelecionado = 'Português (BR)';

 final _idiomas = [
    {'nome': 'Português (BR)', 'subtitulo': 'Idioma padrão do aplicativo'},
    {'nome': 'English (US)', 'subtitulo': 'Inglês (Estados Unidos)'},
    {'nome': 'Español', 'subtitulo': 'Espanhol'},
  ];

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
          "Idioma",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.w),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.3.w),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_idiomas.length, (index) {
              final item = _idiomas[index];
              final selecionado = _idiomaSelecionado == item['nome'];
              return Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 0.5.h,
                    ),
                    title: Text(
                      item['nome']!,
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Text(
                      item['subtitulo']!,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    trailing: selecionado
                        ? Icon(Icons.check_circle,
                            color: AppColors.primaryButton, size: 20.sp)
                        : Icon(Icons.radio_button_unchecked,
                            color: Colors.black26, size: 20.sp),
                    onTap: () {
                      setState(() => _idiomaSelecionado = item['nome']!);
                    },
                  ),
                  if (index < _idiomas.length - 1)
                    const Divider(height: 1, color: Color(0xFFE2E2E2)),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}