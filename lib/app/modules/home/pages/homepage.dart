import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/modules/dashboard/pages/dashboard_page.dart';
import 'package:projeto_atual/app/modules/marcos/pages/marcos.dart';
import 'package:projeto_atual/app/modules/perfil/pages/perfil.dart';

class Homepage extends StatefulWidget {
  final String? babyId;

  const Homepage({super.key, this.babyId});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final BabiesApiService _apiService = BabiesApiService();
  int _currentPage = 0;
  String? _babyIdAtivo;

  final List<IconData> _iconList = const [
    Icons.home_outlined,
    Icons.star_outline,
    Icons.menu_book_outlined,
    Icons.location_on_outlined,
    Icons.person_outline,
  ];

  @override
  void initState() {
    super.initState();
    _babyIdAtivo = widget.babyId;
    if (_babyIdAtivo == null || _babyIdAtivo!.isEmpty) {
      _resolverBabyIdDaApi();
    }
  }

  Future<void> _resolverBabyIdDaApi() async {
    try {
      final bebes = await _apiService.listarBebes();
      if (!mounted || bebes is! List || bebes.isEmpty || bebes.first is! Map) {
        return;
      }

      final primeiroBebe = Map<String, dynamic>.from(bebes.first as Map);
      final idEncontrado = primeiroBebe['id']?.toString();

      if (idEncontrado != null && idEncontrado.isNotEmpty) {
        setState(() {
          _babyIdAtivo = idEncontrado;
        });
      }
    } catch (_) {
      // Se a API estiver offline ou falhar, as páginas internas mantêm seus fallbacks locais.
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardPage(babyId: _babyIdAtivo),
      Marcos(babyId: _babyIdAtivo),
      const Scaffold(body: Center(child: Text("Orientações"))),
      const Scaffold(body: Center(child: Text("Locais / Agenda"))),
      Perfil(babyId: _babyIdAtivo),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _currentPage, children: pages),
      bottomNavigationBar: AnimatedBottomNavigationBar(
        icons: _iconList,
        iconSize: 28,
        activeIndex: _currentPage,
        height: 72,
        splashSpeedInMilliseconds: 300,
        gapLocation: GapLocation.none,
        activeColor: AppColors.primaryButton,
        inactiveColor: AppColors.textSecondary,
        onTap: (index) {
          setState(() {
            _currentPage = index;
          });
        },
      ),
    );
  }
}