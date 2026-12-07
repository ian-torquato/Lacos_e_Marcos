import 'package:projeto_atual/app/data/models/cuidador_model.dart';

class PerfilCriancaModel {
  final String nomeCompleto;
  final String apelido;
  final String dataNascimento;
  final String idadeTexto;
  final String cpf;
  final bool possuiPlanoSaude;
  final String? nomePlanoSaude;
  final String? numeroCarteirinha;
  final bool cartaoVacinacaoAtualizado;
  final String ultimaVacina;
  final List<String> historicoMedico;
  final List<CuidadorModel> cuidadores;
  final String? cns;

  const PerfilCriancaModel({
    required this.nomeCompleto,
    required this.apelido,
    required this.dataNascimento,
    required this.idadeTexto,
    required this.cpf,
    required this.possuiPlanoSaude,
    this.nomePlanoSaude,
    this.numeroCarteirinha,
    this.cns,
    required this.cartaoVacinacaoAtualizado,
    required this.ultimaVacina,
    required this.historicoMedico,
    required this.cuidadores,
  });

  factory PerfilCriancaModel.fromApiJson(
    Map<String, dynamic> json, {
    PerfilCriancaModel? fallback,
  }) {
    final nomeApi = (json['name'] as String?)?.trim();
    final nascimentoApi = (json['birth_date'] as String?)?.trim();

    return PerfilCriancaModel(
      nomeCompleto: (nomeApi != null && nomeApi.isNotEmpty)
          ? nomeApi
          : (fallback?.nomeCompleto ?? ''),
      apelido: fallback?.apelido ?? '',
      dataNascimento: (nascimentoApi != null && nascimentoApi.isNotEmpty)
          ? nascimentoApi
          : (fallback?.dataNascimento ?? ''),
      idadeTexto: fallback?.idadeTexto ?? '',
      cpf: fallback?.cpf ?? '',
      possuiPlanoSaude: fallback?.possuiPlanoSaude ?? false,
      nomePlanoSaude: fallback?.nomePlanoSaude,
      numeroCarteirinha: fallback?.numeroCarteirinha,
      cns: fallback?.cns,
      cartaoVacinacaoAtualizado: fallback?.cartaoVacinacaoAtualizado ?? false,
      ultimaVacina: fallback?.ultimaVacina ?? '',
      historicoMedico: fallback?.historicoMedico ?? const [],
      cuidadores: fallback?.cuidadores ?? const [],
    );
  }
}