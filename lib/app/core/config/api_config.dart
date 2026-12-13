import 'package:flutter/foundation.dart';

/// Endereço da API (backend FastAPI em `backend/`).
///
/// Por padrão escolhe sozinho conforme onde o app roda:
/// - Chrome (web) e app de computador: `http://localhost:8000`
/// - Emulador Android: `http://10.0.2.2:8000` (é o "localhost" do PC visto de dentro do emulador)
///
/// Celular de verdade (ou qualquer outro endereço): passe na hora de rodar, com o IP do PC na rede:
///   flutter run --dart-define=API_URL=http://192.168.0.10:8000
abstract class ApiConfig {
  static const String _apiUrlDefinida = String.fromEnvironment('API_URL');

  /// Prefixo de todas as rotas da API.
  static const String prefixo = '/api/v1';

  /// Endereço do servidor, sem barra no fim (ex.: `http://localhost:8000`).
  static String get servidor {
    if (_apiUrlDefinida.isNotEmpty) {
      return _apiUrlDefinida.endsWith('/')
          ? _apiUrlDefinida.substring(0, _apiUrlDefinida.length - 1)
          : _apiUrlDefinida;
    }
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  /// Base das rotas (ex.: `http://localhost:8000/api/v1`).
  static String get baseUrl => '$servidor$prefixo';

  /// Tempo máximo de espera por uma resposta.
  static const Duration timeout = Duration(seconds: 10);
}
