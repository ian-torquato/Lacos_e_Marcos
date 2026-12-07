import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/models/perfil_crianca_model.dart';
import 'package:projeto_atual/app/data/providers/perfil_crianca_data.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/routes/routes_names.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class NomeDaPagina extends StatefulWidget {
  final String? babyId;

  const NomeDaPagina({super.key, this.babyId});

  @override
  State<NomeDaPagina> createState() => _NomeDaPaginaState();
}

class _NomeDaPaginaState extends State<NomeDaPagina> {
  final BabiesApiService _apiService = BabiesApiService();
  late PerfilCriancaModel _criancaAtual;

  @override
  void initState() {
    super.initState();
    _criancaAtual = PerfilCriancaData.criancaAtual;
    _carregarDadosDaApi();
  }

  Future<void> _carregarDadosDaApi() async {
    try {
      Map<String, dynamic>? jsonBebe;

      if (widget.babyId != null && widget.babyId!.isNotEmpty) {
        final resposta = await _apiService.buscarBebePorId(widget.babyId!);
        if (resposta is Map<String, dynamic>) {
          jsonBebe = resposta;
        }
      } else {
        final lista = await _apiService.listarBebes();
        if (lista is List && lista.isNotEmpty && lista.first is Map) {
          jsonBebe = Map<String, dynamic>.from(lista.first as Map);
        }
      }

      if (!mounted || jsonBebe == null) return;

      setState(() {
        _criancaAtual = PerfilCriancaModel.fromApiJson(
          jsonBebe!,
          fallback: _criancaAtual,
        );
      });
    } catch (_) {
      // Mantém os dados locais intactos se a API falhar ou estiver offline.
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: 10.h,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: IconButton(
              icon: Icon(Icons.notifications_outlined, size: 24.sp),
              onPressed: () {
                Navigator.pushNamed(context, RoutesName.selectProfile);
              },
            ),
          ),
        ],
        title: Text(
          "Título",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _criancaAtual.nomeCompleto,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}