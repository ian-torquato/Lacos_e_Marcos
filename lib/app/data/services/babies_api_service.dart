import 'package:projeto_atual/app/data/services/api_client.dart';

/// Rotas de bebês e marcos. Usa o [ApiClient], que já coloca o `/api/v1`
/// e o token do login. Sem login, as chamadas falham com 401 ([ApiException]).
class BabiesApiService {
  final ApiClient _api = ApiClient.instance;

  /// `GET /babies`: bebês que o usuário logado acompanha.
  Future<dynamic> listarBebes() => _api.get('/babies');

  /// `GET /babies/{id}`: dados completos do bebê.
  Future<dynamic> buscarBebePorId(String id) => _api.get('/babies/$id');

  /// `GET /babies/{id}/home`: bebê + progresso + próximos marcos, em uma chamada.
  Future<dynamic> buscarHome(String id) => _api.get('/babies/$id/home');

  /// Com [babyId]: timeline do bebê (`GET /babies/{id}/milestones`).
  /// Sem: catálogo de marcos (`GET /milestones`).
  Future<dynamic> listarMarcos({String? babyId}) {
    final rota = (babyId != null && babyId.isNotEmpty)
        ? '/babies/$babyId/milestones'
        : '/milestones';
    return _api.get(rota);
  }

  /// `POST /babies/{id}/milestones`. Corpo: `{milestone_id, status, achieved_on?, notes?}`.
  Future<dynamic> registrarMarco({
    required String babyId,
    required Map<String, dynamic> dados,
  }) =>
      _api.post('/babies/$babyId/milestones', dados);
}
