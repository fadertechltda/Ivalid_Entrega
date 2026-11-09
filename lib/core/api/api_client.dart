import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../auth/sessao.dart';
import 'api_config.dart';

/// Erro devolvido pela API (ou falha de rede). [message] já serve para o usuário.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode = 0});

  final String message;

  /// 0 quando a falha foi de rede ou de tempo.
  final int statusCode;

  bool get isNetwork => statusCode == 0;

  @override
  String toString() => message;
}

/// Cliente HTTP da API. Anexa o token do Supabase quando há usuário logado.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}$path',
    ).replace(queryParameters: (query == null || query.isEmpty) ? null : query);

    final headers = <String, String>{'Accept': 'application/json'};
    final token = await _tokenDeAcesso();
    if (token != null) headers['Authorization'] = 'Bearer $token';
    if (body != null) headers['Content-Type'] = 'application/json';

    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(ApiConfig.timeout),
      );
    } on TimeoutException {
      throw const ApiException(
        'O servidor demorou para responder. Tente novamente em instantes.',
      );
    } catch (e) {
      debugPrint('ApiClient: falha de rede em $method $uri: $e');
      throw const ApiException(
        'Sem conexão com o servidor. Verifique sua internet.',
      );
    }

    dynamic decodificado;
    if (response.bodyBytes.isNotEmpty) {
      try {
        decodificado = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        decodificado = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decodificado;
    }
    throw _paraExcecao(response.statusCode, decodificado);
  }

  /// O supabase_flutter renova o token sozinho; se estiver perto de expirar,
  /// força a renovação antes de chamar a API.
  Future<String?> _tokenDeAcesso() async {
    final sessao = Sessao.auth.currentSession;
    if (sessao == null) return null;
    try {
      if (sessao.isExpired) {
        final renovada = await Sessao.auth.refreshSession();
        return renovada.session?.accessToken;
      }
    } catch (_) {
      return null;
    }
    return sessao.accessToken;
  }

  static ApiException _paraExcecao(int status, dynamic corpo) {
    final mapa = corpo is Map<String, dynamic> ? corpo : const <String, dynamic>{};
    final info = mapa['informacaoAdicional'];
    final doCorpo = (info is String && info.isNotEmpty)
        ? info
        : (mapa['title'] is String ? mapa['title'] as String : null);

    final mensagem = switch (status) {
      401 => 'Sua sessão expirou. Entre novamente.',
      403 => doCorpo ?? 'Você não tem permissão para esta ação.',
      404 => doCorpo ?? 'Não encontramos o que você procurava.',
      >= 500 =>
        doCorpo ?? 'O servidor está indisponível no momento. Tente novamente.',
      _ => doCorpo ?? 'Não foi possível concluir a operação (código $status).',
    };

    return ApiException(mensagem, statusCode: status);
  }

  void dispose() => _client.close();
}
