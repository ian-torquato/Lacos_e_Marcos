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

  const PerfilCriancaModel({
    required this.nomeCompleto,
    required this.apelido,
    required this.dataNascimento,
    required this.idadeTexto,
    required this.cpf,
    required this.possuiPlanoSaude,
    this.nomePlanoSaude,
    this.numeroCarteirinha,
    required this.cartaoVacinacaoAtualizado,
    required this.ultimaVacina,
    required this.historicoMedico,
    required this.cuidadores,
  });
}
