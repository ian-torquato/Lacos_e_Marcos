import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/config/api_config.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/services/api_client.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/modules/api_consulta/pages/api_bebe_detalhe_page.dart';
import 'package:projeto_atual/app/modules/api_consulta/widgets/api_widgets.dart';

/// Tela de TESTE da integração com a API.
///
/// Faz login com um usuário de exemplo do banco (`05_exemplos.sql`), lista os
/// bebês dele (`GET /babies`) e, ao tocar em um, abre os detalhes
/// (`GET /babies/{id}/home`). Não usa dados locais: se a API falhar, mostra o erro.
///
/// Abrir direto:  flutter run --dart-define=ROTA_INICIAL=/api-consulta
class ApiConsultaPage extends StatefulWidget {
  const ApiConsultaPage({super.key});

  @override
  State<ApiConsultaPage> createState() => _ApiConsultaPageState();
}

class _ApiConsultaPageState extends State<ApiConsultaPage> {
  /// Usuários criados por `backend/db/init/05_exemplos.sql` (senha de todos: senha123).
  static const Map<String, String> _usuariosTeste = {
    'maria@teste.com': 'Maria (mãe do Marcos, admin)',
    'joao@teste.com': 'João (pai do Marcos, editor)',
    'lucia@teste.com': 'Lúcia (avó do Marcos, só visualiza)',
    'carla@teste.com': 'Carla (mãe da Luísa, outra família)',
  };
  static const String _senhaTeste = 'senha123';

  final ApiClient _api = ApiClient.instance;
  final BabiesApiService _babiesService = BabiesApiService();

  String _emailSelecionado = _usuariosTeste.keys.first;
  bool _carregando = true;
  ApiException? _erro;
  List<Map<String, dynamic>> _bebes = const [];

  @override
  void initState() {
    super.initState();
    _consultar();
  }

  Future<void> _consultar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      await _api.login(email: _emailSelecionado, senha: _senhaTeste);
      final resposta = await _babiesService.listarBebes();
      final lista = (resposta as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      if (!mounted) return;
      setState(() {
        _bebes = lista;
        _carregando = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e;
        _bebes = const [];
        _carregando = false;
      });
    } catch (e) {
      // Resposta em formato inesperado
      if (!mounted) return;
      setState(() {
        _erro = ApiException(
          mensagem: 'Resposta inesperada da API: $e',
          url: '${ApiConfig.baseUrl}/babies',
        );
        _bebes = const [];
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Consulta à API',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Consultar de novo',
            icon: const Icon(Icons.refresh),
            onPressed: _carregando ? null : _consultar,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primaryButton,
        onRefresh: _consultar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _cabecalho(),
            const SizedBox(height: 20),
            ..._conteudo(),
          ],
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.dns_outlined,
                  size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ApiConfig.baseUrl,
                  style: GoogleFonts.robotoMono(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _emailSelecionado,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Usuário de teste',
              labelStyle: GoogleFonts.poppins(fontSize: 13),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: _usuariosTeste.entries
                .map(
                  (u) => DropdownMenuItem(
                    value: u.key,
                    child: Text(
                      u.value,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                  ),
                )
                .toList(),
            onChanged: _carregando
                ? null
                : (email) {
                    if (email == null || email == _emailSelecionado) return;
                    setState(() => _emailSelecionado = email);
                    _consultar();
                  },
          ),
        ],
      ),
    );
  }

  List<Widget> _conteudo() {
    if (_carregando) {
      return const [
        SizedBox(height: 60),
        Center(
          child: CircularProgressIndicator(color: AppColors.primaryButton),
        ),
      ];
    }

    if (_erro != null) {
      return [ApiErroCard(erro: _erro!, onTentarDeNovo: _consultar)];
    }

    final nomeUsuario = _api.usuario?['name'] as String?;

    if (_bebes.isEmpty) {
      return [
        const SizedBox(height: 40),
        Center(
          child: Text(
            'Nenhum bebê vinculado a ${nomeUsuario ?? 'este usuário'}.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: AppColors.textSecondary),
          ),
        ),
      ];
    }

    return [
      Text(
        'Bebês de ${nomeUsuario ?? _emailSelecionado} (${_bebes.length})',
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(height: 12),
      for (final bebe in _bebes) _BebeCard(bebe: bebe),
    ];
  }
}

class _BebeCard extends StatelessWidget {
  final Map<String, dynamic> bebe;

  const _BebeCard({required this.bebe});

  @override
  Widget build(BuildContext context) {
    final nome = (bebe['name'] as String?) ?? 'Sem nome';
    final idade = bebe['age'] is Map ? bebe['age'] as Map : const {};
    final idadeTexto = (idade['text'] as String?) ?? '';
    final idadeCorrigida = idade['corrected_text'] as String?;
    final vinculo = rotuloVinculo(bebe['my_relationship'] as String?);
    final acesso = rotuloAcesso(bebe['my_access_role'] as String?);

    return Card(
      elevation: 0,
      color: AppColors.cardBackground,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.green,
          child: Text(
            nome.isNotEmpty ? nome[0].toUpperCase() : '?',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ),
        title: Text(
          nome,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          [
            idadeTexto,
            if (idadeCorrigida != null) 'corrigida: $idadeCorrigida',
            '$vinculo · $acesso',
          ].where((t) => t.isNotEmpty).join('\n'),
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          final id = bebe['id'] as String?;
          if (id == null) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ApiBebeDetalhePage(babyId: id, nome: nome),
            ),
          );
        },
      ),
    );
  }
}
