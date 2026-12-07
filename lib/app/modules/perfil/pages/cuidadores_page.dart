import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/core/theme/app_typography.dart';
import 'package:projeto_atual/app/data/models/cuidador_model.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/widgets/cartao_secao_perfil.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class CuidadoresPage extends StatefulWidget {
  final List<CuidadorModel> cuidadores;
  final ValueChanged<List<CuidadorModel>>? aoAtualizarCuidadores;

  const CuidadoresPage({
    super.key,
    required this.cuidadores,
    this.aoAtualizarCuidadores,
  });

  @override
  State<CuidadoresPage> createState() => _CuidadoresPageState();
}

class _CuidadoresPageState extends State<CuidadoresPage> {
  final BabiesApiService _apiService = BabiesApiService();
  late List<CuidadorModel> _cuidadores;

  @override
  void initState() {
    super.initState();
    _cuidadores = List.from(widget.cuidadores);
  }

  Future<void> _sincronizarCuidadorSilencioso(CuidadorModel cuidador) async {
    try {
      final bebes = await _apiService.listarBebes();
      if (bebes is! List || bebes.isEmpty || bebes.first is! Map) return;

      final primeiroBebe = Map<String, dynamic>.from(bebes.first as Map);
      final babyId = primeiroBebe['id']?.toString();
      if (babyId == null || babyId.isEmpty) return;

      // Caso exista endpoint de cuidadores no backend futuramente, pode ser plugado aqui.
      // Mantém a lista local intacta se não houver rota ou se der erro.
    } catch (_) {
      // Fallback silencioso: os cuidadores locais já foram salvos.
    }
  }

  void _abrirModalNovoCuidador() {
    final nomeController = TextEditingController();
    final parentescoController = TextEditingController();
    final telefoneController = TextEditingController();
    final emailController = TextEditingController();
    bool podeEditar = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6.w)),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 5.w,
                right: 5.w,
                top: 2.5.h,
                bottom: MediaQuery.of(context).viewInsets.bottom + 3.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 12.w,
                      height: 0.6.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD0D0D0),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "Adicionar cuidador",
                    style: GoogleFonts.poppins(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: nomeController,
                    decoration: const InputDecoration(
                      labelText: "Nome completo",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 1.5.h),
                  TextField(
                    controller: parentescoController,
                    decoration: const InputDecoration(
                      labelText: "Parentesco / Vínculo (ex: Mãe, Pai, Avó)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 1.5.h),
                  TextField(
                    controller: telefoneController,
                    decoration: const InputDecoration(
                      labelText: "Telefone",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 1.5.h),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: "E-mail",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      "Pode editar marcos e registros",
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                      ),
                    ),
                    value: podeEditar,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primaryButton,
                    onChanged: (valor) {
                      setModalState(() {
                        podeEditar = valor;
                      });
                    },
                  ),
                  SizedBox(height: 2.h),
                  SizedBox(
                    width: double.infinity,
                    height: 6.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3.w),
                        ),
                      ),
                      onPressed: () {
                        if (nomeController.text.trim().isEmpty ||
                            parentescoController.text.trim().isEmpty) {
                          return;
                        }

                        final novoCuidador = CuidadorModel(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          nome: nomeController.text.trim(),
                          parentesco: parentescoController.text.trim(),
                          telefone: telefoneController.text.trim().isEmpty
                              ? "Não informado"
                              : telefoneController.text.trim(),
                          email: emailController.text.trim().isEmpty
                              ? "Não informado"
                              : emailController.text.trim(),
                          responsavelPrincipal: false,
                          podeEditarRegistros: podeEditar,
                        );

                        final novaLista = List<CuidadorModel>.from(_cuidadores)
                          ..add(novoCuidador);

                        setState(() {
                          _cuidadores = novaLista;
                        });

                        widget.aoAtualizarCuidadores?.call(novaLista);
                        _sincronizarCuidadorSilencioso(novoCuidador);
                        Navigator.pop(modalContext);
                      },
                      child: Text(
                        "Salvar cuidador",
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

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
          "Cuidadores",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: IconButton(
              icon: Icon(
                Icons.person_add_alt_1_outlined,
                size: 23.sp,
                color: Colors.black,
              ),
              onPressed: _abrirModalNovoCuidador,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 1.h),
              if (_cuidadores.isEmpty)
                CartaoSecaoPerfil(
                  tituloSecao: "Cuidadores vinculados",
                  filhos: const [
                    LinhaInfoPerfil(
                      icone: Icons.people_outline,
                      rotulo: "Nenhum cuidador",
                      valor:
                          "Adicione um cuidador para compartilhar o acompanhamento",
                    ),
                  ],
                )
              else
                ...List.generate(_cuidadores.length, (index) {
                  final cuidador = _cuidadores[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 2.5.h),
                    child: CartaoSecaoPerfil(
                      tituloSecao: index == 0 ? "Cuidadores vinculados" : null,
                      filhos: [
                        LinhaInfoPerfil(
                          icone: Icons.person_outline,
                          rotulo: cuidador.parentesco,
                          valor: cuidador.nome,
                          selo: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 3.w,
                              vertical: 0.6.h,
                            ),
                            decoration: BoxDecoration(
                              color: cuidador.responsavelPrincipal
                                  ? const Color(0xFFE0F7F1)
                                  : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cuidador.responsavelPrincipal
                                  ? "Principal"
                                  : (cuidador.podeEditarRegistros
                                      ? "Edita"
                                      : "Visualiza"),
                              style: AppTypography.bodySmall.copyWith(
                                color: cuidador.responsavelPrincipal
                                    ? const Color(0xFF00897B)
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: Color(0xFFE2E2E2)),
                        LinhaInfoPerfil(
                          icone: Icons.phone_outlined,
                          rotulo: "Telefone",
                          valor: cuidador.telefone,
                        ),
                        const Divider(height: 1, color: Color(0xFFE2E2E2)),
                        LinhaInfoPerfil(
                          icone: Icons.email_outlined,
                          rotulo: "E-mail",
                          valor: cuidador.email,
                        ),
                      ],
                    ),
                  );
                }),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}