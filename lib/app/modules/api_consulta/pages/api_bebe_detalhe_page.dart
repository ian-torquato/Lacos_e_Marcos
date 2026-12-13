import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/services/api_client.dart';
import 'package:projeto_atual/app/data/services/babies_api_service.dart';
import 'package:projeto_atual/app/modules/api_consulta/widgets/api_widgets.dart';

/// Detalhes de um bebê vindos de `GET /babies/{id}/home`:
/// dados da criança, progresso dos marcos e próximos marcos.
class ApiBebeDetalhePage extends StatefulWidget {
  final String babyId;
  final String nome;

  const ApiBebeDetalhePage({
    super.key,
    required this.babyId,
    required this.nome,
  });

  @override
  State<ApiBebeDetalhePage> createState() => _ApiBebeDetalhePageState();
}

class _ApiBebeDetalhePageState extends State<ApiBebeDetalhePage> {
  final BabiesApiService _babiesService = BabiesApiService();
  late Future<Map<String, dynamic>> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = _carregar();
  }

  Future<Map<String, dynamic>> _carregar() async {
    final resposta = await _babiesService.buscarHome(widget.babyId);
    return Map<String, dynamic>.from(resposta as Map);
  }

  void _recarregar() => setState(() => _futuro = _carregar());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          widget.nome,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryButton),
            );
          }

          if (snapshot.hasError) {
            final erro = snapshot.error;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ApiErroCard(
                  erro: erro is ApiException
                      ? erro
                      : ApiException(
                          mensagem: 'Resposta inesperada da API: $erro',
                          url: '/babies/${widget.babyId}/home',
                        ),
                  onTentarDeNovo: _recarregar,
                ),
              ],
            );
          }

          final home = snapshot.data!;
          final bebe = Map<String, dynamic>.from(home['baby'] as Map);
          final progresso = home['progress'] is Map
              ? Map<String, dynamic>.from(home['progress'] as Map)
              : <String, dynamic>{};
          final proximos = (home['next_milestones'] as List? ?? const [])
              .map((m) => Map<String, dynamic>.from(m as Map))
              .toList();

          return RefreshIndicator(
            color: AppColors.primaryButton,
            onRefresh: () async {
              _recarregar();
              await _futuro.catchError((_) => <String, dynamic>{});
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _Secao(titulo: 'Dados da criança', filhos: _dados(bebe)),
                const SizedBox(height: 16),
                _Secao(
                  titulo: 'Progresso dos marcos',
                  filhos: _progresso(progresso),
                ),
                const SizedBox(height: 16),
                _Secao(
                  titulo: 'Próximos marcos',
                  filhos: proximos.isEmpty
                      ? [const _Linha('Nenhum marco pendente', '')]
                      : proximos.map((m) => _MarcoItem(marco: m)).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _dados(Map<String, dynamic> bebe) {
    final idade = bebe['age'] is Map ? bebe['age'] as Map : const {};
    final semanas = bebe['gestational_age_weeks'];
    final dias = bebe['gestational_age_days'];

    return [
      _Linha('Nome', (bebe['name'] as String?) ?? '-'),
      _Linha('Nascimento', _data(bebe['birth_date'] as String?)),
      _Linha('Idade', (idade['text'] as String?) ?? '-'),
      if (idade['corrected_text'] != null)
        _Linha('Idade corrigida', idade['corrected_text'] as String),
      _Linha('Sexo', (bebe['sex'] as String?) ?? '-'),
      _Linha(
        'Gestação',
        semanas == null ? '-' : '$semanas semanas e ${dias ?? 0} dias',
      ),
      _Linha('Prematuro', bebe['is_premature'] == true ? 'Sim' : 'Não'),
      _Linha(
        'Meu vínculo',
        '${rotuloVinculo(bebe['my_relationship'] as String?)} · '
            '${rotuloAcesso(bebe['my_access_role'] as String?)}',
      ),
    ];
  }

  List<Widget> _progresso(Map<String, dynamic> p) {
    final percentual = (p['percentual'] as num?)?.toDouble() ?? 0;
    return [
      Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (percentual / 100).clamp(0.0, 1.0),
                minHeight: 10,
                color: AppColors.primaryButton,
                backgroundColor: AppColors.disabledButton,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${percentual.toStringAsFixed(0)}%',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      const SizedBox(height: 8),
      _Linha('Concluídos', '${p['concluidos'] ?? 0} de ${p['total_marcos'] ?? 0}'),
      _Linha('Em desenvolvimento', '${p['em_desenvolvimento'] ?? 0}'),
      _Linha('Atenção', '${p['atencao'] ?? 0}'),
    ];
  }

  String _data(String? iso) {
    if (iso == null) return '-';
    final data = DateTime.tryParse(iso);
    return data == null ? iso : DateFormat('dd/MM/yyyy').format(data);
  }
}

class _Secao extends StatelessWidget {
  final String titulo;
  final List<Widget> filhos;

  const _Secao({required this.titulo, required this.filhos});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...filhos,
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  final String rotulo;
  final String valor;

  const _Linha(this.rotulo, this.valor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              rotulo,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              valor,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarcoItem extends StatelessWidget {
  final Map<String, dynamic> marco;

  const _MarcoItem({required this.marco});

  @override
  Widget build(BuildContext context) {
    final status = marco['status'] as String?;
    final (rotulo, cor) = switch (status) {
      'concluido' => ('Concluído', AppColors.green),
      'em_desenvolvimento' => ('Em desenvolvimento', AppColors.blue),
      'atencao' => ('Atenção', AppColors.red),
      _ => ('Pendente', AppColors.textDisabled),
    };
    final min = marco['expected_month_min'];
    final max = marco['expected_month_max'];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (marco['title'] as String?) ?? '-',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (min != null && max != null)
                  Text(
                    'Esperado entre $min e $max meses',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              rotulo,
              style: GoogleFonts.poppins(fontSize: 11, color: cor),
            ),
          ),
        ],
      ),
    );
  }
}
