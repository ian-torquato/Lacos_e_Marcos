class CuidadorModel {
  final String id;
  final String nome;
  final String parentesco;
  final String telefone;
  final String email;
  final bool responsavelPrincipal;
  final bool podeEditarRegistros;

  const CuidadorModel({
    required this.id,
    required this.nome,
    required this.parentesco,
    required this.telefone,
    required this.email,
    required this.responsavelPrincipal,
    required this.podeEditarRegistros,
  });
}
