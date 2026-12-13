import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:projeto_atual/app/core/config/api_config.dart';

/// Erro vindo da API (ou da falta dela), com uma mensagem pronta para mostrar.
class ApiException implements Exception {
  /// Código HTTP. `null` quando nem chegou a ter resposta (API fora do ar, timeout).
  final int? statusCode;
  final String mensagem;
  final String url;

  const ApiException({
    required this.mensagem,
    required this.url,
    this.statusCode,
  });

  @override
  String toString() => statusCode == null
      ? 'ApiException: $mensagem ($url)'
      : 'ApiException $statusCode: $mensagem ($url)';
}

/// Cliente HTTP único do app: monta a URL com `/api/v1`, guarda o token
/// do login e o envia em todas as chamadas.
///
/// O token fica só na memória: fechou o app, precisa logar de novo.
/// (Guardar no aparelho é a próxima etapa, com a tela de login de verdade.)
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  String? _token;
  Map<String, dynamic>? _usuario;

  bool get logado => _token != null;

  /// Usuário logado (`id, name, email, phone, avatar_url, created_at`).
  Map<String, dynamic>? get usuario => _usuario;

  /// `POST /auth/login`. Guarda o token para as próximas chamadas.
  Future<Map<String, dynamic>> login({
    required String email,
    required String senha,
  }) async {
    final resposta = await post(
      '/auth/login',
      {'email': email, 'password': senha},
      autenticado: false,
    );
    final dados = Map<String, dynamic>.from(resposta as Map);
    _token = dados['access_token'] as String?;
    _usuario = dados['user'] == null
        ? null
        : Map<String, dynamic>.from(dados['user'] as Map);
    return dados;
  }

  void logout() {
    _token = null;
    _usuario = null;
  }

  Future<dynamic> get(String rota, {Map<String, String>? query}) {
    final uri = _uri(rota, query);
    return _enviar(uri, () => http.get(uri, headers: _cabecalhos(true)));
  }

  Future<dynamic> post(
    String rota,
    Map<String, dynamic> corpo, {
    bool autenticado = true,
  }) {
    final uri = _uri(rota, null);
    return _enviar(
      uri,
      () => http.post(
        uri,
        headers: _cabecalhos(autenticado),
        body: jsonEncode(corpo),
      ),
    );
  }

  // ---------------------------------------------------------------- interno

  Uri _uri(String rota, Map<String, String>? query) {
    final caminho = rota.startsWith('/') ? rota : '/$rota';
    final uri = Uri.parse('${ApiConfig.baseUrl}$caminho');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }

  Map<String, String> _cabecalhos(bool autenticado) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (autenticado && _token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> _enviar(
    Uri uri,
    Future<http.Response> Function() chamada,
  ) async {
    final http.Response resposta;
    try {
      resposta = await chamada().timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException(
        mensagem: 'A API demorou demais para responder.',
        url: uri.toString(),
      );
    } catch (_) {
      // SocketException no celular, ClientException no navegador
      throw ApiException(
        mensagem: 'Não foi possível conectar à API. Ela está rodando '
            '(docker compose up -d) e o endereço está certo?',
        url: uri.toString(),
      );
    }

    // utf8 explícito: sem isso os acentos podem vir quebrados
    final texto = utf8.decode(resposta.bodyBytes);

    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      if (texto.isEmpty) return null; // 204
      return jsonDecode(texto);
    }

    throw ApiException(
      statusCode: resposta.statusCode,
      mensagem: _mensagemDeErro(resposta.statusCode, texto),
      url: uri.toString(),
    );
  }

  String _mensagemDeErro(int status, String texto) {
    // A API devolve {"detail": "..."}; no 422 o detail é uma lista
    try {
      final json = jsonDecode(texto);
      if (json is Map && json['detail'] is String) {
        return json['detail'] as String;
      }
    } catch (_) {
      // Corpo não é JSON: usa a mensagem padrão abaixo
    }
    switch (status) {
      case 401:
        return 'Não autenticado: faça login primeiro.';
      case 403:
        return 'Sem permissão para esta ação.';
      case 404:
        return 'Não encontrado.';
      case 422:
        return 'Dados inválidos.';
      default:
        return 'Erro na API ($status).';
    }
  }
}
