import 'package:flutter/material.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/models/marco_model.dart';
import 'package:projeto_atual/app/data/models/perfil_crianca_model.dart';
import 'package:projeto_atual/app/data/providers/marcos_data.dart';
import 'package:projeto_atual/app/data/providers/perfil_crianca_data.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/modules/development/pages/timeline_status_page.dart';
import 'package:projeto_atual/app/modules/marcos/pages/marco_register_page.dart';
import 'package:projeto_atual/app/routes/routes_names.dart';
import 'package:projeto_atual/app/widgets/child_profile_card.dart';
import 'package:projeto_atual/app/widgets/list_icons.dart';
import 'package:projeto_atual/app/widgets/progresso_marcos_card.dart';
import 'package:projeto_atual/app/widgets/proximos_marcos_card.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class DashboardPage extends StatefulWidget {
  final String? babyId;

  const DashboardPage({super.key, this.babyId});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final BabiesApiService _apiService = BabiesApiService();
  late PerfilCriancaModel _criancaAtual;
  late List<MarcoModel> _marcosLista;
  String? _babyIdResolvido;

  @override
  void initState() {
    super.initState();
    _criancaAtual = PerfilCriancaData.criancaAtual;
    _marcosLista = List<MarcoModel>.from(marcosData);
    _babyIdResolvido = widget.babyId;
    _carregarDadosDaApi();
  }

  @override
  void didUpdateWidget(covariant DashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.babyId != null &&
        widget.babyId!.isNotEmpty &&
        widget.babyId != oldWidget.babyId) {
      _babyIdResolvido = widget.babyId;
      _carregarDadosDaApi();
    }
  }

  Future<void> _carregarDadosDaApi() async {
    try {
      Map<String, dynamic>? jsonBebe;
      String? idAlvo = _babyIdResolvido;

      if (idAlvo != null && idAlvo.isNotEmpty) {
        final respostaBebe = await _apiService.buscarBebePorId(idAlvo);
        if (respostaBebe is Map<String, dynamic>) {
          jsonBebe = respostaBebe;
        }
      } else {
        final bebes = await _apiService.listarBebes();
        if (bebes is List && bebes.isNotEmpty && bebes.first is Map) {
          jsonBebe = Map<String, dynamic>.from(bebes.first as Map);
          idAlvo = jsonBebe['id']?.toString();
        }
      }

      if (mounted && jsonBebe != null) {
        setState(() {
          if (idAlvo != null && idAlvo.isNotEmpty) {
            _babyIdResolvido = idAlvo;
          }
          _criancaAtual = PerfilCriancaModel.fromApiJson(
            jsonBebe!,
            fallback: _criancaAtual,
          );
        });
      }

      final respostaMarcos = await _apiService.listarMarcos(babyId: idAlvo);
      if (!mounted || respostaMarcos is! List) return;

      final itensApi = respostaMarcos
          .whereType()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (itensApi.isEmpty) return;

      setState(() {
        final atualizados = <MarcoModel>[];
        for (var i = 0; i < _marcosLista.length; i++) {
          final local = _marcosLista[i];
          if (i < itensApi.length) {
            atualizados.add(
              MarcoModel.fromApiJson(itensApi[i], fallback: local),
            );
          } else {
            atualizados.add(local);
          }
        }
        _marcosLista = atualizados;
      });
    } catch (_) {
      // Mantém os dados locais intactos se a API estiver offline ou falhar.
    }
  }

  MarcoModel get _proximoMarco {
    for (final marco in _marcosLista) {
      if (marco.status != TimelineStatus.done) {
        return marco;
      }
    }
    return _marcosLista.first;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final proximo = _proximoMarco;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: 10.h,
        leading: IconButton(
          icon: Icon(Icons.menu, size: 24.sp),
          onPressed: () {
            Navigator.pushNamed(context, RoutesName.selectProfile);
          },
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
      ),
      body: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Olá, Mamãe!",
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 20.sp,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                "Que bom ter você aqui!",
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 2.5.h),
              ChildProfileCard(
                name: _criancaAtual.nomeCompleto,
                age: _criancaAtual.idadeTexto,
                birthDate: "Nascido em ${_criancaAtual.dataNascimento}",
                imagePath: 'images/avatar.jpg',
                onTap: () {
                  Navigator.pushNamed(context, RoutesName.selectProfile);
                },
              ),
              SizedBox(height: 2.5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Progresso dos marcos",
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, RoutesName.homepage);
                    },
                    child: Text(
                      "Ver todos",
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: AppColors.primaryButton,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.5.h),
              ProgressoMarcosCard(
                chartSize: 38.w,
                onVerTodosTap: () {
                  Navigator.pushNamed(context, RoutesName.homepage);
                },
              ),
              SizedBox(height: 1.h),
              ProximosMarcosCard(
                title: proximo.titulo,
                ageRange: proximo.idade,
                imagePath: "images/avatar.jpg",
                icon: Icons.arrow_forward_ios_rounded,
                iconColor: AppColors.textSecondary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MarcoRegisterPage(
                        babyId: _babyIdResolvido,
                        titulo: proximo.titulo,
                        faixaEtaria: proximo.idade,
                      ),
                    ),
                  ).then((_) => _carregarDadosDaApi());
                },
              ),
              SizedBox(height: 1.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MarcoRegisterPage(
                            babyId: _babyIdResolvido,
                          ),
                        ),
                      ).then((_) => _carregarDadosDaApi());
                    },
                    child: const ListIcons(
                      icon: Icons.add,
                      text: "Registrar\nMarco",
                      cor: AppColors.green,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TimelineStatusPage(),
                        ),
                      );
                    },
                    child: const ListIcons(
                      icon: Icons.bar_chart,
                      text: "Ver\ndesenvolvimento",
                      cor: AppColors.blue,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, RoutesName.selectProfile);
                    },
                    child: const ListIcons(
                      icon: Icons.calendar_month,
                      text: "Agenda",
                      cor: AppColors.orange,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, RoutesName.selectProfile);
                    },
                    child: const ListIcons(
                      icon: Icons.menu_book,
                      text: "Orientações",
                      cor: AppColors.purple,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.5.h),
            ],
          ),
        ),
      ),
    );
  }
}