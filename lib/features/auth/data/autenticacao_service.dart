import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/api/api_client.dart';
import '../../../core/auth/sessao.dart';
import '../../entregador/data/entregador_repository.dart';

/// Login e ativação da conta do entregador.
///
/// O login é do Supabase Auth, o mesmo do app do cliente. Como uma conta de
/// cliente também consegue entrar, depois do login o app confirma na API que
/// a conta é de entregador (`GET api/app/entregadores/me`).
class AutenticacaoService {
  AutenticacaoService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<void> entrar(String email, String senha) async {
    try {
      await Sessao.auth.signInWithPassword(
        email: email.trim(),
        password: senha,
      );
    } on AuthException catch (e) {
      throw EntregadorException(_mensagemDeLogin(e));
    } catch (e) {
      debugPrint('Login: falha ao falar com o Supabase Auth: $e');
      throw const EntregadorException(
        'Sem conexão com o servidor. Verifique sua internet.',
      );
    }

    await _exigirContaDeEntregador();
  }

  /// Cria o login com o código recebido e já entra.
  Future<void> ativarConta({
    required String email,
    required String codigo,
    required String senha,
  }) async {
    try {
      await _api.post(
        'api/app/entregadores/ativacao',
        body: {'email': email.trim(), 'codigo': codigo.trim(), 'senha': senha},
      );
    } on ApiException catch (e) {
      throw EntregadorException(e.message);
    }

    await entrar(email, senha);
  }

  Future<void> sair() => Sessao.auth.signOut();

  Future<void> _exigirContaDeEntregador() async {
    try {
      await _api.get('api/app/entregadores/me');
    } on ApiException catch (e) {
      // Sem cadastro de entregador (ou conta bloqueada): não deixa a sessão aberta.
      await Sessao.auth.signOut();
      throw EntregadorException(
        e.statusCode == 404
            ? 'Esta conta não é de entregador. Peça o código de acesso ao seu '
                  'supermercado ou faça o cadastro de parceiro.'
            : e.message,
      );
    }
  }

  static String _mensagemDeLogin(AuthException e) {
    if (e.code == 'invalid_credentials' || e.statusCode == '400') {
      return 'E-mail ou senha incorretos.';
    }
    if (e.code == 'over_request_rate_limit') {
      return 'Muitas tentativas. Aguarde alguns minutos e tente de novo.';
    }
    return 'Não foi possível entrar agora. Tente novamente.';
  }
}
