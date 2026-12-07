enum TimelineStatus { done, sync, inProgress, todo }

class MarcoModel {
  final String idade;
  final String titulo;
  final String dataRegistro;
  final TimelineStatus status;

  MarcoModel({
    required this.idade,
    required this.titulo,
    required this.dataRegistro,
    required this.status,
  });

  factory MarcoModel.fromApiJson(
    Map<String, dynamic> json, {
    MarcoModel? fallback,
  }) {
    final statusApi = (json['status'] as String?)?.trim();
    TimelineStatus statusConvertido;

    switch (statusApi) {
      case 'concluido':
        statusConvertido = TimelineStatus.done;
        break;
      case 'em_desenvolvimento':
        statusConvertido = TimelineStatus.inProgress;
        break;
      case 'atencao':
        statusConvertido = TimelineStatus.sync;
        break;
      default:
        statusConvertido = fallback?.status ?? TimelineStatus.todo;
    }

    final achievedOn = (json['achieved_on'] as String?)?.trim();
    final tituloApi = (json['title'] as String?)?.trim();

    return MarcoModel(
      idade: fallback?.idade ?? '',
      titulo: (tituloApi != null && tituloApi.isNotEmpty)
          ? tituloApi
          : (fallback?.titulo ?? ''),
      dataRegistro: (achievedOn != null && achievedOn.isNotEmpty)
          ? achievedOn
          : (fallback?.dataRegistro ?? ''),
      status: statusConvertido,
    );
  }
}