import 'package:flutter/material.dart';
import 'package:flutter_rounded_date_picker/flutter_rounded_date_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/widgets/comment_text_field.dart';
import 'package:projeto_atual/app/widgets/proximos_marcos_card.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class MarcoRegisterPage extends StatefulWidget {
  final String? babyId;
  final int? milestoneId;
  final String titulo;
  final String faixaEtaria;

  const MarcoRegisterPage({
    super.key,
    this.babyId,
    this.milestoneId,
    this.titulo = 'Sentar sem apoio',
    this.faixaEtaria = 'Entre 6 e 7 meses',
  });

  @override
  State<MarcoRegisterPage> createState() => _MarcoRegisterPageState();
}

class _MarcoRegisterPageState extends State<MarcoRegisterPage> {
  final BabiesApiService _apiService = BabiesApiService();
  late final TextEditingController date;
  late final TextEditingController _observacoesController;
  late DateTime newDateTime;
  String formattedDate = '';
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    date = TextEditingController();
    _observacoesController = TextEditingController();
    newDateTime = DateTime.now();
    formattedDate = DateFormat("dd/MM/yyyy", "pt_BR").format(newDateTime);
    date.text = formattedDate;
  }

  @override
  void dispose() {
    date.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  void dateTime() async {
    FocusScope.of(context).unfocus();
    final selectedDate = await showRoundedDatePicker(
      context: context,
      initialDate: newDateTime,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
      locale: const Locale('pt', 'BR'),
      theme: ThemeData(primarySwatch: Colors.cyan),
      height: 30.h,
      borderRadius: 26.sp,
    );

    if (selectedDate != null) {
      setState(() {
        newDateTime = selectedDate;
        formattedDate = DateFormat("dd/MM/yyyy", "pt_BR").format(newDateTime);
        date.text = formattedDate;
      });
    }
  }

  Future<void> _salvarRegistro() async {
    if (_salvando) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _salvando = true;
    });

    final achievedOnIso = DateFormat("yyyy-MM-dd").format(newDateTime);
    final notas = _observacoesController.text.trim();

    final payload = <String, dynamic>{
      if (widget.milestoneId != null) 'milestone_id': widget.milestoneId,
      'status': 'concluido',
      'achieved_on': achievedOnIso,
      'notes': notas.isEmpty ? null : notas,
    };

    bool enviouParaApi = false;

    try {
      String? idAlvo = widget.babyId;

      if (idAlvo == null || idAlvo.isEmpty) {
        final bebes = await _apiService.listarBebes();
        if (bebes is List && bebes.isNotEmpty && bebes.first is Map) {
          final primeiroBebe = Map<String, dynamic>.from(bebes.first as Map);
          idAlvo = primeiroBebe['id']?.toString();
        }
      }

      if (idAlvo != null && idAlvo.isNotEmpty) {
        await _apiService.registrarMarco(
          babyId: idAlvo,
          dados: payload,
        );
        enviouParaApi = true;
      }
    } catch (_) {
      // Mantém registro local mesmo se a API estiver indisponível.
    }

    if (!mounted) return;

    setState(() {
      _salvando = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enviouParaApi
              ? "Marco salvo e sincronizado!"
              : "Marco salvo localmente!",
        ),
      ),
    );

    Navigator.pop(context, {
      ...payload,
      'titulo': widget.titulo,
      'data_formatada': formattedDate,
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Registrar marco",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        toolbarHeight: 100,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProximosMarcosCard(
                title: widget.titulo,
                ageRange: widget.faixaEtaria,
                imagePath: "images/avatar.jpg",
                icon: Icons.arrow_forward_ios_rounded,
                iconColor: AppColors.disabledButton,
                onTap: () {},
              ),
              SizedBox(height: 3.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Data",
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.25.h),
              GestureDetector(
                onTap: dateTime,
                child: SizedBox(
                  width: 95.w,
                  child: TextFormField(
                    controller: date,
                    readOnly: true,
                    onTap: dateTime,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintStyle: textTheme.bodyMedium?.copyWith(
                        color: Colors.black38,
                      ),
                      suffixIcon: Icon(
                        Icons.calendar_today,
                        color: AppColors.textSecondary,
                        size: 19.sp,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Color(0xFFE2E2E2),
                          width: 1.2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Color(0xFFE2E2E2),
                          width: 1.2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Color(0xFFE2E2E2),
                          width: 1.2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Observações (opcional)",
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.25.h),
              CommentTextField(
                controller: _observacoesController,
                text: 'Como foi esse momento?\nConte aqui...',
              ),
              SizedBox(height: 3.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Adicionar foto ou vídeo (opcional)",
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.25.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.45,
                    height: MediaQuery.of(context).size.height * 0.2,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFE2E2E2),
                              width: 1.2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt_outlined,
                                color: AppColors.textSecondary,
                                size: 28.sp,
                              ),
                              SizedBox(height: 0.5.h),
                              Text(
                                "Câmera",
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.black38,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.45,
                    height: MediaQuery.of(context).size.height * 0.2,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFE2E2E2),
                              width: 1.2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.videocam_outlined,
                                color: AppColors.textSecondary,
                                size: 28.sp,
                              ),
                              SizedBox(height: 0.5.h),
                              Text(
                                "Vídeo",
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.black38,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.05,
                width: MediaQuery.of(context).size.width * 0.9,
                child: ElevatedButton(
                  onPressed: _salvando ? null : _salvarRegistro,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _salvando
                      ? SizedBox(
                          height: 2.2.h,
                          width: 2.2.h,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          "Salvar registro",
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 18.sp,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}