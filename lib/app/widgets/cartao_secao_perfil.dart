import 'package:flutter/material.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/core/theme/app_typography.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class CartaoSecaoPerfil extends StatelessWidget {
  final String? tituloSecao;
  final List<Widget> filhos;

  const CartaoSecaoPerfil({
    super.key,
    this.tituloSecao,
    required this.filhos,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tituloSecao != null) ...[
          Padding(
            padding: EdgeInsets.only(left: 2.w, bottom: 1.h),
            child: Text(
              tituloSecao!,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: 15.sp,
              ),
            ),
          ),
        ],
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.w),
            border: Border.all(
              color: const Color(0xFFE2E2E2),
              width: 0.3.w,
            ),
          ),
          child: Column(
            children: filhos,
          ),
        ),
      ],
    );
  }
}

class LinhaInfoPerfil extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final String valor;
  final Widget? selo;

  const LinhaInfoPerfil({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.valor,
    this.selo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icone,
            color: Colors.black87,
            size: 20.sp,
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rotulo,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 13.sp,
                  ),
                ),
                SizedBox(height: 0.4.h),
                Text(
                  valor,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 15.sp,
                  ),
                ),
              ],
            ),
          ),
          ?selo,
        ],
      ),
    );
  }
}