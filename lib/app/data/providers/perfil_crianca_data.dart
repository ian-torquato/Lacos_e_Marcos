import 'package:projeto_atual/app/data/models/cuidador_model.dart';
import 'package:projeto_atual/app/data/models/perfil_crianca_model.dart';

class PerfilCriancaData {
  static const PerfilCriancaModel criancaAtual = PerfilCriancaModel(
    nomeCompleto: "Marcos Vinicius Almeida Santos",
    apelido: "Marcos",
    dataNascimento: "10/10/2023",
    idadeTexto: "6 meses e 12 dias",
    cpf: "123.456.789-00",
    cns: '700 0000 0000 0000',
    possuiPlanoSaude: true,
    nomePlanoSaude: "Unimed Fortaleza - Plano Infantil",
    numeroCarteirinha: "0 045 891234567 0",
    cartaoVacinacaoAtualizado: true,
    ultimaVacina: "Pentavalente (3ª dose) - 10/04/2024",
    historicoMedico: [
      "Alergia leve à proteína do leite (acompanhamento pediátrico)",
      "Bronquiolite aos 4 meses (tratada sem internação)",
      "Nenhuma cirurgia realizada",
    ],
    cuidadores: [
      CuidadorModel(
        id: "1",
        nome: "Savlio Carvalho Pontes",
        parentesco: "Mãe",
        telefone: "(85) 96767-6767",
        email: "savlio.cp@email.com",
        responsavelPrincipal: true,
        podeEditarRegistros: true,
      ),
      CuidadorModel(
        id: "2",
        nome: "Ian Torquato",
        parentesco: "Pai",
        telefone: "(85) 94242-4242",
        email: "ian.torquato@email.com",
        responsavelPrincipal: false,
        podeEditarRegistros: true,
      ),
    ],
  );
}
